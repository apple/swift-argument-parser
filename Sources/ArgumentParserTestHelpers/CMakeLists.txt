add_library(ArgumentParserTestHelpers
  TemporaryFileFixture.swift
  TestHelpers.swift
  TestHelpers+SwiftTesting.swift
  TestHelpers+SwiftTesting+Tags.swift
  TestHelpers+SwiftTesting+Traits.swift)
set_target_properties(ArgumentParserTestHelpers PROPERTIES
  INTERFACE_INCLUDE_DIRECTORIES ${CMAKE_Swift_MODULE_DIRECTORY})
target_compile_options(ArgumentParserTestHelpers PRIVATE
  -package-name swift_argument_parser)
target_link_libraries(ArgumentParserTestHelpers PUBLIC
  ArgumentParser
  ArgumentParserToolInfo)
if(Foundation_FOUND)
  target_link_libraries(ArgumentParserTestHelpers PUBLIC
    Foundation)
endif()
if(XCTest_Found)
  target_link_libraries(ArgumentParserTestHelpers PUBLIC
    XCTest)
endif()
if(Testing_FOUND)
  target_link_libraries(ArgumentParserTestHelpers PUBLIC
    Testing)
endif()
