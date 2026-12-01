By submitting a pull request, you represent that you have the right to license
your contribution to Apple and the community, and agree by submitting the patch
that your contributions are licensed under the [Swift
license](https://swift.org/LICENSE.txt).

---

Before submitting the pull request, please make sure you have tested your
changes and that they follow the Swift project [guidelines for contributing
code](https://swift.org/contributing/#contributing-code).

## Pull request checklist

Many parts of the package need to stay in sync with each other. Before you
open a pull request, go through this list and update every part that your
change affects. Not every item applies to every change.

- **Write tests:** Add or update tests that cover your change. See
  [Where tests live](#where-tests-live) below.
- **Run tests:** Run `swift test` and make sure that all tests pass.
- **Formatting:** Run `Scripts/format.sh`, which formats the Swift files that
  git tracks with `swift format` and then lints them in strict mode. Add new
  files with `git add` first, or the script skips them.
- **Help output:** If your change affects the help or usage text, update the
  generators in `Sources/ArgumentParser/Usage/` and the expected output in the
  help, usage, and example tests.
- **Completion scripts:** If your change affects arguments, options, flags, or
  subcommands, check the bash, zsh, and fish generators in
  `Sources/ArgumentParser/Completions/` and update the completion script
  snapshots. All three generators build their scripts from the ToolInfo types,
  so a ToolInfo change can affect them too.
- **ToolInfo:** If your change adds or changes information about a command or
  argument, update the dump help output (`--experimental-dump-help`) in
  `Sources/ArgumentParser/Usage/DumpHelpGenerator.swift` and the types in
  `Sources/ArgumentParserToolInfo/ToolInfo.swift`. The current format is
  `ToolInfoV0` with a `serializationVersion` of `0`. Keep changes backward
  compatible: add new properties as optionals and decode them with
  `decodeIfPresent`. The `generate-manual` and `generate-docc-reference` tools
  only read version `0`, so open an issue to discuss any change that needs a
  new version.
- **Definition validation:** If your change adds a new kind of declaration or a
  new rule for how commands and arguments can be declared, add or update a
  validator in `Sources/ArgumentParser/Validators/`.
- **Documentation comments:** Add or update the DocC comments in the Swift
  source for every public symbol that you add or change.
- **Documentation catalog:** Update the articles in
  `Sources/ArgumentParser/Documentation.docc/Articles/` that describe the
  behavior you changed. When you add public API, list it in a Topics section:
  in the file in `Sources/ArgumentParser/Documentation.docc/Extensions/` named
  after the type it belongs to (for example `ParsableCommand.md`), or for a
  new type or article, in
  `Sources/ArgumentParser/Documentation.docc/ArgumentParser.md`.
- **Plugins and tools:** If your change affects the ToolInfo output, check the
  `generate-manual` and `generate-docc-reference` tools in `Tools/` and their
  snapshot tests, and the package plugins in `Plugins/` that run the tools.
- **CMake:** When you add, rename, or remove a Swift file, update the
  `CMakeLists.txt` file that lists the files of that target. For example,
  `Sources/ArgumentParser/CMakeLists.txt` lists the files in
  `Sources/ArgumentParser/` and its subfolders. The Swift Package Manager
  finds files on its own, but the CMake build only compiles the files listed
  there.
- **Changelog:** For a change that users can see, add an entry at the end of
  the relevant section under **Unreleased** in `CHANGELOG.md`.

### Where tests live

| If you change | Add or update tests in |
| :- | :- |
| Parsing, property wrappers, or command types (`Sources/ArgumentParser/Parsing/`, `Sources/ArgumentParser/Parsable Properties/`, `Sources/ArgumentParser/Parsable Types/`) | `Tests/ArgumentParserEndToEndTests/`, `Tests/ArgumentParserUnitTests/`, and `Tests/ArgumentParserPackageManagerTests/` |
| Help, usage, and error output (`Sources/ArgumentParser/Usage/`) | `Tests/ArgumentParserUnitTests/` (`HelpGenerationTests*.swift`, `UsageGenerationTests.swift`, `ErrorMessageTests.swift`), `Tests/ArgumentParserEndToEndTests/`, `Tests/ArgumentParserPackageManagerTests/HelpTests.swift`, and `Tests/ArgumentParserExampleTests/` |
| Completion scripts (`Sources/ArgumentParser/Completions/`) | `Tests/ArgumentParserUnitTests/` (`CompletionScriptTests.swift`, `DefaultAsFlagCompletionTests.swift`) and `Tests/ArgumentParserExampleTests/` |
| Dump help and ToolInfo (`Sources/ArgumentParser/Usage/DumpHelpGenerator.swift`, `Sources/ArgumentParserToolInfo/`) | `Tests/ArgumentParserUnitTests/` (`DumpHelpGenerationTests.swift`, `DefaultAsFlagDumpHelpTests.swift`) and `Tests/ArgumentParserToolInfoTests/` |
| Helpers in `Sources/ArgumentParser/Utilities/` | `Tests/ArgumentParserUnitTests/` (for example `TreeTests.swift`, `StringWrappingTests.swift`) |
| Definition validation (`Sources/ArgumentParser/Validators/`) | `Tests/ArgumentParserUnitTests/ParsableArgumentsValidationTests.swift` |
| `Tools/generate-manual/` | `Tests/ArgumentParserGenerateManualTests/` |
| `Tools/generate-docc-reference/` | `Tests/ArgumentParserGenerateDoccReferenceTests/` |
| The example commands in `Examples/` | `Tests/ArgumentParserExampleTests/` |

Many of these tests compare output against snapshot files in a `Snapshots`
folder next to the test. To update the snapshots after an intended change, run
the tests with the `RECORD_SNAPSHOTS` environment variable set, for example
`RECORD_SNAPSHOTS=1 swift test`. While recording, each snapshot test writes its
file and reports "Recorded new baseline" as a failure. Review the changes to
the snapshot files, then run `swift test` again without the variable and make
sure that it passes before you commit.
