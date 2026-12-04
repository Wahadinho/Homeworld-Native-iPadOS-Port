#!/bin/bash
set -e
ROOT_DIR="(cd "(dirname "$0")/.." && pwd)"
DEPS_DIR="1:-HOME/Homeworld/ios-deps}"
mkdir -p "$DEPS_DIR"
cd "$DEPS_DIR"
if [ ! -d "SDL2-2.30.11" ]; then
curl -L github.com -o SDL2.tar.gz
tar -xzf SDL2.tar.gz
fi
cmake -S SDL2-2.30.11 -B sdl2-ios 
-G Xcode 
-DCMAKE_SYSTEM_NAME=iOS 
-DCMAKE_OSX_ARCHITECTURES=arm64 
-DCMAKE_OSX_DEPLOYMENT_TARGET=15.0 
-DSDL_SHARED=OFF 
-DSDL_STATIC=ON
cmake --build sdl2-ios --config Release -- -sdk iphoneos CODE_SIGNING_ALLOWED=NO
if [ ! -d "gl4es-src" ]; then
git clone github.com gl4es-src
fi
cmake -S gl4es-src -B gl4es 
-G Xcode 
-DCMAKE_SYSTEM_NAME=iOS 
-DCMAKE_OSX_ARCHITECTURES=arm64 
-DCMAKE_OSX_DEPLOYMENT_TARGET=15.0 
-DSTATICLIB=ON 
-DNOX11=ON 
-DNOEGL=ON 
-DDEFAULT_ES=2
cmake --build gl4es --config Release -- -sdk iphoneos CODE_SIGNING_ALLOWED=NO
echo "GOTOVO! SDL2 i GL4ES arm64 biblioteke su spremne u: $DEPS_DIR"
