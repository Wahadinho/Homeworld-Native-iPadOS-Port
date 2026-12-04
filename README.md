
Homeworld (1999) — Native iPadOS & iOS Port

A native arm64 C/Objective-C port of Relic Entertainment's Homeworld (1999) running natively on iPad (iPadOS 15.0+ / iPadOS 26) across Apple A12 Bionic and newer processors.
Verified on:
• iPad Air (Apple A16 Bionic, iPadOS 26) — Standalone Sideload & LiveContainer at full 2360x1640 (200% Retina Render Scale) with CoreAudio 48 kHz music & voiceovers and custom multi-touch tactical HUD.
Legal Note: This package contains open-source port files, patches, and build scripts only; supply your own original game data (Homeworld.big, HW_Comp.vce, HW_Music.wxd).

Architecture Overview

• Game Engine: Homeworld SDL2 C codebase compiled for arm64 iOS (__IPHONEOS__=1) driven at 60 Hz via SDL_iPhoneSetAnimationCallback.
• Graphics Pipeline: Fixed-function OpenGL 1.x calls translated by GL4ES into Apple OpenGL ES 2.0/3.0 (CAEAGLLayer FBO 1) at 2360x1640 Retina resolution (1180x820 UI coordinate space = 200% render scale).
• Audio & Storage: SDL2 CoreAudio mixer + APFS case-insensitive symlink bridge (HW_Comp.vce -> HW_comp.vce) inside the app's Documents/ sandbox.
• Tactical Touch HUD: Custom OpenGL HUD overlay (ESC, MENU, 1-10 control group drawer, formations, tactics, MOVE, SHIFT, PAN, FOCUS, SENSORS, OVERLAY, BUILD, RESEARCH, LAUNCH, DOCK, GUARD, HARVEST, SPECIAL, HYPER, STOP) paired with multi-touch gestures.

Documentation Index

1. docs/PART1_ENGINEERING_AND_FIXES.md — UIKit scene lifecycle, GL4ES FBO binding, 60 Hz main loop, and APFS case-sensitivity fixes.
2. docs/PART2_BUILD_AND_PACKAGING.md — Step-by-step CMake/Xcode arm64 build, icon generation, Info.plist Game Mode setup, and .ipa packaging.
3. docs/PART3_ARCHITECTURE_AND_CONTROLS.md — Complete multi-touch gesture map and tactical HUD controls reference.

Quick Setup

1. Sideload Homeworld-iPadOS.ipa (://vrkutak.com.hom) using SideStore, AltStore, Sideloadly, or LiveContainer.
2. Open the iPadOS Files app -> On My iPad -> Homeworld and copy Homeworld.big, HW_Comp.vce (or HW_comp.vce), and HW_Music.wxd into that folder.
3. Launch Homeworld in Landscape orientation.

## Credits & Acknowledgments

- **Relic Entertainment** — Creators of the original **Homeworld (1999)** engine and classic space RTS masterpiece.
- **HomeworldSDL / Gardens of Kadesh Project** — Open-source SDL2 port and decompilation effort of the Homeworld 1.05 source release that made modern cross-platform builds possible.
- **ptitSeb (GL4ES)** — OpenGL 1.x/2.1 to OpenGL ES 2.0/3.0 translation library enabling fixed-function Homeworld rendering on Apple Silicon GPUs.
- **Simple DirectMedia Layer (SDL2)** — Cross-platform windowing, CoreAudio backend, and iOS/iPadOS `CADisplayLink` integration.
- **Virtualni Kutak (Wahadinho)** — Native iPadOS/iOS `arm64` port layer, `UIWindowScene` lifecycle bridge, Apple `CAEAGLLayer` FBO synchronization, APFS case-insensitive bridge, 200% Retina render scaling, and custom multi-touch tactical HUD.
