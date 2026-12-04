# 🚀 Homeworld (1999) — Native iPadOS & iOS Port

![Platform](https://shields.io)
![Architecture](https://shields.io)
![Language](https://shields.io)
![Graphics](https://shields.io)

A native `arm64` C/Objective-C port of Relic Entertainment's **Homeworld (1999)** running natively on iPad (iPadOS 15.0+ / iPadOS 26) across Apple A12 Bionic and newer processors.

> [!NOTE]
> **Verified Hardware:** Tested and verified on **iPad Air (Apple A16 Bionic, iPadOS 26)** via Standalone Sideload & LiveContainer at full `2360x1640` (200% Retina Render Scale) with CoreAudio 48 kHz music/voiceovers and custom multi-touch tactical HUD.

> [!IMPORTANT]
> **Legal Disclaimer:** This repository contains open-source port files, patches, and build scripts only. You must supply your own original game data files (`Homeworld.big`, `HW_Comp.vce`, `HW_Music.wxd`).

---

## 🏗️ Architecture Overview

The port bridges legacy 1999 desktop APIs with modern iPadOS frameworks using a layered `arm64` pipeline:

```mermaid
flowchart TD
    subgraph UserSpace["📱 iPadOS UI & Touch Layer"]
        Touch["Multi-Touch Gestures & Tactical HUD\n(1180x820 UI Coordinate Space)"]
        Scene["UIKit UIWindowScene & CADisplayLink\n(60 Hz Animation Callback)"]
    end

    subgraph CoreEngine["⚙️ Core Game Engine (arm64 C / SDL2)"]
        Engine["Homeworld 1.05 C Codebase\n(__IPHONEOS__=1)"]
        HUD["Custom OpenGL Tactical HUD Overlay\n(Control Groups, Formations, Commands)"]
    end

    subgraph Subsystems["🔌 Hardware & OS Abstraction"]
        GL4ES["GL4ES Translation Layer\n(OpenGL 1.x → OpenGL ES 2.0/3.0)"]
        Audio["SDL2 CoreAudio Mixer\n(48 kHz Music & Voiceovers)"]
        Storage["APFS Case-Insensitive Symlink Bridge\n(HW_Comp.vce → HW_comp.vce)"]
    end

    subgraph Hardware["🖥️ Apple Silicon Hardware & Sandbox"]
        GPU["Apple GPU / CAEAGLLayer FBO 1\n(2360x1640 @ 200% Retina Scale)"]
        Sandbox["iPadOS App Documents/ Sandbox\n(Homeworld.big, .vce, .wxd)"]
    end

    Touch --> HUD
    Scene -->|"60 Hz Loop"| Engine
    Engine --> HUD
    Engine -->|"Fixed-Function GL"| GL4ES
    HUD -->|"GL Calls"| GL4ES
    GL4ES -->|"GLES 2.0/3.0"| GPU
    Engine --> Audio
    Engine --> Storage
    Storage --> Sandbox
```

### Key Technical Components

| Layer | Technology / Implementation | Details |
| :--- | :--- | :--- |
| **Game Engine** | SDL2 C Codebase (`arm64`) | Compiled with `__IPHONEOS__=1` and driven at a locked **60 Hz** via `SDL_iPhoneSetAnimationCallback`. |
| **Graphics Pipeline** | GL4ES → OpenGL ES 2.0/3.0 | Translates fixed-function OpenGL 1.x calls into Apple `CAEAGLLayer` FBO 1 at `2360x1640` Retina resolution (`1180x820` UI space = 200% scale). |
| **Audio & Storage** | CoreAudio & APFS Bridge | SDL2 CoreAudio mixer paired with an APFS case-insensitive symlink bridge (`HW_Comp.vce` → `HW_comp.vce`) inside the app's `Documents/` sandbox. |
| **Tactical Touch HUD** | Custom OpenGL Overlay | Full touch-adapted interface (`ESC`, `MENU`, `1-10` control groups, formations, tactics, `MOVE`, `SHIFT`, `PAN`, `FOCUS`, `SENSORS`, `OVERLAY`, `BUILD`, `RESEARCH`, `LAUNCH`, `DOCK`, `GUARD`, `HARVEST`, `SPECIAL`, `HYPER`, `STOP`) mapped to multi-touch gestures. |

---

## 📚 Documentation Index

1. **[Engineering & Fixes](docs/PART1_ENGINEERING_AND_FIXES.md)** — UIKit scene lifecycle, GL4ES FBO binding, 60 Hz main loop, and APFS case-sensitivity fixes.
2. **[Build & Packaging](docs/PART2_BUILD_AND_PACKAGING.md)** — Step-by-step CMake/Xcode `arm64` build, icon generation, `Info.plist` Game Mode setup, and `.ipa` packaging.
3. **[Architecture & Controls](docs/PART3_ARCHITECTURE_AND_CONTROLS.md)** — Complete multi-touch gesture map and tactical HUD controls reference.

---

## ⚡ Quick Setup

1. **Sideload the App:** Install `Homeworld-iPadOS.ipa` (from [vrkutak.com](https://com.hom)) using **SideStore**, **AltStore**, **Sideloadly**, or **LiveContainer**.
2. **Transfer Game Data:** Open the iPadOS **Files** app, navigate to `On My iPad` → `Homeworld`, and copy the following original game files into the folder:
   * `Homeworld.big`
   * `HW_Comp.vce` *(or `HW_comp.vce`)*
   * `HW_Music.wxd`
3. **Play:** Launch **Homeworld** in **Landscape** orientation.

---

## 🏆 Credits & Acknowledgments

- **Relic Entertainment** — Creators of the original **Homeworld (1999)** engine and classic space RTS masterpiece.
- **HomeworldSDL / Gardens of Kadesh Project** — Open-source SDL2 port and decompilation effort of the Homeworld 1.05 source release that made modern cross-platform builds possible.
- **ptitSeb (GL4ES)** — OpenGL 1.x/2.1 to OpenGL ES 2.0/3.0 translation library enabling fixed-function Homeworld rendering on Apple Silicon GPUs.
- **Simple DirectMedia Layer (SDL2)** — Cross-platform windowing, CoreAudio backend, and iOS/iPadOS `CADisplayLink` integration.
- **Virtualni Kutak (Wahadinho)** — Native iPadOS/iOS `arm64` port layer, `UIWindowScene` lifecycle bridge, Apple `CAEAGLLayer` FBO synchronization, APFS case-insensitive bridge, 200% Retina render scaling, and custom multi-touch tactical HUD.
