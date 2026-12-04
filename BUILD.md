# 🛠️ Build & Reproduction Guide From Scratch (`BUILD.md`)

Complete step-by-step instructions to reproduce the **Homeworld (1999) Native iPadOS Port** from upstream open-source code using `gh` and the scripts/patches in this repository.

---

## 📋 Prerequisites

* **OS & SDK:** macOS (Apple Silicon or Intel) with **Xcode** (iOS/iPadOS SDK 15.0+) and **Xcode Command Line Tools**
* **Homebrew Packages:** `cmake`, `ninja`, `git`, `gh` (GitHub CLI)
  ```bash
  brew install cmake ninja git gh
  ```
* **Game Assets:** Your own legally obtained **Homeworld (1999)** data files:
  * `Homeworld.big`
  * `HW_Comp.vce` *(or `HW_comp.vce`)*
  * `HW_Music.wxd`

---

## 1️⃣ Clone Upstream Engine & Apply iPadOS Port Layer

Clone this port repository along with the open-source Homeworld SDL2 engine, then apply the iPadOS port patch and platform files:

```bash
gh repo clone Wahadinho/Homeworld-Native-iPadOS-Port
cd Homeworld-Native-iPadOS-Port
PORT_ROOT="$(pwd)"

cd "$HOME"
git clone https://github.com Homeworld
cd "$HOME/Homeworld"

mkdir -p ios-port
cp -R "$PORT_ROOT/ios-port/"* ios-port/
cp "$PORT_ROOT/assets/icon.png" ./icon.png
chmod +x ios-port/build_ipa.sh

git apply "$PORT_ROOT/patches/homeworld-ipados-port.patch"
```

---

## 2️⃣ Build `arm64` iOS Dependencies (SDL2 & GL4ES)

Compile static `libSDL2.a` and `libGL.a` (GL4ES) targeting `arm64-apple-ios15.0`:

```bash
mkdir -p "$HOME/Homeworld/ios-deps"
cd "$HOME/Homeworld/ios-deps"

# --- Build SDL2 2.30.11 (Static arm64) ---
curl -L https://github.com -o SDL2.tar.gz
tar -xzf SDL2.tar.gz

cmake -S SDL2-2.30.11 -B sdl2-ios -G Xcode \
  -DCMAKE_SYSTEM_NAME=iOS \
  -DCMAKE_OSX_ARCHITECTURES=arm64 \
  -DCMAKE_OSX_DEPLOYMENT_TARGET=15.0 \
  -DSDL_SHARED=OFF \
  -DSDL_STATIC=ON

cmake --build sdl2-ios --config Release -- -sdk iphoneos CODE_SIGNING_ALLOWED=NO

# --- Build GL4ES (Static arm64, OpenGL ES 2.0 backend) ---
git clone https://github.com gl4es-src

cmake -S gl4es-src -B gl4es -G Xcode \
  -DCMAKE_SYSTEM_NAME=iOS \
  -DCMAKE_OSX_ARCHITECTURES=arm64 \
  -DCMAKE_OSX_DEPLOYMENT_TARGET=15.0 \
  -DSTATICLIB=ON \
  -DNOX11=ON \
  -DNOEGL=ON \
  -DDEFAULT_ES=2

cmake --build gl4es --config Release -- -sdk iphoneos CODE_SIGNING_ALLOWED=NO
```

---

## 3️⃣ Build & Package `Homeworld-iPadOS.ipa`

Run the automated build and packaging script from the engine root directory:

```bash
cd "$HOME/Homeworld"
./ios-port/build_ipa.sh
```

### What `build_ipa.sh` Automates:
1. **CMake Generation:** Generates the Xcode project via `ios-port/CMakeLists.txt` with `__IPHONEOS__=1` and `HOMEWORLD_BUILD_VERSION=""`.
2. **Binary Compilation:** Compiles the Release `arm64` app bundle (`Homeworld.app`).
3. **App Icons:** Resizes `icon.png` into all required iPad/iOS icon resolutions using `sips`.
4. **Manifest Setup:** Configures `Info.plist`:
   * `CFBundleIdentifier` = `vrkutak.com.hom`
   * `LSApplicationCategoryType` = `public.app-category.games`
   * `GCSupportsGameMode` = `true`
5. **IPA Packaging:** Zips `Payload/Homeworld.app` into `Homeworld-iPadOS.ipa`.

---

## 4️⃣ Sideload & Install Game Assets

1. **Install IPA:** Sideload `Homeworld-iPadOS.ipa` onto your iPad using **SideStore**, **AltStore**, **Sideloadly**, or **LiveContainer**.
2. **Locate App Folder:** Open the iPadOS **Files** app and navigate to:
   ```text
   On My iPad → Homeworld
   ```
3. **Copy Data Files:** Transfer `Homeworld.big`, `HW_Comp.vce` *(or `HW_comp.vce`)*, and `HW_Music.wxd` into that directory.
4. **Launch:** Open **Homeworld** in **Landscape** orientation.
