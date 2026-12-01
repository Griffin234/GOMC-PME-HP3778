cmake_minimum_required(VERSION 3.18)

project(googletest-download NONE)

include(ExternalProject)
ExternalProject_Add(googletest
  GIT_REPOSITORY    https://github.com/google/googletest.git
  GIT_TAG           main
  SOURCE_DIR        "/wsu/home/hp/hp37/hp3778/honors-thesis/GOMC-PME-HP3778/bin/googletest-src"
  BINARY_DIR        "/wsu/home/hp/hp37/hp3778/honors-thesis/GOMC-PME-HP3778/bin/googletest-build"
  CONFIGURE_COMMAND ""
  BUILD_COMMAND     ""
  INSTALL_COMMAND   ""
  TEST_COMMAND      ""
)

