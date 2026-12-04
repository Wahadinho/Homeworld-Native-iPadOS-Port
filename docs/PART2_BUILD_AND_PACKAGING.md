
Part 2: Step-by-Step Build & Packaging Guide


Prerequisites

• macOS with Xcode & Command Line Tools (iphoneos SDK)
• CMake 3.20+
• Prebuilt arm64 static libraries for SDL2 and GL4ES under ios-deps/

Build & Package Script

Run ./ios-port/build_ipa.sh from the repository root:
1. Configures the Xcode iOS arm64 project via CMake (-DCMAKE_SYSTEM_NAME=iOS -DCMAKE_OSX_ARCHITECTURES=arm64 -DCMAKE_OSX_DEPLOYMENT_TARGET=15.0).
2. Builds the Release target (Homeworld.app).
3. Generates all required iPad/iOS icon sizes from icon.png using sips.
4. Updates Info.plist with CFBundleIdentifier = ://vrkutak.com.hom, LSApplicationCategoryType = public.app-category.games, and GCSupportsGameMode = true.
5. Packages Payload/Homeworld.app into Homeworld-iPadOS.ipa.
