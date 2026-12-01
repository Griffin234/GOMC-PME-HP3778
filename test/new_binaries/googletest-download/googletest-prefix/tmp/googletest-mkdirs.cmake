# Distributed under the OSI-approved BSD 3-Clause License.  See accompanying
# file LICENSE.rst or https://cmake.org/licensing for details.

cmake_minimum_required(VERSION ${CMAKE_VERSION}) # this file comes with cmake

# If CMAKE_DISABLE_SOURCE_CHANGES is set to true and the source directory is an
# existing directory in our source tree, calling file(MAKE_DIRECTORY) on it
# would cause a fatal error, even though it would be a no-op.
if(NOT EXISTS "/wsu/home/hp/hp37/hp3778/honors-thesis/GOMC-PME-HP3778/bin/googletest-src")
  file(MAKE_DIRECTORY "/wsu/home/hp/hp37/hp3778/honors-thesis/GOMC-PME-HP3778/bin/googletest-src")
endif()
file(MAKE_DIRECTORY
  "/wsu/home/hp/hp37/hp3778/honors-thesis/GOMC-PME-HP3778/bin/googletest-build"
  "/wsu/home/hp/hp37/hp3778/honors-thesis/GOMC-PME-HP3778/bin/googletest-download/googletest-prefix"
  "/wsu/home/hp/hp37/hp3778/honors-thesis/GOMC-PME-HP3778/bin/googletest-download/googletest-prefix/tmp"
  "/wsu/home/hp/hp37/hp3778/honors-thesis/GOMC-PME-HP3778/bin/googletest-download/googletest-prefix/src/googletest-stamp"
  "/wsu/home/hp/hp37/hp3778/honors-thesis/GOMC-PME-HP3778/bin/googletest-download/googletest-prefix/src"
  "/wsu/home/hp/hp37/hp3778/honors-thesis/GOMC-PME-HP3778/bin/googletest-download/googletest-prefix/src/googletest-stamp"
)

set(configSubDirs )
foreach(subDir IN LISTS configSubDirs)
    file(MAKE_DIRECTORY "/wsu/home/hp/hp37/hp3778/honors-thesis/GOMC-PME-HP3778/bin/googletest-download/googletest-prefix/src/googletest-stamp/${subDir}")
endforeach()
if(cfgdir)
  file(MAKE_DIRECTORY "/wsu/home/hp/hp37/hp3778/honors-thesis/GOMC-PME-HP3778/bin/googletest-download/googletest-prefix/src/googletest-stamp${cfgdir}") # cfgdir has leading slash
endif()
