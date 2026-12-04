# 🔧 Part 1: Engineering Solutions & iPadOS Fixes

This document details the low-level engineering adaptations required to run the legacy 1999 **Homeworld** C/SDL2 engine cleanly under modern iPadOS (`arm64`) sandboxing, UIKit scene lifecycles, and Apple's `CAEAGLLayer` OpenGL ES pipeline.

---

## 1. UIKit Scene Lifecycle & Window Promotion

Modern iPadOS relies on `UIWindowScene` (`HWSceneDelegate`), which connects asynchronously **after** `SDL_main()` begins execution. Consequently, early `SDL_CreateWindow()` calls initialize with a `0x0` drawable surface until the scene becomes active.

### Solution (`iOSSceneSupport.m`)
* Attaches the underlying SDL `UIWindow` directly to the active `UIWindowScene`.
* Forces landscape window bounds (`1180x820` UI points / `2360x1640` Retina pixels at 200% scale).
* Explicitly invokes `layoutIfNeeded` on the root view controller to ensure the backing `CAEAGLLayer` drawable is allocated before rendering starts.

---

## 2. GL4ES & Apple `CAEAGLLayer` FBO Synchronization

Unlike desktop OpenGL—where the default screen framebuffer is `0`—iOS and iPadOS render into a custom offscreen framebuffer object bound to a `CAEAGLLayer`, typically **FBO 1** (`g_iosFBO`).

### Solution (`render.c`)
* **FBO/RBO Capture:** Captures the active Apple OpenGL ES framebuffer (`g_iosFBO`) and renderbuffer IDs *before* calling `initialize_gl4es()`.
* **GL4ES Environment Setup:** Configures `LIBGL_FB=2` and `LIBGL_NOARBPROGRAM=1` for compatibility with Apple Silicon's OpenGL ES 2.0/3.0 driver.
* **Viewport & Swap Rebinding:** Enforces `glViewport(0, 0, 2360, 1640)` and explicitly rebinds `g_iosFBO` immediately prior to `SDL_GL_SwapWindow()` so frames present cleanly to the display.

---

## 3. Non-Blocking 60 Hz Main Loop

The original desktop engine runs a blocking `while (TRUE)` game loop, which starves the iPadOS main thread and prevents UIKit touch events and scene transitions from being processed.

### Solution (`__IPHONEOS__` Main Loop)
* Replaces the blocking loop with a non-blocking callback registered via:
  ```c
  SDL_iPhoneSetAnimationCallback(sdlwindow, 1, ios_main_loop, NULL);
  ```
* `CADisplayLink` invokes `ios_main_loop` in sync with the display refresh rate, stepping `utyTasksDispatch()` at a locked **60 Hz** while returning control to UIKit between frames.

---

## 4. APFS Case-Sensitivity & Config Persistence

iOS/iPadOS devices use a **case-sensitive APFS** filesystem, whereas legacy Windows/DOS game assets often have mixed-case filenames (`HW_Comp.vce` vs. `HW_comp.vce`). Additionally, iOS rotates the app container UUID path on reinstalls or updates.

### Solution (`iOSSceneSupport.m`)
* **Working Directory:** Sets the app's `Documents/` sandbox directory as the active working directory on startup.
* **APFS Symlink Bridge:** Automatically generates lowercase symlinks (e.g., `HW_Comp.vce` → `HW_comp.vce`) so file lookups succeed regardless of filename casing.
* **Config Sanitization:** Strips stale, hardcoded sandbox UUID paths from `Homeworld.cfg` on launch while preserving all user graphics, audio, and control settings.

---

## 🔄 Frame & Lifecycle Execution Flow

```mermaid
sequenceDiagram
    participant UIKit as UIKit (HWSceneDelegate)
    participant ObjC as iOSSceneSupport.m
    participant SDL as SDL2 / CADisplayLink (60 Hz)
    participant Engine as Homeworld Engine (render.c)
    participant GL4ES as GL4ES → Apple GLES (FBO 1)

    UIKit->>ObjC: Scene Connects (UIWindowScene)
    ObjC->>ObjC: Attach SDL UIWindow & Force 1180x820 (2360x1640 px)
    ObjC->>ObjC: Set Documents/ CWD, APFS Symlinks & Clean Homeworld.cfg
    Engine->>GL4ES: Capture Apple g_iosFBO (FBO 1) & initialize_gl4es()
    SDL->>Engine: Register SDL_iPhoneSetAnimationCallback (60 Hz)

    loop Every 16.67 ms (CADisplayLink)
        SDL->>Engine: ios_main_loop() → utyTasksDispatch()
        Engine->>GL4ES: Fixed-Function OpenGL 1.x Draw Calls
        Engine->>GL4ES: glViewport(0, 0, 2360, 1640) & Rebind g_iosFBO
        Engine->>SDL: SDL_GL_SwapWindow() → Present to CAEAGLLayer
    end
```
