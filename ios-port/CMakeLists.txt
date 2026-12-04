cmake_minimum_required(VERSION 3.16)
project(HomeworldiPadOS C CXX OBJC)

set(ROOT_DIR "${CMAKE_CURRENT_SOURCE_DIR}/..")
set(DEPS_DIR "${ROOT_DIR}/ios-deps")
set(MISSIONS_GEN_DIR "${ROOT_DIR}/build-tools/homeworld.p")

file(GLOB SRC_GAME "${ROOT_DIR}/src/Game/*.c")
list(REMOVE_ITEM SRC_GAME "${ROOT_DIR}/src/Game/File_Mac.c" "${ROOT_DIR}/src/Game/Matrix-mult.c")
file(GLOB SRC_SHIPS "${ROOT_DIR}/src/Ships/*.c")
file(GLOB SRC_MISSIONS "${MISSIONS_GEN_DIR}/Mission*.c" "${MISSIONS_GEN_DIR}/Tutorial*.c")
file(GLOB SRC_CRC "${ROOT_DIR}/src/ThirdParty/CRC/*.c")
file(GLOB SRC_LZSS "${ROOT_DIR}/src/ThirdParty/LZSS/*.c")

set(SRC_SDL
    "${ROOT_DIR}/src/SDL/NetworkInterface.c"
    "${ROOT_DIR}/src/SDL/Queue.c"
    "${ROOT_DIR}/src/SDL/TimeoutTimer.c"
    "${ROOT_DIR}/src/SDL/Titan.c"
    "${ROOT_DIR}/src/SDL/TitanInterfaceC.c"
    "${ROOT_DIR}/src/SDL/avi.c"
    "${ROOT_DIR}/src/SDL/font.c"
    "${ROOT_DIR}/src/SDL/main.c"
    "${ROOT_DIR}/src/SDL/mainrgn.c"
    "${ROOT_DIR}/src/SDL/mixfft.c"
    "${ROOT_DIR}/src/SDL/mouse.c"
    "${ROOT_DIR}/src/SDL/prim2d.c"
    "${ROOT_DIR}/src/SDL/prim3d.c"
    "${ROOT_DIR}/src/SDL/render.c"
    "${ROOT_DIR}/src/SDL/rglu.c"
    "${ROOT_DIR}/src/SDL/rinit.c"
    "${ROOT_DIR}/src/SDL/screenshot.c"
    "${ROOT_DIR}/src/SDL/smixer.c"
    "${ROOT_DIR}/src/SDL/soundlow.c"
    "${ROOT_DIR}/src/SDL/sstream.c"
    "${ROOT_DIR}/src/SDL/texreg.c"
    "${ROOT_DIR}/src/SDL/utility.c"
    "${ROOT_DIR}/src/SDL/dct.c"
    "${ROOT_DIR}/src/SDL/fqcodec.c"
    "${ROOT_DIR}/src/SDL/fqeffect.c"
    "${ROOT_DIR}/src/SDL/fquant.c"
)



add_executable(Homeworld MACOSX_BUNDLE
    ${SRC_GAME}
    ${SRC_SHIPS}
    ${SRC_SDL}
    ${SRC_MISSIONS}
    ${SRC_CRC}
    ${SRC_LZSS}
    "${CMAKE_CURRENT_SOURCE_DIR}/wrapped_functions.h"
    "${CMAKE_CURRENT_SOURCE_DIR}/iOSSceneSupport.m"
)

set_target_properties(Homeworld PROPERTIES
    MACOSX_BUNDLE_INFO_PLIST "${CMAKE_CURRENT_SOURCE_DIR}/Info.plist"
    XCODE_ATTRIBUTE_CODE_SIGNING_ALLOWED "NO"
    XCODE_ATTRIBUTE_CODE_SIGNING_REQUIRED "NO"
    XCODE_ATTRIBUTE_CODE_SIGN_IDENTITY ""
    XCODE_ATTRIBUTE_TARGETED_DEVICE_FAMILY "2"
    XCODE_ATTRIBUTE_PRODUCT_BUNDLE_IDENTIFIER "org.gardensofkadesh.homeworld.ipad"
    XCODE_ATTRIBUTE_IPHONEOS_DEPLOYMENT_TARGET "15.0"
)

target_include_directories(Homeworld PRIVATE
    "${CMAKE_CURRENT_SOURCE_DIR}"
    "${ROOT_DIR}/src/Game"
    "${ROOT_DIR}/src/Ships"
    "${ROOT_DIR}/src/SDL"
    "${ROOT_DIR}/src/Missions"
    "${MISSIONS_GEN_DIR}"
    "${ROOT_DIR}/build-tools"
    "${ROOT_DIR}/src/ThirdParty/CRC"
    "${ROOT_DIR}/src/ThirdParty/LZSS"
    "${ROOT_DIR}/src/ThirdParty/Titan"
    "${ROOT_DIR}/src/ThirdParty/stb"
    "${DEPS_DIR}/sdl2-ios/include"
    "${DEPS_DIR}/sdl2-ios/include-config-release/SDL2"
    "${DEPS_DIR}/SDL2-2.30.11/include"
    "${DEPS_DIR}/gl4es/include"
)

target_compile_definitions(Homeworld PRIVATE
    HAVE_CONFIG_H
    _REENTRANT
    _THREAD_SAFE
    GENERIC_ETGCALLFUNCTION
    ARM
    HW_PTR_64
    HW_PTR_64_FIX_ME
    _MACOSX
    _MACOSX_FIX_ANIM
    _MACOSX_FIX_LAN
    _MACOSX_FIX_GL
    _MACOSX_FIX_MISC
    HW_GAME_HOMEWORLD
    __IPHONEOS__=1
    HW_BUILD_FOR_DISTRIBUTION
    HOMEWORLD_BUILD_VERSION=""
)

target_compile_options(Homeworld PRIVATE
    -std=gnu11
    -O2
    -Wno-everything
)

target_link_libraries(Homeworld PRIVATE
    "${DEPS_DIR}/sdl2-ios/libSDL2main.a"
    "${DEPS_DIR}/sdl2-ios/libSDL2.a"
    "${DEPS_DIR}/gl4es/lib/libGL.a"
    "-framework UIKit"
    "-framework OpenGLES"
    "-framework Metal"
    "-framework QuartzCore"
    "-framework CoreAudio"
    "-framework AudioToolbox"
    "-framework AVFoundation"
    "-framework CoreMotion"
    "-framework GameController"
    "-framework CoreHaptics"
    "-framework CoreBluetooth"
    "-framework Foundation"
    "-framework CoreGraphics"
    "-framework Security"
    "-framework SystemConfiguration"
    "-liconv"
    "-lm"
)
