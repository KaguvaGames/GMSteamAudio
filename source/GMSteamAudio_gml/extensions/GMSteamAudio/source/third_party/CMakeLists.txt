cmake_minimum_required(VERSION 3.18)

# =============================================================================
# third_party: Steam Audio (phonon) + the vendored single-file libraries.
#
#  - Steam Audio's headers are in third_party/steamaudio/include (committed).
#  - Its prebuilt libraries come from Valve's release zip (steamaudio_<ver>.zip, folder "steamaudio"), NOT committed:
#    set STEAMAUDIO_SDK_ROOT (CMake cache or environment variable) to the unzipped "steamaudio" folder, or put it at
#    third_party/steamaudio_sdk.
#  - Desktop / Android: the runtime library (phonon.dll, libphonon.dylib, libphonon.so) is copied next to ours.
#  - iOS: libphonon.a is linked statically into our static library / xcframework.
# =============================================================================

add_library(ext_third_party INTERFACE)

target_include_directories(ext_third_party INTERFACE
  "${CMAKE_CURRENT_LIST_DIR}/steamaudio/include"
  "${CMAKE_CURRENT_LIST_DIR}/vendor/miniaudio"
  "${CMAKE_CURRENT_LIST_DIR}/vendor/stb")

set(_EXT_TP_RUNTIME_DLLS "")

if(NOT STEAMAUDIO_SDK_ROOT AND DEFINED ENV{STEAMAUDIO_SDK_ROOT})
  set(STEAMAUDIO_SDK_ROOT "$ENV{STEAMAUDIO_SDK_ROOT}")
endif()
if(NOT STEAMAUDIO_SDK_ROOT)
  set(STEAMAUDIO_SDK_ROOT "${CMAKE_CURRENT_LIST_DIR}/steamaudio_sdk")
endif()
set(STEAMAUDIO_SDK_ROOT "${STEAMAUDIO_SDK_ROOT}" CACHE PATH "Valve's Steam Audio SDK folder (the 'steamaudio' folder of steamaudio_<ver>.zip)")
set(_SA_LIB "${STEAMAUDIO_SDK_ROOT}/lib")
message(STATUS "[third_party] STEAMAUDIO_SDK_ROOT = ${STEAMAUDIO_SDK_ROOT}")

function(_sa_require path)
  if(NOT EXISTS "${path}")
    message(FATAL_ERROR
      "[third_party] Steam Audio library not found: ${path}\n"
      "Download steamaudio_<version>.zip from https://github.com/ValveSoftware/steam-audio/releases, unzip it and set "
      "STEAMAUDIO_SDK_ROOT to its 'steamaudio' folder (searched: ${STEAMAUDIO_SDK_ROOT}).")
  endif()
endfunction()

if(WIN32)
  set(_imp "${_SA_LIB}/windows-x64/phonon.lib")
  set(_dll "${_SA_LIB}/windows-x64/phonon.dll")
  _sa_require("${_imp}")
  _sa_require("${_dll}")
  add_library(steamaudio_phonon SHARED IMPORTED GLOBAL)
  set_target_properties(steamaudio_phonon PROPERTIES IMPORTED_IMPLIB "${_imp}" IMPORTED_LOCATION "${_dll}")
  target_link_libraries(ext_third_party INTERFACE steamaudio_phonon)
  list(APPEND _EXT_TP_RUNTIME_DLLS "${_dll}")

elseif(APPLE)
  if((CMAKE_OSX_SYSROOT MATCHES "iphone") OR (CMAKE_SYSTEM_NAME STREQUAL "iOS"))
    set(_a "${_SA_LIB}/ios/libphonon.a")
    _sa_require("${_a}")
    target_link_libraries(ext_third_party INTERFACE "${_a}")
    target_link_options(ext_third_party INTERFACE "-framework" "Accelerate")
  else()
    set(_dylib "${_SA_LIB}/osx/libphonon.dylib")
    _sa_require("${_dylib}")
    add_library(steamaudio_phonon SHARED IMPORTED GLOBAL)
    set_target_properties(steamaudio_phonon PROPERTIES IMPORTED_LOCATION "${_dylib}")
    target_link_libraries(ext_third_party INTERFACE steamaudio_phonon)
    list(APPEND _EXT_TP_RUNTIME_DLLS "${_dylib}")
  endif()

elseif(ANDROID)
  if(CMAKE_ANDROID_ARCH_ABI STREQUAL "arm64-v8a")
    set(_abi_dir "android-armv8")
  elseif(CMAKE_ANDROID_ARCH_ABI STREQUAL "armeabi-v7a")
    set(_abi_dir "android-armv7")
  elseif(CMAKE_ANDROID_ARCH_ABI STREQUAL "x86_64")
    set(_abi_dir "android-x64")
  else()
    set(_abi_dir "android-x86")
  endif()
  set(_so "${_SA_LIB}/${_abi_dir}/libphonon.so")
  _sa_require("${_so}")
  add_library(steamaudio_phonon SHARED IMPORTED GLOBAL)
  set_target_properties(steamaudio_phonon PROPERTIES IMPORTED_LOCATION "${_so}")
  target_link_libraries(ext_third_party INTERFACE steamaudio_phonon log android OpenSLES)
  # phones with 16 KB memory pages refuse a library laid out for 4 KB ones (Google Play asks for this since Android 15)
  target_link_options(ext_third_party INTERFACE "-Wl,-z,max-page-size=16384")
  list(APPEND _EXT_TP_RUNTIME_DLLS "${_so}")

elseif(UNIX)
  set(_so "${_SA_LIB}/linux-x64/libphonon.so")
  _sa_require("${_so}")
  add_library(steamaudio_phonon SHARED IMPORTED GLOBAL)
  set_target_properties(steamaudio_phonon PROPERTIES IMPORTED_LOCATION "${_so}")
  target_link_libraries(ext_third_party INTERFACE steamaudio_phonon pthread dl m)
  list(APPEND _EXT_TP_RUNTIME_DLLS "${_so}")
endif()

set(EXT_TP_RUNTIME_DLLS "${_EXT_TP_RUNTIME_DLLS}" PARENT_SCOPE)
