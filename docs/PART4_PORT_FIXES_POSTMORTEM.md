# 🛠️ Port Fixes & Troubleshooting Postmortem

A complete engineering postmortem of every technical issue encountered while porting **Homeworld (1999)** to **iPadOS (`arm64`)**, detailing how each issue was diagnosed and resolved.

---

## 📊 Quick Issue Index

| # | Issue | Affected Subsystem | Primary Fix Location |
| :- | :--- | :--- | :--- |
| **1** | Black Screen on Boot (`0x0` Drawable) | UIKit `UIWindowScene` & GLES FBO | `iOSSceneSupport.m`, `src/SDL/render.c` |
| **2** | Main Thread Freeze & Background Crash | Runloop & Metal/GLES Lifecycle | `src/SDL/main.c` (`CADisplayLink`) |
| **3** | APFS Case-Sensitivity & Stale Paths | Filesystem & Config Persistence | `iOSSceneSupport.m` (`Documents/`) |
| **4** | Cursor Clamped to Top-Left Quadrant | SDL Mouse Polling vs. Touch Events | `src/SDL/mouse.c` |
| **5** | 200% Retina Scale vs. Microscopic UI | Coordinate Space & Renderbuffer | `iOSSceneSupport.m`, `src/SDL/render.c` |
| **6** | Black Screen on Resolution Change | `EAGLContext` Teardown | `src/Game/Options.c` |
| **7** | Multi-Touch Drift, Pinch & Focus Lock | Gesture State Machine & Camera | `Camera.c`, `CameraCommand.c` |

---

## 1. Black Screen on Boot (`UIWindowScene` & `0x0` Drawable)

* **Symptom:** Audio played normally after boot, but the screen remained completely black (`px(590,410) = 0,0,0,255` and `glViewport = (0,0,0,0)`).
* **Root Cause:** Modern iPadOS initializes `UIWindowScene` (`HWSceneDelegate`) asynchronously *after* `SDL_main()` calls `SDL_CreateWindow()`. Consequently, the initial `CAEAGLLayer` drawable had a `0x0` size and `glViewport` remained `(0,0,0,0)`.
* **Fix:**
  * In `ios-port/iOSSceneSupport.m`, attach the SDL `UIWindow` to the active `UIWindowScene`, enforce landscape bounds (`1180x820` points / `2360x1640` pixels), and force `[rootViewController.view layoutIfNeeded]`.
  * In `src/SDL/render.c`, capture Apple's real GLES **FBO 1 / RBO 1** before `initialize_gl4es()`, enforce `glViewport(0, 0, 2360, 1640)`, and rebind `g_iosFBO` right before `SDL_GL_SwapWindow()`.

---

## 2. Main Thread Freeze & Background GPU Crash

* **Symptom:** Using the desktop `while (TRUE)` loop in `main.c` blocked UIKit runloop transitions and triggered `BackgroundExecutionNotPermitted` Metal/GLES crashes when switching apps.
* **Fix:** Replaced the blocking loop on `__IPHONEOS__` with:
  ```c
  SDL_iPhoneSetAnimationCallback(sdlwindow, 1, ios_main_loop, NULL);
  ```
  This allows `CADisplayLink` to drive `utyTasksDispatch()` at **60 Hz** and automatically pause GPU rendering when the app moves to the background.

---

## 3. APFS Case-Sensitivity & Sandbox Path Persistence

* **Symptom:** The game failed to locate `HW_comp.vce` on case-sensitive APFS volumes, and `Homeworld.cfg` stored obsolete sandbox container UUIDs across app reinstalls.
* **Fix:**
  * Created automatic lowercase symlinks (`HW_Comp.vce` → `HW_comp.vce`) on startup inside `Documents/`.
  * Added a `Homeworld.cfg` sanitizer that strips stale `/Containers/Data/Application/` path lines while preserving user video and audio settings.

---

## 4. Cursor Clamped to Top-Left Quarter of Screen

* **Symptom:** Touching the right or bottom half of the screen moved the cursor only within the top-left `590x410` quadrant.
* **Root Cause:** `mousePoll()` in `src/SDL/mouse.c` called `SDL_GetMouseState()` and multiplied coordinates by `MAIN_WindowWidth / MAIN_WindowWidthActual` (`1180 / 2360 = 0.5`), overwriting touch coordinates every frame.
* **Fix:** Short-circuited `SDL_GetMouseState()` in `mousePoll()` on `__IPHONEOS__` and disabled `SDL_HINT_TOUCH_MOUSE_EVENTS` so the custom multi-touch handler directly sets exact UI coordinates (`0..1180`, `0..820`).

---

## 5. 200% Retina Render Scale vs. Microscopic UI

* **Symptom:** Setting `MAIN_WindowWidth = 2360` shrank classic `640x480`-designed menus to half size on an iPad screen.
* **Fix:** Locked the UI coordinate space to **`1180x820`** while keeping the hardware Retina renderbuffer and `glViewport` at **`2360x1640`** — achieving **200% Retina supersampled 3D rendering** alongside large, touch-friendly 2D menus and HUD buttons.

---

## 6. Black Screen When Changing Resolution in Options

* **Symptom:** Selecting a resolution under **Options → Video** destroyed and recreated the `EAGLContext` (`opGLCStop` / `mainLoadGL`), detaching `CAEAGLLayer`.
* **Fix:** Routed `__IPHONEOS__` in `src/Game/Options.c` through `utyChangeResolution()` without destroying the active OpenGL context.

---

## 7. Multi-Touch Camera Drift, Pinch Conflicts & Locked Focus Panning

* **Symptoms:**
  1. 2-finger camera rotation drifted continuously instead of stopping when fingers stopped moving.
  2. Individual `SDL_FINGERMOTION` events caused false pinch triggers during 2-finger rotation.
  3. Camera panning failed whenever ships were selected because `NewSetFocusPoint()` snapped `lookatpoint` back onto the selected fleet.

### Gesture & Camera State Resolution

```mermaid
flowchart TD
    Input["2-Finger SDL_FINGERMOTION"] --> Threshold{"Cumulative Displacement\n> 14 px?"}
    Threshold -- "No" --> Wait["Ignore Micro-Jitter"]
    Threshold -- "Yes (Parallel Delta)" --> Rotate["Lock Mode: ROTATE\n(Per-Frame camMouseX / camMouseY)"]
    Threshold -- "Yes (Spread / Pinch)" --> Zoom["Lock Mode: ZOOM\n(Analog Zoom Delta)"]

    PanToggle["PAN Mode / 3-Finger Drag"] --> PanFlag["Set gTouchPanningNow = TRUE"]
    PanFlag --> FocusCheck["CameraCommand.c: NewSetFocusPoint()"]
    FocusCheck --> Detach["Detach lookatpoint from Selected Fleet"]
    FocusBtn["Tap FOCUS (F)"] --> Reattach["Reset gTouchPanningNow = FALSE\n(Re-lock Camera to Fleet)"]
```

* **Fixes:**
  * **Gesture Locking & Zero-Drift Deltas:** Drove 2-finger rotation and analog pinch zoom directly via per-frame `camMouseX` / `camMouseY` deltas (`Camera.c`), locked to either `ROTATE` or `ZOOM` once cumulative finger displacement exceeds **`14 px`**.
  * **Focus Detachment (`gTouchPanningNow`):** Added `gTouchPanningNow` in `src/Game/CameraCommand.c` (`NewSetFocusPoint`) so panning detaches camera focus from selected ships immediately, while tapping **`FOCUS` (`F`)** re-attaches it.
  * **Frame-Polled Input Holding (`iOS_TapKeyHeld`):** Held simulated keystrokes (`Ctrl + 1..0`, `M`, `F`, `B`, `R`, `L`, `D`, `G`, `H`, `Z`, `J`, `I`) for **3 simulation frames** so Homeworld's frame-polled input system registers every HUD button press reliably.
