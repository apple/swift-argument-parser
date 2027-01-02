cmake_minimum_required(VERSION 3.29)

# Due to a bug in CMake, we need to enable the C language before we can use
# GNUInstallDirs.
project(swift-argument-parser
  LANGUAGES C Swift)

option(BUILD_EXAMPLES "Build Example Programs" TRUE)
option(BUILD_SHARED_LIBS "Build shared libraries by default" YES)

list(APPEND CMAKE_MODULE_PATH ${CMAKE_CURRENT_SOURCE_DIR}/cmake/modules)

set(CMAKE_ARCHIVE_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/lib)
set(CMAKE_LIBRARY_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/lib)
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/bin)

set(CMAKE_Swift_MODULE_DIRECTORY ${CMAKE_BINARY_DIR}/swift)

# Ninja does not pass the macOS deployment target to Swift (CMake #26174).
if(CMAKE_SYSTEM_NAME STREQUAL "Darwin" AND CMAKE_GENERATOR MATCHES "^Ninja"
    AND CMAKE_OSX_DEPLOYMENT_TARGET AND NOT CMAKE_Swift_COMPILER_TARGET
    AND NOT CMAKE_Swift_FLAGS MATCHES "(^| )-target( |$)")
  set(swift_arch "${CMAKE_OSX_ARCHITECTURES}")
  if(NOT swift_arch)
    set(swift_arch "${CMAKE_SYSTEM_PROCESSOR}")
  endif()
  if(NOT swift_arch MATCHES ";")
    set(swift_target "${swift_arch}-apple-macosx${CMAKE_OSX_DEPLOYMENT_TARGET}")
    add_compile_options("$<$<COMPILE_LANGUAGE:Swift>:-target;${swift_target}>")
    add_link_options("$<$<LINK_LANGUAGE:Swift>:-target;${swift_target}>")
  endif()
endif()

include(CTest)

include(GNUInstallDirs)
include(SwiftSupport)

if(NOT APPLE)
  find_package(dispatch CONFIG)
  find_package(Foundation CONFIG)
  if(BUILD_TESTING)
    find_package(XCTest CONFIG)
    find_package(Testing CONFIG)
  endif()
endif()

add_subdirectory(Sources)
if(BUILD_EXAMPLES)
  add_subdirectory(Examples)
endif()
if(BUILD_TESTING)
  add_subdirectory(Tests)
endif()

add_subdirectory(cmake/modules)
