set(SRC_DIR ${CMAKE_CURRENT_LIST_DIR})

# =============================================================================
# GameMaker iOS integration (optional)
# =============================================================================
set(EXT_GM_XCODEPROJ_OVERRIDE "/ABS/PATH/TO/GAME.xcodeproj" CACHE STRING "" FORCE)
set(EXT_GM_APP_TARGET_OVERRIDE "" CACHE STRING "" FORCE)

# =============================================================================
# Public headers for Apple XCFramework packaging
# =============================================================================
set(EXT_PUBLIC_HEADERS_IOS
    "${CMAKE_SOURCE_DIR}/src/ios/${PROJECT_NAME}_ios.h;${CMAKE_SOURCE_DIR}/code_gen/ios/${PROJECT_NAME}Internal_ios.h"
    CACHE STRING "Semicolon-separated list of public headers to embed in the iOS xcframework")

set(EXT_PUBLIC_HEADERS_TVOS
    "${CMAKE_SOURCE_DIR}/src/tvos/${PROJECT_NAME}_tvos.h;${CMAKE_SOURCE_DIR}/code_gen/tvos/${PROJECT_NAME}Internal_tvos.h"
    CACHE STRING "Semicolon-separated list of public headers to embed in the tvOS xcframework")

# =============================================================================
# Sources: one engine (src/native) on every platform; iOS adds its Objective-C++ entry points.
# =============================================================================
file(GLOB TARGET_SRCS CONFIGURE_DEPENDS "${SRC_DIR}/native/*.cpp")

if(APPLE)
  if(CMAKE_OSX_SYSROOT MATCHES "iphone")
    file(GLOB _IOS_SRCS CONFIGURE_DEPENDS "${SRC_DIR}/ios/*.mm" "${SRC_DIR}/ios/*.cpp")
    list(APPEND TARGET_SRCS ${_IOS_SRCS})
    list(APPEND TARGET_SRCS "${SRC_DIR}/apple/sa_phonon_ios.cpp") # what Valve's libphonon.a expects and does not bring
  endif()
  # miniaudio uses CoreAudio through Objective-C on Apple platforms: compiled through an .mm wrapper
  enable_language(OBJCXX)
  list(REMOVE_ITEM TARGET_SRCS "${SRC_DIR}/native/sa_miniaudio.cpp")
  list(APPEND TARGET_SRCS "${SRC_DIR}/apple/sa_miniaudio_apple.mm")
  target_link_libraries(${PROJECT_NAME} PRIVATE "-framework CoreAudio" "-framework AudioToolbox" "-framework AVFoundation" "-framework Foundation")
endif()

target_sources(${PROJECT_NAME} PRIVATE ${TARGET_SRCS})
target_include_directories(${PROJECT_NAME} PRIVATE "${SRC_DIR}" "${SRC_DIR}/native")

# no folder names of the building machine in the compiled files
if(MSVC)
  target_link_options(${PROJECT_NAME} PRIVATE /PDBALTPATH:%_PDB%)
else()
  target_compile_options(${PROJECT_NAME} PRIVATE "-ffile-prefix-map=${CMAKE_SOURCE_DIR}=.")
endif()
