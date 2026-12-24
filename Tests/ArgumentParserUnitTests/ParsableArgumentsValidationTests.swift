//===----------------------------------------------------------------------===//
//
// This source file is part of the Swift Argument Parser open source project
//
// Copyright (c) 2020-2026 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
//===----------------------------------------------------------------------===//

import ArgumentParserTestHelpers
import Testing

@testable import ArgumentParser

@Suite struct ParsableArgumentsValidationTests {
  private struct A: ParsableCommand {
    @Option(help: "How many times to repeat 'phrase'.")
    var count: Int?

    @Argument(help: "The phrase to repeat.")
    var phrase: String

    enum CodingKeys: String, CodingKey {
      case count
      case phrase
    }

    mutating func run() throws {}
  }

  private struct B: ParsableCommand {
    @Option(help: "How many times to repeat 'phrase'.")
    var count: Int?

    @Argument(help: "The phrase to repeat.")
    var phrase: String

    mutating func run() throws {}
  }

  private struct C: ParsableCommand {
    @Option(help: "How many times to repeat 'phrase'.")
    var count: Int?

    @Argument(help: "The phrase to repeat.")
    var phrase: String

    enum CodingKeys: String, CodingKey {
      case phrase
    }

    mutating func run() throws {}
  }

  private struct D: ParsableArguments {
    @Argument(help: "The phrase to repeat.")
    var phrase: String

    @Option(help: "How many times to repeat 'phrase'.")
    var count: Int?

    enum CodingKeys: String, CodingKey {
      case count
    }
  }

  private struct E: ParsableArguments {
    @Argument(help: "The phrase to repeat.")
    var phrase: String

    @Option(help: "How many times to repeat 'phrase'.")
    var count: Int?

    @Flag(help: "Include a counter with each repetition.")
    var includeCounter: Bool = false

    enum CodingKeys: String, CodingKey {
      case count
    }
  }

  @Test func codingKeyValidation() throws {
    let parent = InputKey(name: "parentKey", parent: nil)
    #expect(CodingKeyValidator.validate(A.self, parent: parent) == nil)
    #expect(CodingKeyValidator.validate(B.self, parent: parent) == nil)

    let cError = try #require(
      CodingKeyValidator.validate(C.self, parent: parent)
        as? CodingKeyValidator.MissingKeysError,
      "Expected MissingKeysError"
    )
    #expect(
      cError.missingCodingKeys == [InputKey(name: "count", parent: parent)]
    )

    let dError = try #require(
      CodingKeyValidator.validate(D.self, parent: parent)
        as? CodingKeyValidator.MissingKeysError,
      "Expected MissingKeysError"
    )
    #expect(
      dError.missingCodingKeys == [
        InputKey(name: "phrase", parent: parent)
      ])

    let eError = try #require(
      CodingKeyValidator.validate(E.self, parent: parent)
        as? CodingKeyValidator.MissingKeysError,
      "Expected MissingKeysError"
    )
    #expect(
      eError.missingCodingKeys == [
        InputKey(name: "phrase", parent: parent),
        InputKey(name: "includeCounter", parent: parent),
      ])
  }

  private struct TypeWithInvalidDecoder: ParsableArguments {
    @Argument(help: "The phrase to repeat.")
    var phrase: String = ""

    @Option(help: "How many times to repeat 'phrase'.")
    var count: Int = 0

    init() {}

    init(from decoder: Decoder) throws {
      self.init()
    }
  }

  @Test func customDecoderValidation() throws {
    let parent = InputKey(name: "foo", parent: nil)
    if let error = CodingKeyValidator.validate(
      TypeWithInvalidDecoder.self, parent: parent)
      as? CodingKeyValidator.InvalidDecoderError
    {
      #expect(
        ObjectIdentifier(error.type)
          == ObjectIdentifier(TypeWithInvalidDecoder.self)
      )
    } else {
      Issue.record("Expected InvalidDecoderError")
    }
  }

  @available(macOS 10.15, macCatalyst 13, iOS 13, tvOS 13, watchOS 6, *)
  private struct AsyncCompletionOptionGroup: ParsableArguments {
    @Sendable static func asyncCompletion(
      _: [String],
      _: Int,
      _: String
    ) async -> [String] { [] }

    @Sendable static func syncCompletion(
      _: [String],
      _: Int,
      _: String
    ) -> [String] { [] }

    @Option(
      name: .customLong("opt"),
      help: "O",
      completion: .custom(asyncCompletion)
    )
    var option: Bool = false
    @Argument(help: "A", completion: .custom(asyncCompletion))
    var arg: String = ""
  }

  @available(macOS 10.15, macCatalyst 13, iOS 13, tvOS 13, watchOS 6, *)
  private struct TypeWithInvalidAsyncCompletions: ParsableCommand {
    @Option(
      name: .customLong("opt"),
      help: "O",
      completion: .custom(AsyncCompletionOptionGroup.asyncCompletion)
    )
    var option: Bool = false
    @Argument(
      help: "A",
      completion: .custom(AsyncCompletionOptionGroup.asyncCompletion)
    )
    var arg: String = ""
    @OptionGroup
    var og: AsyncCompletionOptionGroup
  }

  @available(macOS 10.15, macCatalyst 13, iOS 13, tvOS 13, watchOS 6, *)
  @Test func asyncCompletionsValidatorInvalidAsync() throws {
    let error = try #require(
      AsyncCompletionsValidator.validate(
        TypeWithInvalidAsyncCompletions.self,
        parent: InputKey(name: "foo", parent: nil)
      ) as? AsyncCompletionsValidator.Error,
      "Expected AsyncCompletionsValidator.Error"
    )
    #expect(
      error.invalidAsyncCompletions
        == [
          "TypeWithInvalidAsyncCompletions.option",
          "TypeWithInvalidAsyncCompletions.arg",
          "TypeWithInvalidAsyncCompletions.og.option",
          "TypeWithInvalidAsyncCompletions.og.arg",
        ]
    )
  }

  @available(macOS 10.15, macCatalyst 13, iOS 13, tvOS 13, watchOS 6, *)
  private struct TypeWithValidAsyncCompletions: AsyncParsableCommand {
    @Option(
      name: .customLong("opt"),
      help: "O",
      completion: .custom(AsyncCompletionOptionGroup.asyncCompletion)
    )
    var option: Bool = false
    @Argument(
      help: "A",
      completion: .custom(AsyncCompletionOptionGroup.asyncCompletion)
    )
    var arg: String = ""
    @OptionGroup
    var og: AsyncCompletionOptionGroup
  }

  @available(macOS 10.15, macCatalyst 13, iOS 13, tvOS 13, watchOS 6, *)
  @Test func asyncCompletionsValidatorValidAsync() throws {
    #expect(
      AsyncCompletionsValidator.validate(
        TypeWithValidAsyncCompletions.self,
        parent: InputKey(name: "foo", parent: nil)
      ) == nil
    )
  }

  @available(macOS 10.15, macCatalyst 13, iOS 13, tvOS 13, watchOS 6, *)
  private struct TypeWithValidSyncCompletions: ParsableCommand {
    @Option(
      name: .customLong("opt"),
      help: "O",
      completion: .custom(AsyncCompletionOptionGroup.syncCompletion)
    )
    var option: Bool = false
    @Argument(
      help: "A",
      completion: .custom(AsyncCompletionOptionGroup.syncCompletion)
    )
    var arg: String = ""
  }

  @available(macOS 10.15, macCatalyst 13, iOS 13, tvOS 13, watchOS 6, *)
  @Test func asyncCompletionsValidatorValidSync() throws {
    #expect(
      AsyncCompletionsValidator.validate(
        TypeWithValidSyncCompletions.self,
        parent: InputKey(name: "foo", parent: nil)
      ) == nil
    )
  }

  private struct F: ParsableArguments {
    @Argument()
    var phrase: String

    @Argument()
    var items: [Int] = []
  }

  private struct G: ParsableArguments {
    @Argument()
    var items: [Int] = []

    @Argument()
    var phrase: String
  }

  private struct H: ParsableArguments {
    @Argument()
    var items: [Int] = []

    @Option()
    var option: Bool
  }

  private struct I: ParsableArguments {
    @Argument()
    var name: String

    @OptionGroup()
    var options: F
  }

  private struct J: ParsableArguments {
    struct Options: ParsableArguments {
      @Argument()
      var numberOfItems: [Int] = []
    }

    @OptionGroup()
    var options: Options

    @Argument()
    var phrase: String
  }

  private struct K: ParsableArguments {
    struct Options: ParsableArguments {
      @Argument()
      var items: [Int] = []
    }

    @Argument()
    var phrase: String

    @OptionGroup()
    var options: Options
  }

  // Compilation test to verify that property wrappers can be written without ()
  private struct L: ParsableArguments {
    struct Options: ParsableArguments {
      @Argument var items: [Int] = []
    }

    @Argument var foo: String
    @Option var bar: String
    @OptionGroup var options: Options
    @Flag var flag = false
  }

  @Test func positionalArgumentsValidation() throws {
    let parent = InputKey(name: "foo", parent: nil)
    #expect(
      PositionalArgumentsValidator.validate(A.self, parent: parent) == nil)
    #expect(
      PositionalArgumentsValidator.validate(F.self, parent: parent) == nil)
    #expect(
      PositionalArgumentsValidator.validate(H.self, parent: parent) == nil)
    #expect(
      PositionalArgumentsValidator.validate(I.self, parent: parent) == nil)
    #expect(
      PositionalArgumentsValidator.validate(K.self, parent: parent) == nil)

    if let error = PositionalArgumentsValidator.validate(G.self, parent: parent)
      as? PositionalArgumentsValidator.Error
    {
      #expect(error.positionalArgumentFollowingRepeated == "phrase")
      #expect(error.repeatedPositionalArgument == "items")
    } else {
      Issue.record("Expected PositionalArgumentsValidator.Error")
    }

    if let error = PositionalArgumentsValidator.validate(J.self, parent: parent)
      as? PositionalArgumentsValidator.Error
    {
      #expect(error.positionalArgumentFollowingRepeated == "phrase")
      #expect(error.repeatedPositionalArgument == "numberOfItems")
    } else {
      Issue.record("Expected PositionalArgumentsValidator.Error")
    }
  }

  @Test func requiredPositionalArgumentAfterOptionalIsInvalid() throws {
    struct Arguments: ParsableArguments {
      @Argument var first: String?
      @Argument var second: String
    }

    #expect(throws: ParsableArgumentsValidationError.self) {
      try Arguments._validate(parent: nil)
    }
  }

  #if DEBUG && compiler(>=6.2) && (os(macOS) || os(Linux) || os(Windows) || os(FreeBSD) || os(OpenBSD))
  @Test func parsingOptionalBeforeRequiredExits() async throws {
    let result = try await #require(
      processExitsWith: .exitCode(1),
      observing: [\.standardErrorContent]
    ) {
      struct Arguments: ParsableArguments {
        @Argument var first: String?
        @Argument var second: String
      }

      _ = try Arguments.parse(["foo"])
    }

    let diagnostic = String(
      decoding: result.standardErrorContent, as: UTF8.self
    )
    .split(whereSeparator: \.isWhitespace)
    .joined(separator: " ")
    #expect(
      diagnostic.contains(
        "Can't have a required positional argument `second` following an "
          + "optional positional argument `first`."
      ))
  }
  #endif

  @Test func requiredPositionalArgumentAfterDefaultIsInvalid() throws {
    struct Arguments: ParsableArguments {
      @Argument var first: String = "default"
      @Argument var second: String
    }

    #expect(throws: ParsableArgumentsValidationError.self) {
      try Arguments._validate(parent: nil)
    }
  }

  @Test func requiredPositionalArgumentAfterOptionalGroupIsInvalid() throws {
    struct Options: ParsableArguments {
      @Argument var first: String?
    }

    struct Arguments: ParsableArguments {
      @OptionGroup var options: Options
      @Argument var second: String
    }

    #expect(throws: ParsableArgumentsValidationError.self) {
      try Arguments._validate(parent: nil)
    }
  }

  @Test func optionalPositionalArgumentsAfterRequiredAreValid() throws {
    struct Arguments: ParsableArguments {
      @Option var unrelated: String?
      @Argument var first: String
      @Argument var second: String?
      @Argument var third: String = "default"
    }

    try Arguments._validate(parent: nil)
    let arguments = try Arguments.parse(["value"])
    #expect(arguments.first == "value")
    #expect(arguments.second == nil)
    #expect(arguments.third == "default")
  }

  // MARK: UniqueNamesValidator tests
  fileprivate static let unexpectedErrorMessage =
    "Expected error of type `UniqueNamesValidator.Error`, but got something else."

  // MARK: Names are unique
  fileprivate struct DifferentNames: ParsableArguments {
    @Option()
    var foo: String

    @Option()
    var bar: String
  }

  @Test func uniqueNamesValidation_NoViolation() throws {
    let parent = InputKey(name: "foo", parent: nil)
    #expect(
      UniqueNamesValidator.validate(
        DifferentNames.self, parent: parent) == nil)
  }

  // MARK: One name is duplicated
  fileprivate struct TwoOfTheSameName: ParsableCommand {
    @Option()
    var foo: String

    @Option(name: .customLong("foo"))
    var notActuallyFoo: String
  }

  @Test func uniqueNamesValidation_TwoOfSameName() throws {
    if let error = UniqueNamesValidator.validate(
      TwoOfTheSameName.self, parent: nil)
      as? UniqueNamesValidator.Error
    {
      #expect(
        error.description
          == "Multiple (2) `Option` or `Flag` arguments are named \"--foo\".")
    } else {
      Issue.record(Comment(rawValue: Self.unexpectedErrorMessage))
    }
  }

  // MARK: Multiple names are duplicated
  fileprivate struct MultipleUniquenessViolations: ParsableArguments {
    @Option()
    var foo: String

    @Option(name: .customLong("foo"))
    var notActuallyFoo: String

    @Option()
    var bar: String

    @Flag(name: .customLong("bar"))
    var notBar: Bool = false

    @Option(name: [.long, .customLong("help", withSingleDash: true)])
    var help: String
  }

  @Test func uniqueNamesValidation_TwoDuplications() throws {
    let parent = InputKey(name: "option", parent: nil)
    if let error = UniqueNamesValidator.validate(
      MultipleUniquenessViolations.self, parent: parent)
      as? UniqueNamesValidator.Error
    {
      #expect(
        /// The `Mirror` reflects the properties `foo` and `bar` in a random order each time it's built.
        error.description == """
          Multiple (2) `Option` or `Flag` arguments are named \"--bar\".
          Multiple (2) `Option` or `Flag` arguments are named \"--foo\".
          """
          || error.description == """
            Multiple (2) `Option` or `Flag` arguments are named \"--foo\".
            Multiple (2) `Option` or `Flag` arguments are named \"--bar\".
            """
      )
    } else {
      Issue.record(Comment(rawValue: Self.unexpectedErrorMessage))
    }
  }

  // MARK: Argument has multiple names and one is duplicated
  fileprivate struct MultipleNamesPerArgument: ParsableCommand {
    @Flag(name: [.customShort("v"), .customLong("very-chatty")])
    var verbose: Bool = false

    enum Versimilitude: String, ExpressibleByArgument {
      case yes
      case some
      case none
    }

    @Option(name: .customShort("v"))
    var versimilitude: Versimilitude
  }

  @Test func uniqueNamesValidation_ArgumentHasMultipleNames() throws {
    if let error = UniqueNamesValidator.validate(
      MultipleNamesPerArgument.self, parent: nil)
      as? UniqueNamesValidator.Error
    {
      #expect(
        error.description
          == "Multiple (2) `Option` or `Flag` arguments are named \"-v\".")
    } else {
      Issue.record(Comment(rawValue: Self.unexpectedErrorMessage))
    }
  }

  // MARK: One name duplicated several times
  fileprivate struct FourDuplicateNames: ParsableArguments {
    @Option()
    var foo: String

    @Option(name: .customLong("foo"))
    var notActuallyFoo: String

    @Flag(name: .customLong("foo"))
    var stillNotFoo: Bool = false

    enum Numbers: Int, ExpressibleByArgument {
      case one = 1
      case two
      case three
    }

    @Option(name: .customLong("foo"))
    var alsoNotFoo: Numbers
  }

  @Test func uniqueNamesValidation_MoreThanTwoDuplications() throws {
    if let error = UniqueNamesValidator.validate(
      FourDuplicateNames.self, parent: nil)
      as? UniqueNamesValidator.Error
    {
      #expect(
        error.description
          == "Multiple (4) `Option` or `Flag` arguments are named \"--foo\".")
    } else {
      Issue.record(Comment(rawValue: Self.unexpectedErrorMessage))
    }
  }

  // MARK: EnumerableFlag has first letter duplication

  fileprivate struct DuplicatedFirstLettersShortNames: ParsableCommand {
    enum ExampleEnum: String, EnumerableFlag {
      case first
      case second
      case other
      case forth
      case fifth

      static func name(for value: ExampleEnum) -> NameSpecification {
        .short
      }
    }

    @Flag
    var enumFlag: ExampleEnum = .first
  }

  fileprivate struct DuplicatedFirstLettersLongNames: ParsableCommand {
    enum ExampleEnum: String, EnumerableFlag {
      case first
      case second
      case other
      case forth
      case fifth
    }

    @Flag
    var enumFlag2: ExampleEnum = .first
  }

  @Test func uniqueNamesValidation_DuplicatedFlagFirstLetters_ShortNames()
    throws
  {
    if let error = UniqueNamesValidator.validate(
      DuplicatedFirstLettersShortNames.self, parent: nil)
      as? UniqueNamesValidator.Error
    {
      #expect(
        error.description
          == "Multiple (3) `Option` or `Flag` arguments are named \"-f\".")
    } else {
      Issue.record(Comment(rawValue: Self.unexpectedErrorMessage))
    }
  }

  @Test func uniqueNamesValidation_DuplicatedFlagFirstLetters_LongNames() throws
  {
    #expect(
      UniqueNamesValidator.validate(
        DuplicatedFirstLettersLongNames.self, parent: nil) == nil)
  }

  // MARK: UniqueSubcommandNamesValidator tests
  fileprivate struct SubcommandFoo: ParsableCommand {
    static let configuration = CommandConfiguration(commandName: "foo")
  }

  fileprivate struct SubcommandAlsoFoo: ParsableCommand {
    static let configuration = CommandConfiguration(commandName: "foo")
  }

  fileprivate struct SubcommandBar: ParsableCommand {
    static let configuration = CommandConfiguration(
      commandName: "bar", aliases: ["b"])
  }

  fileprivate struct SubcommandAliasedFoo: ParsableCommand {
    static let configuration = CommandConfiguration(
      commandName: "baz", aliases: ["foo", "b"])
  }

  fileprivate struct UniqueSubcommands: ParsableCommand {
    static let configuration = CommandConfiguration(
      subcommands: [SubcommandFoo.self, SubcommandBar.self])
  }

  fileprivate struct DuplicateSubcommandNames: ParsableCommand {
    static let configuration = CommandConfiguration(
      subcommands: [SubcommandFoo.self, SubcommandAlsoFoo.self])
  }

  fileprivate struct DuplicateGroupedSubcommandNames: ParsableCommand {
    static let configuration = CommandConfiguration(
      subcommands: [SubcommandFoo.self],
      groupedSubcommands: [
        CommandGroup(name: "Group", subcommands: [SubcommandAlsoFoo.self])
      ])
  }

  fileprivate struct DuplicateSubcommandAliases: ParsableCommand {
    static let configuration = CommandConfiguration(
      subcommands: [
        SubcommandFoo.self, SubcommandBar.self, SubcommandAliasedFoo.self,
      ])
  }

  @Test func uniqueSubcommandNamesValidation_NoViolation() throws {
    #expect(
      UniqueSubcommandNamesValidator.validate(
        UniqueSubcommands.self, parent: nil) == nil)
    #expect(
      UniqueSubcommandNamesValidator.validate(
        DifferentNames.self, parent: nil) == nil)
  }

  @Test func uniqueSubcommandNamesValidation_DuplicateNames() throws {
    for command in [
      DuplicateSubcommandNames.self, DuplicateGroupedSubcommandNames.self,
    ] as [ParsableCommand.Type] {
      let error =
        UniqueSubcommandNamesValidator.validate(command, parent: nil)
        as? UniqueSubcommandNamesValidator.Error
      #expect(
        error?.description
          == "Multiple (2) subcommands are named or aliased \"foo\".")
    }
  }

  @Test func uniqueSubcommandNamesValidation_DuplicateAliases() throws {
    let error =
      UniqueSubcommandNamesValidator.validate(
        DuplicateSubcommandAliases.self, parent: nil)
      as? UniqueSubcommandNamesValidator.Error
    #expect(
      error?.description == """
        Multiple (2) subcommands are named or aliased "foo".
        Multiple (2) subcommands are named or aliased "b".
        """)
  }

  fileprivate struct HasOneNonsenseFlag: ParsableCommand {
    enum ExampleEnum: String, EnumerableFlag {
      case first
      case second
      case other
      case forth
      case fifth
    }

    @Flag
    var enumFlag: ExampleEnum = .first

    @Flag
    var fine: Bool = false

    @Flag(inversion: .prefixedNo)
    var alsoFine: Bool = false

    @Flag(inversion: .prefixedNo)
    var stillFine: Bool = true

    @Flag(inversion: .prefixedNo)
    var yetStillFine: Bool

    @Flag
    var nonsense: Bool = true
  }

  @Test func nonsenseFlagsValidation_OneFlag() throws {
    if let error = NonsenseFlagsValidator.validate(
      HasOneNonsenseFlag.self, parent: nil)
      as? NonsenseFlagsValidator.Error
    {
      #expect(
        error.description
          == """
          One or more Boolean flags is declared with an initial value of `true`. This results in the flag always being `true`, no matter whether the user specifies the flag or not.

          To resolve this error, change the default to `false`, provide a value for the `inversion:` parameter, or remove the `@Flag` property wrapper altogether.

          Affected flag(s):
          --nonsense
          """)
    } else {
      Issue.record(Comment(rawValue: Self.unexpectedErrorMessage))
    }
  }

  fileprivate struct MultipleNonsenseFlags: ParsableCommand {
    @Flag
    var stuff = true

    @Flag
    var nonsense = true

    @Flag
    var okay = false

    @Flag
    var moreNonsense = true
  }

  @Test func nonsenseFlagsValidation_MultipleFlags() throws {
    if let error = NonsenseFlagsValidator.validate(
      MultipleNonsenseFlags.self, parent: nil)
      as? NonsenseFlagsValidator.Error
    {
      #expect(
        error.description
          == """
          One or more Boolean flags is declared with an initial value of `true`. This results in the flag always being `true`, no matter whether the user specifies the flag or not.

          To resolve this error, change the default to `false`, provide a value for the `inversion:` parameter, or remove the `@Flag` property wrapper altogether.

          Affected flag(s):
          --stuff
          --nonsense
          --more-nonsense
          """)
    } else {
      Issue.record(Comment(rawValue: Self.unexpectedErrorMessage))
    }
  }
}

extension ParsableArgumentsValidationTests {
  @Test func missingValueForShortNameOptions() throws {
    struct SomeArgs: ParsableArguments {
      @Option(name: .shortAndLong)
      var xArg: Int
      @Option(name: .shortAndLong)
      var zArg: Int
      @Option(name: .customLong("long-with-x-or-y", withSingleDash: true))
      var other: Int?
    }

    expectErrorMessage(
      SomeArgs.self,
      ["-long_option_with_x_or_z"],
      """
      Unknown option '-long_option_with_x_or_z'
         or: Missing value for '-x <x-arg>' in '-long_option_with_x_or_z'
      """
    )
    // Including near-miss checking.
    expectErrorMessage(
      SomeArgs.self,
      ["-long-with-x-or-z"],
      """
      Unknown option '-long-with-x-or-z'. Did you mean '-long-with-x-or-y'?
         or: Missing value for '-x <x-arg>' in '-long-with-x-or-z'
      """
    )
    // Missing value for whole option.
    expectErrorMessage(
      SomeArgs.self, ["-x", "-z", "2"],
      "Missing value for '-x <x-arg>'"
    )
    // Standalone unexpected option.
    expectErrorMessage(
      SomeArgs.self, ["-x", "1", "-z", "2", "-q"],
      "Unknown option '-q'"
    )
  }
}
