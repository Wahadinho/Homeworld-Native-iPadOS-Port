
Build & Reproduction Guide From Scratch (BUILD.md)

Complete step-by-step instructions to reproduce the Homeworld (1999) Native iPadOS Port from upstream open-source code using gh and the scripts/patches in this repository.

1. Prerequisites

• macOS (Apple Silicon or Intel) with Xcode (iOS/iPadOS SDK 15.0+) and Xcode Command Line Tools
• Homebrew packages: cmake, ninja, git, gh (GitHub CLI)
• Your own legally obtained Homeworld (1999) data files: Homeworld.big, HW_Comp.vce, and HW_Music.wxd

2. Clone Upstream Engine & Apply iPadOS Port Layer

Clone the open-source Homeworld SDL2 engine and apply the port patch and iOS platform files from this repository:
gh repo clone Wahadinho/Homeworld-Native-iPadOS-Port
cd Homeworld-Native-iPadOS-Port
PORT_ROOT="$(pwd)"
cd "$HOME"
git clone github.com Homeworld
cd "$HOME/Homeworld"
mkdir -p ios-port
cp -R "$PORT_ROOT/ios-port/"* ios-port/
cp "$PORT_ROOT/assets/icon.png" ./icon.png
chmod +x ios-port/build_ipa.sh
git apply "$PORT_ROOT/patches/homeworld-ipados-port.patch"

3. Build arm64 iOS Dependencies (SDL2 & GL4ES)

Compile static libSDL2.a and libGL.a (GL4ES) targeting arm64-apple-ios15.0:
mkdir -p "$HOME/Homeworld/ios-deps"
cd "$HOME/Homeworld/ios-deps"
curl -L github.com -o SDL2.tar.gz
tar -xzf SDL2.tar.gz
cmake -S SDL2-2.30.11 -B sdl2-ios 
-G Xcode 
-DCMAKE_SYSTEM_NAME=iOS 
-DCMAKE_OSX_ARCHITECTURES=arm64 
-DCMAKE_OSX_DEPLOYMENT_TARGET=15.0 
-DSDL_SHARED=OFF 
-DSDL_STATIC=ON
cmake --build sdl2-ios --config Release -- -sdk iphoneos CODE_SIGNING_ALLOWED=NO
git clone github.com gl4es-src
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

4. Build & Package Homeworld-iPadOS.ipa

Run the automated build and packaging script:
cd "$HOME/Homeworld"
./ios-port/build_ipa.sh
The script automatically:
1. Generates the Xcode project via ios-port/CMakeLists.txt with IPHONEOS=1 and HOMEWORLD_BUILD_VERSION="".
2. Compiles the Release arm64 binary (Homeworld.app).
3. Resizes icon.png into all required iPad/iOS icon resolutions (sips).
4. Configures Info.plist (CFBundleIdentifier = vrkutak.com.hom, LSApplicationCategoryType = public.app-category.games, GCSupportsGameMode = true).
5. Zips Payload/Homeworld.app into Homeworld-iPadOS.ipa.

5. Sideload & Install Game Assets

1. Install Homeworld-iPadOS.ipa onto your iPad using SideStore, AltStore, Sideloadly, or LiveContainer.
2. Open the iPadOS Files app -> On My iPad -> Homeworld.
3. Copy Homeworld.big, HW_Comp.vce (or HW_comp.vce), and HW_Music.wxd into that directory.
4. Launch Homeworld in Landscape mode.
