add_library(UnitTests
  ParsableArgumentsValidationTests.swift
  CompletionScriptTests.swift
  DefaultAsFlagCompletionTests.swift
  DefaultAsFlagDumpHelpTests.swift
  DumpHelpGenerationTests.swift
  ErrorMessageTests.swift
  ExitCodeTests.swift
  HelpGenerationTests.swift
  HelpGenerationTests+AtArgument.swift
  HelpGenerationTests+AtOption.swift
  HelpGenerationTests+AtOptionDefaultAsFlag.swift
  HelpGenerationTests+GroupName.swift
  HelpGenerationTests+HelpBanner.swift
  InputOriginTests.swift
  MirrorTests.swift
  NameSpecificationTests.swift
  SendableTests.swift
  SequenceExtensionTests.swift
  SerializedCompletionSuites.swift
  SerializedTestSuite.swift
  ResponseFileExpanderTests.swift
  ResponseFileTokenizationTests.swift
  SplitArgumentTests.swift
  StringEditDistanceTests.swift
  StringSnakeCaseTests.swift
  StringTrimmedTests.swift
  StringWrappingTests.swift
  TreeTests.swift
  UsageGenerationTests.swift)
target_compile_options(UnitTests PRIVATE
  -package-name swift_argument_parser)
target_link_libraries(UnitTests PRIVATE
  ArgumentParser
  ArgumentParserTestHelpers)
