# 📦 Part 2: Step-by-Step Build & Packaging Guide

This guide covers the automated build pipeline used to compile the `arm64` iPadOS binary, generate app assets, configure `Info.plist`, and package the final distributable `.ipa`.

---

## 📋 Prerequisites

* **Operating System & SDK:** macOS with **Xcode** and **Xcode Command Line Tools** (`iphoneos` SDK)
* **Build System:** **CMake 3.20+**
* **Prebuilt Dependencies:** Static `arm64` libraries for **SDL2** (`libSDL2.a`) and **GL4ES** (`libGL.a`) located under `ios-deps/`

---

## 🚀 Automated Build & Package Script

Run the build script from the repository root:

```bash
./ios-port/build_ipa.sh
```

### Pipeline Execution Stages

```mermaid
flowchart LR
    A["1. CMake Configure\n(Xcode iOS arm64)"] --> B["2. Xcode Build\n(Release Homeworld.app)"]
    B --> C["3. Asset Generation\n(sips App Icons)"]
    C --> D["4. Manifest Injection\n(Info.plist & Game Mode)"]
    D --> E["5. IPA Packaging\n(Payload/ → Homeworld-iPadOS.ipa)"]
```

### Detailed Step Breakdown

1. **CMake Project Configuration**
   Generates the native Xcode iOS project targeting Apple Silicon (`arm64`) with a minimum deployment target of iPadOS/iOS 15.0:
   ```bash
   -DCMAKE_SYSTEM_NAME=iOS \
   -DCMAKE_OSX_ARCHITECTURES=arm64 \
   -DCMAKE_OSX_DEPLOYMENT_TARGET=15.0
   ```
2. **Release Binary Compilation**
   Compiles the optimized Release target to produce the `Homeworld.app` bundle.
3. **App Icon Generation**
   Automatically scales the source `icon.png` into all required iPad and iOS icon resolutions using macOS's built-in `sips` utility.
4. **`Info.plist` Configuration**
   Injects required bundle metadata and iPadOS gaming capabilities into the app manifest:

   | Key | Value | Purpose |
   | :--- | :--- | :--- |
   | `CFBundleIdentifier` | `vrkutak.com.hom` | Unique application bundle identifier |
   | `LSApplicationCategoryType` | `public.app-category.games` | Registers the app under the system Games category |
   | `GCSupportsGameMode` | `true` | Enables iPadOS/iOS **Game Mode** for prioritized CPU/GPU performance |

5. **`.ipa` Archive Packaging**
   Places `Homeworld.app` inside a `Payload/` directory and compresses it into the ready-to-sideload **`Homeworld-iPadOS.ipa`** archive.
