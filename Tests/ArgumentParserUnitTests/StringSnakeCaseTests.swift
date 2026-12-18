//===----------------------------------------------------------------------===//
//
// This source file is part of the Swift Argument Parser open source project
//
// Copyright (c) 2020-2025 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
//===----------------------------------------------------------------------===//

import Testing

@testable import ArgumentParser

@Suite
struct StringSnakeCaseTests {
  @Test(
    arguments: [
      ("simpleOneTwo", "simple_one_two"),
      ("myURL", "my_url"),
      ("singleCharacterAtEndX", "single_character_at_end_x"),
      ("thisIsAnXMLProperty", "this_is_an_xml_property"),
      ("single", "single"),  // no underscore
      ("", ""),  // don't die on empty string
      ("a", "a"),  // single character
      ("aA", "a_a"),  // two characters
      ("version4Thing", "version4_thing"),  // numerics
      // only insert underscore before first all caps
      ("partCAPS", "part_caps"),
      // switch back and forth caps.
      ("partCAPSLowerAGAIN", "part_caps_lower_again"),
      // simple lowercase + underscore + more
      ("manyWordsInThisThing", "many_words_in_this_thing"),
      ("asdfĆqer", "asdf_ćqer"),
      ("already_snake_case", "already_snake_case"),
      ("dataPoint22", "data_point22"),
      ("dataPoint22Word", "data_point22_word"),
      ("_oneTwoThree", "_one_two_three"),
      ("oneTwoThree_", "one_two_three_"),
      ("__oneTwoThree", "__one_two_three"),
      ("oneTwoThree__", "one_two_three__"),
      ("_oneTwoThree_", "_one_two_three_"),
      ("__oneTwoThree", "__one_two_three"),
      ("__oneTwoThree__", "__one_two_three__"),
      ("_test", "_test"),
      ("_test_", "_test_"),
      ("__test", "__test"),
      ("test__", "test__"),
      // because Itai wanted to test this
      ("m͉̟̹y̦̳G͍͚͎̳r̤͉̤͕ͅea̲͕t͇̥̼͖U͇̝̠R͙̻̥͓̣L̥̖͎͓̪̫ͅR̩͖̩eq͈͓u̞e̱s̙t̤̺ͅ", "m͉̟̹y̦̳_g͍͚͎̳r̤͉̤͕ͅea̲͕t͇̥̼͖_u͇̝̠r͙̻̥͓̣l̥̖͎͓̪̫ͅ_r̩͖̩eq͈͓u̞e̱s̙t̤̺ͅ"),
      ("🐧🐟", "🐧🐟"),  // fishy emoji example?
      ("URLSession", "url_session"),
      ("RADAR", "radar"),
      ("Sample", "sample"),
      ("_Sample", "_sample"),
      ("_IAmAnAPPDeveloper", "_i_am_an_app_developer"),
    ]
  )
  func stringSnakeCase(value: String, expected: String) {
    #expect(value.convertedToSnakeCase() == expected)
  }

  @Test(
    arguments: [
      ("simpleOneTwo", "simple-one-two"),
      ("myURL", "my-url"),
      ("singleCharacterAtEndX", "single-character-at-end-x"),
      ("thisIsAnXMLProperty", "this-is-an-xml-property"),
      ("single", "single"),  // no underscore
      ("", ""),  // don't die on empty string
      ("a", "a"),  // single character
      ("aA", "a-a"),  // two characters
      ("version4Thing", "version4-thing"),  // numerics
      // only insert underscore before first all caps
      ("partCAPS", "part-caps"),
      // switch back and forth caps.
      ("partCAPSLowerAGAIN", "part-caps-lower-again"),
      // simple lowercase + underscore + more
      ("manyWordsInThisThing", "many-words-in-this-thing"),
      ("asdfĆqer", "asdf-ćqer"),
      ("already_snake_case", "already_snake_case"),
      ("dataPoint22", "data-point22"),
      ("dataPoint22Word", "data-point22-word"),
      ("_oneTwoThree", "_one-two-three"),
      ("oneTwoThree_", "one-two-three_"),
      ("__oneTwoThree", "__one-two-three"),
      ("oneTwoThree__", "one-two-three__"),
      ("_oneTwoThree_", "_one-two-three_"),
      ("__oneTwoThree", "__one-two-three"),
      ("__oneTwoThree__", "__one-two-three__"),
      ("_test", "_test"),
      ("_test_", "_test_"),
      ("__test", "__test"),
      ("test__", "test__"),
      // because Itai wanted to test this
      ("m͉̟̹y̦̳G͍͚͎̳r̤͉̤͕ͅea̲͕t͇̥̼͖U͇̝̠R͙̻̥͓̣L̥̖͎͓̪̫ͅR̩͖̩eq͈͓u̞e̱s̙t̤̺ͅ", "m͉̟̹y̦̳-g͍͚͎̳r̤͉̤͕ͅea̲͕t͇̥̼͖-u͇̝̠r͙̻̥͓̣l̥̖͎͓̪̫ͅ-r̩͖̩eq͈͓u̞e̱s̙t̤̺ͅ"),
      ("🐧🐟", "🐧🐟"),  // fishy emoji example?
      ("URLSession", "url-session"),
      ("RADAR", "radar"),
      ("Sample", "sample"),
      ("_Sample", "_-sample"),
      ("_IAmAnAPPDeveloper", "_-i-am-an-app-developer"),
    ]
  )
  func stringSnakeCaseWithSeparator(value: String, expected: String) {
    #expect(value.convertedToSnakeCase(separator: "-") == expected)
  }

  // ASCII names take a faster path: these check it against the expectations of
  // the general one, around separators, digits, multi-byte characters, the
  // bytes beside the letters, results either side of 15 bytes (stored inline or
  // allocated), names without uppercase letters (returned as they are), and
  // names long enough for the vectorized scan.
  @Test(
    arguments: [
      ("abcdefghijklNo", "_", "abcdefghijkl_no"),
      ("abcdefghijklmNo", "_", "abcdefghijklm_no"),
      ("alreadylowercase", "-", "alreadylowercase"),
      ("@A[Z`a{z", "_", "@_a[_z`a{z"),
      (
        "propertyNameLongEnoughToReachTheVectorLoopOfSixtyFourBytesOrMoreXY",
        "-",
        "property-name-long-enough-to-reach-the-vector-loop-of-sixty-four-bytes-or-more-xy"
      ),
      (
        "propertyNameLongEnoughToReachTheVectorLoopOfSixtyFourBytesOrMoreXYÉ",
        "_",
        "property_name_long_enough_to_reach_the_vector_loop_of_sixty_four_bytes_or_more_xyé"
      ),
      (
        "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz", "_",
        "abcdefghijklmnopqrstuvwxy_zabcdefghijklmnopqrstuvwxyz"
      ),
      ("my-URLThing", "-", "my-url-thing"),
      ("my_URLThing", "_", "my_url_thing"),
      ("a-B", "-", "a-b"),
      ("x-y_Z", "-", "x-y_-z"),
      ("aBC", "-", "a-bc"),
      ("AB", "-", "ab"),
      ("ABc", "_", "a_bc"),
      ("X1Y", "_", "x1_y"),
      ("HTTP2Server", "-", "http2-server"),
      ("CRLF\r\nThing", "_", "crlf\r\n_thing"),
      ("myURLThingÉ", "_", "my_url_thing_é"),
    ] as [(String, Character, String)]
  )
  func stringSnakeCaseWithEachSeparator(
    value: String, separator: Character, expected: String
  ) {
    #expect(value.convertedToSnakeCase(separator: separator) == expected)
  }

  @Test func substringSnakeCase() {
    let substring = "xxmyURLThing".dropFirst(2)
    #expect(substring.convertedToSnakeCase() == "my_url_thing")
    #expect(substring.dropLast(5).convertedToSnakeCase() == "my_url")
  }
}
