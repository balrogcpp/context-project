# GCC toolchain for Linux x86_64

if(CMAKE_HOST_SYSTEM_NAME STREQUAL "Linux" AND CMAKE_HOST_SYSTEM_PROCESSOR STREQUAL "x86_64")
  # Native build: use the system GCC
  set(cross_prefix "")
else()
  # Cross build: use a GCC built for the x86_64 Linux target
  set(CMAKE_SYSTEM_NAME Linux)
  set(CMAKE_SYSTEM_PROCESSOR x86_64)
  set(cross_prefix "x86_64-linux-gnu-")
endif()

# Compilers
set(CMAKE_C_COMPILER   ${cross_prefix}gcc)
set(CMAKE_CXX_COMPILER ${cross_prefix}g++)
set(CMAKE_ASM_COMPILER ${cross_prefix}gcc)

# Optional sysroot: cmake -DX86_64_SYSROOT=/path ...
list(APPEND CMAKE_TRY_COMPILE_PLATFORM_VARIABLES X86_64_SYSROOT)
if(X86_64_SYSROOT)
  set(CMAKE_SYSROOT "${X86_64_SYSROOT}")
  set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
  set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
  set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
  set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)
endif()
