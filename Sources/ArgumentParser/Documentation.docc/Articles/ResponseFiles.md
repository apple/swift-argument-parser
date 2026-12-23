# Response Files

Use response files to store command-line arguments in files for reuse and to handle commands with many arguments.

## Overview

Response files allow you to store command-line arguments in text files and reference them using the `@filename` syntax. This feature is particularly useful for:

- Commands with many arguments that would be unwieldy on the command line
- Reusable argument sets for different configurations
- Build systems and automation scripts
- Avoiding command-line length limitations

Swift Argument Parser response file support is opt-in per command. To
enable it, set the `responseFile` property on the
`CommandConfiguration` of your root `ParsableCommand` (or
`AsyncParsableCommand`) to `.enabled` or `.enabled(prefix:)`. The
default value is `.disabled`, meaning response files are disabled and
any argument that would otherwise look like `@file` is passed through
as a literal value.

### Basic Usage

Enable response files by declaring a prefix on the root command:

```swift
struct MyTool: ParsableCommand {
    static let configuration = CommandConfiguration(responseFile: .enabled)
    // ...
}
```

Then reference a response file on the command line by prefixing the
filename with the character you chose (`@` in this example):

```bash
mycommand @args.txt --verbose
```

This expands the contents of `args.txt` and includes them in the command-line arguments.

You can freely mix a response file reference with ordinary command-line
arguments, and reference more than one response file in a single
invocation. Arguments are processed left to right in the order they
appear, so a later argument — whether it comes from the command line or
from a later response file — overrides an earlier one:

```bash
# args.txt contains "--count 10"
mycommand @args.txt --count 20  # Final count is 20
```

#### Customizing the Response File Prefix

The `@` character is the most widely used convention (for example,
`clang @args.txt`), but any single character works. If `@` conflicts
with your command's own argument syntax, pick a different character
instead. The root command's prefix applies to the entire invocation,
including subcommand parsing.

```swift
struct MyTool: ParsableCommand {
    static let configuration = CommandConfiguration(
      responseFile: .enabled(prefix: "+"))
    // ...
}
```

With this configuration, `mytool +args.txt` expands `args.txt` as a
response file, while `mytool @foo` is passed through as a literal
argument.

To use a literal instance of the prefix character in an argument's
value instead of triggering expansion, double it. With the default `@`
prefix, `mycommand --username @@admin` passes `@admin` as the username.
The same doubling escape works inside a response file, and follows
whichever prefix the command configured — `@@important` decodes to
`@important`, and with the customized `+` prefix above, `++value`
decodes to `+value`. You can also avoid escaping altogether by wrapping
the value in quotes; see [Quoted Arguments](#quoted-arguments).

#### Response File Format

Response files support multiple formats:

##### One Argument Per Line
```
--input
input.txt
--output
output.txt
--verbose
```

##### Space-Separated Arguments
```
--input input.txt --output output.txt --verbose
```

##### Mixed Format
```
--input=input.txt
--output output.txt
--verbose --count=42
```

### Advanced Features

#### Quoted Arguments

Response files support quoted arguments for values containing spaces, special
characters, or characters that would otherwise be interpreted as part of the
response-file syntax (like `#` starting a comment).

```
--input "file with spaces.txt"
--message 'Hello, world!'
--path "/Users/username/My Documents/file.txt"
```

##### Which quote style to use

Both double quotes (`"..."`) and single quotes (`'...'`) are supported, and
they behave differently:

- **Double quotes (`"..."`)** — the *interpreting* quote. Escape sequences
  inside the quotes are processed (see below), and the quote character can
  itself be escaped with `\"`.
- **Single quotes (`'...'`)** — the *literal* quote. Everything between the
  quotes is taken verbatim; there is no escape processing. Use single quotes
  when the value contains backslashes or double quotes that you want to
  preserve exactly as written.

Nested quotes also work: a double-quoted string may contain unescaped single
quotes, and a single-quoted string may contain unescaped double quotes. Only
the outer quote style needs to be escaped or switched.

Examples:

```
# Double-quoted: backslash escapes are processed.
--message "line one\nline two"        # decoded as "line one<LF>line two"
--path    "C:\\Users\\Bob\\file.txt"  # decoded as "C:\Users\Bob\file.txt"
--quote   "she said \"hi\""           # decoded as 'she said "hi"'

# Single-quoted: nothing is processed. Use this when you want backslashes
# to reach the tool verbatim.
--regex   'foo\d+\.bar'               # tool receives 'foo\d+\.bar' unchanged
--json    '{"key": "value"}'          # tool receives '{"key": "value"}'

# Mixing quote styles avoids escaping.
--sql     "SELECT * FROM 'users'"
--label   'the "special" one'
```

##### Recognized escape sequences (double quotes only)

Inside double-quoted arguments, the following backslash escapes are
recognized:

| Escape | Decoded |
|--------|---------|
| `\n`   | newline |
| `\t`   | tab     |
| `\r`   | carriage return |
| `\\`   | a single `\` |
| `\"`   | a single `"` |

Any other `\x` sequence (for an unrecognized `x`) is preserved verbatim as
`\x`, so accidental escape characters don't silently disappear. Backslashes
inside single-quoted arguments are always literal.

##### Whitespace handling

Whitespace inside a quoted value (of either style) is preserved and treated
as part of the value — it does not split the argument. Outside of quotes,
runs of spaces and tabs separate arguments as usual.

Line breaks behave the same way: outside quotes, a line break separates
arguments exactly like a space or tab, which is what makes the
one-argument-per-line format (shown above) work. Inside quotes, a line
break is preserved as a literal character in the value, so a quoted
argument can span multiple lines.

```
# Both --title and --tags receive a single value each.
--title "Grand Total"
--tags  '  keep   the   spaces  '
```

##### Common mistakes

- **Unclosed quotes** are implicitly closed at end-of-file: whatever
  content follows the opening quote — including any intervening
  newlines — becomes part of a single token. Watch out for this: a
  stray `"` or `'` will silently gobble everything up to the end of the
  file (or the matching quote) into one argument.
- **Mismatched quotes** (opening with `"` and closing with `'`, or vice
  versa) behave the same way — the second quote is treated as literal
  content inside the still-open segment.
- **Escaping in the wrong style** — writing `'a\nb'` produces the literal
  four characters `a\nb`, not `a<newline>b`. Use double quotes if you want
  the newline.

#### Comments

Use `#` to add comments to response files:

```
# Configuration for production build
--release
--optimize-for-size
--output production.app  # Output directory
```

#### Nested Response Files

Response files can reference other response files:

```
# main.txt
@common-options.txt
--specific-flag
@environment-config.txt
```

```
# common-options.txt
--verbose
--log-level debug
```

```
# environment-config.txt
--api-endpoint https://api.example.com
--timeout 30
```

The response-file prefix is only recognized at the start of an
*unquoted* token, so a quoted value that happens to start with the
prefix character — `'@daily'` or `"@admin"`, using the default `@`
prefix — is passed through literally instead of being expanded; see
[Quoted Arguments](#quoted-arguments).

### Error Handling

Swift Argument Parser reports four kinds of response-file errors: the
referenced file doesn't exist, the file couldn't be read (for example, a
permissions problem), the file's content is malformed (such as an
argument with mismatched quotes), and two files include each other —
directly or transitively — or nesting goes past the maximum depth.

When the input contains at least one `@file` reference, parsing errors
— including ordinary argument errors, not just response-file errors —
also include a block that pinpoints the offending argument's file and
line, along with the chain of includes that led there:

```bash
$ cat args.txt
--name
Taylor
--count=foo

$ mytool @args.txt
Error: The value 'foo' is invalid for '--count <count>'
  at args.txt:3
```

```bash
$ mytool @missing.txt
Error: Response file not found: missing.txt
```

### Inspecting Source Locations

To see where every parsed value came from — not just the one that
failed — pass the experimental `--experimental-dump-arguments-source-location`
flag instead of a command's normal arguments. It parses the command
line as usual, then prints the resulting value tree with each value's
origin, instead of running the command:

```bash
$ cat deploy.txt
--env
prod

$ mytool deploy @deploy.txt --experimental-dump-arguments-source-location
deploy
    ├── --env = prod
          at deploy.txt:2
          included from argv[1]
    └── --verbose = false   (default)
```

Pass `--experimental-dump-arguments-source-location=json` for the same
tree as machine-readable JSON. See <doc:ExperimentalFeatures> for this
flag's stability guarantees.

