# Distributed under the OSI-approved BSD 3-Clause License.  See accompanying
# file LICENSE.rst or https://cmake.org/licensing for details.

cmake_minimum_required(VERSION ${CMAKE_VERSION}) # this file comes with cmake

if(EXISTS "/wsu/home/hp/hp37/hp3778/honors-thesis/GOMC-PME-HP3778/bin/googletest-download/googletest-prefix/src/googletest-stamp/googletest-gitclone-lastrun.txt" AND EXISTS "/wsu/home/hp/hp37/hp3778/honors-thesis/GOMC-PME-HP3778/bin/googletest-download/googletest-prefix/src/googletest-stamp/googletest-gitinfo.txt" AND
  "/wsu/home/hp/hp37/hp3778/honors-thesis/GOMC-PME-HP3778/bin/googletest-download/googletest-prefix/src/googletest-stamp/googletest-gitclone-lastrun.txt" IS_NEWER_THAN "/wsu/home/hp/hp37/hp3778/honors-thesis/GOMC-PME-HP3778/bin/googletest-download/googletest-prefix/src/googletest-stamp/googletest-gitinfo.txt")
  message(VERBOSE
    "Avoiding repeated git clone, stamp file is up to date: "
    "'/wsu/home/hp/hp37/hp3778/honors-thesis/GOMC-PME-HP3778/bin/googletest-download/googletest-prefix/src/googletest-stamp/googletest-gitclone-lastrun.txt'"
  )
  return()
endif()

# Even at VERBOSE level, we don't want to see the commands executed, but
# enabling them to be shown for DEBUG may be useful to help diagnose problems.
cmake_language(GET_MESSAGE_LOG_LEVEL active_log_level)
if(active_log_level MATCHES "DEBUG|TRACE")
  set(maybe_show_command COMMAND_ECHO STDOUT)
else()
  set(maybe_show_command "")
endif()

execute_process(
  COMMAND ${CMAKE_COMMAND} -E rm -rf "/wsu/home/hp/hp37/hp3778/honors-thesis/GOMC-PME-HP3778/bin/googletest-src"
  RESULT_VARIABLE error_code
  ${maybe_show_command}
)
if(error_code)
  message(FATAL_ERROR "Failed to remove directory: '/wsu/home/hp/hp37/hp3778/honors-thesis/GOMC-PME-HP3778/bin/googletest-src'")
endif()

# try the clone 1 + N times in case there is an odd git clone issue
set(error_code 1)
set(number_of_tries 0)
math(EXPR max_tries "1 + 2")
while(error_code AND number_of_tries LESS ${max_tries})
  if(number_of_tries GREATER 0 AND 0 GREATER 0)
    message(STATUS "Retry #${number_of_tries}, waiting 0 seconds before next attempt...")
    execute_process(COMMAND ${CMAKE_COMMAND} -E sleep 0)
  endif()
  execute_process(
    COMMAND "/usr/bin/git"
            clone --no-checkout --config "advice.detachedHead=false" "https://github.com/google/googletest.git" "googletest-src"
    WORKING_DIRECTORY "/wsu/home/hp/hp37/hp3778/honors-thesis/GOMC-PME-HP3778/bin"
    RESULT_VARIABLE error_code
    ${maybe_show_command}
  )
  math(EXPR number_of_tries "${number_of_tries} + 1")
endwhile()
if(number_of_tries GREATER 1)
  message(NOTICE "Had to git clone more than once: ${number_of_tries} times.")
endif()
if(error_code)
  message(FATAL_ERROR "Failed to clone repository:\n  'https://github.com/google/googletest.git'")
endif()

execute_process(
  COMMAND "/usr/bin/git"
          checkout "main" --
  WORKING_DIRECTORY "/wsu/home/hp/hp37/hp3778/honors-thesis/GOMC-PME-HP3778/bin/googletest-src"
  RESULT_VARIABLE error_code
  ${maybe_show_command}
)
if(error_code)
  message(FATAL_ERROR "Failed to checkout tag: 'main'")
endif()

set(init_submodules TRUE)
if(init_submodules)
  execute_process(
    COMMAND "/usr/bin/git" 
            submodule update --recursive --init 
    WORKING_DIRECTORY "/wsu/home/hp/hp37/hp3778/honors-thesis/GOMC-PME-HP3778/bin/googletest-src"
    RESULT_VARIABLE error_code
    ${maybe_show_command}
  )
endif()
if(error_code)
  message(FATAL_ERROR "Failed to update submodules in: '/wsu/home/hp/hp37/hp3778/honors-thesis/GOMC-PME-HP3778/bin/googletest-src'")
endif()

# Complete success, update the script-last-run stamp file:
#
execute_process(
  COMMAND ${CMAKE_COMMAND} -E copy "/wsu/home/hp/hp37/hp3778/honors-thesis/GOMC-PME-HP3778/bin/googletest-download/googletest-prefix/src/googletest-stamp/googletest-gitinfo.txt" "/wsu/home/hp/hp37/hp3778/honors-thesis/GOMC-PME-HP3778/bin/googletest-download/googletest-prefix/src/googletest-stamp/googletest-gitclone-lastrun.txt"
  RESULT_VARIABLE error_code
  ${maybe_show_command}
)
if(error_code)
  message(FATAL_ERROR "Failed to copy script-last-run stamp file: '/wsu/home/hp/hp37/hp3778/honors-thesis/GOMC-PME-HP3778/bin/googletest-download/googletest-prefix/src/googletest-stamp/googletest-gitclone-lastrun.txt'")
endif()
