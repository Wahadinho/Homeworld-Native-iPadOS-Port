
Port Fixes & Troubleshooting Postmortem

A complete engineering postmortem of every technical issue encountered while porting Homeworld (1999) to iPadOS (arm64) and how each issue was diagnosed and solved.

1. Black Screen on Boot (UIWindowScene & 0x0 Drawable)

• Symptom: Audio played normally after boot, but the screen remained completely black (px(590,410) = 0,0,0,255 and glViewport = (0,0,0,0)).
• Root Cause: Modern iPadOS initializes UIWindowScene (HWSceneDelegate) asynchronously after SDL_main() calls SDL_CreateWindow(). As a result, the initial CAEAGLLayer drawable had a 0x0 size and glViewport remained (0,0,0,0).
• Fix:
	• In ios-port/iOSSceneSupport.m, attach the SDL UIWindow to the active UIWindowScene, enforce landscape bounds (1180x820 points / 2360x1640 pixels), and force [rootViewController.view layoutIfNeeded].
	• In src/SDL/render.c, capture Apple's real GLES FBO 1 / RBO 1 before initialize_gl4es(), enforce glViewport(0, 0, 2360, 1640), and rebind g_iosFBO right before SDL_GL_SwapWindow().

2. Main Thread Freeze & Background GPU Crash

• Symptom: Using the desktop while (TRUE) loop in main.c blocked UIKit runloop transitions and triggered BackgroundExecutionNotPermitted Metal/GLES crashes when switching apps.
• Fix: Replaced the blocking loop on __IPHONEOS__ with SDL_iPhoneSetAnimationCallback(sdlwindow, 1, ios_main_loop, NULL) so CADisplayLink drives utyTasksDispatch() at 60 Hz and automatically pauses rendering when backgrounded.

3. APFS Case-Sensitivity & Sandbox Path Persistence

• Symptom: Game failed to locate HW_comp.vce on case-sensitive APFS volumes, and Homeworld.cfg stored obsolete sandbox container UUIDs across reinstalls.
• Fix: Created automatic lowercase symlinks (HW_Comp.vce -> HW_comp.vce) on startup in Documents/ and added a Homeworld.cfg sanitizer that strips stale /Containers/Data/Application/ path lines while preserving user video/audio settings.

4. Cursor Clamped to Top-Left Quarter of Screen

• Symptom: Touching the right or bottom half of the screen moved the cursor only within the top-left 590x410 quadrant.
• Root Cause: mousePoll() in src/SDL/mouse.c called SDL_GetMouseState() and multiplied coordinates by MAIN_WindowWidth / MAIN_WindowWidthActual (1180 / 2360 = 0.5), overwriting touch coordinates every frame.
• Fix: Short-circuited SDL_GetMouseState() in mousePoll() on __IPHONEOS__ and disabled SDL_HINT_TOUCH_MOUSE_EVENTS so our custom multi-touch handler directly sets exact UI coordinates (0..1180, 0..820).

5. 200% Retina Render Scale vs. Microscopic UI

• Symptom: Setting MAIN_WindowWidth = 2360 shrank classic 640x480-designed menus to half size on an iPad screen.
• Fix: Locked UI coordinate space to 1180x820 while keeping the hardware Retina renderbuffer and glViewport at 2360x1640 — achieving 200% Retina supersampled 3D rendering with large, touch-friendly 2D menus and HUD buttons.

6. Black Screen When Changing Resolution in Options

• Symptom: Selecting a resolution in Options -> Video destroyed and recreated the EAGLContext (opGLCStop / mainLoadGL), detaching CAEAGLLayer.
• Fix: Routed __IPHONEOS__ in src/Game/Options.c through utyChangeResolution() without destroying the OpenGL context.

7. Multi-Touch Camera Drift, Pinch Conflicts & Locked Focus Panning

• Symptom:
	1. 2-finger camera rotation drifted continuously instead of stopping when fingers stopped.
	2. Individual SDL_FINGERMOTION events caused false pinch triggers during 2-finger rotation.
	3. Camera pan failed whenever ships were selected because NewSetFocusPoint() snapped lookatpoint back onto the selected fleet.
• Fix:
	• Drove 2-finger rotation and analog pinch zoom directly via per-frame camMouseX / camMouseY deltas (Camera.c), locked to either ROTATE or ZOOM once cumulative finger displacement exceeds 14 px.
	• Added gTouchPanningNow in src/Game/CameraCommand.c (NewSetFocusPoint) so panning detaches camera focus from selected ships immediately, while tapping FOCUS (F) re-attaches it.
	• Held simulated keystrokes (Ctrl + 1..0, M, F, B, R, L, D, G, H, Z, J, I) for 3 simulation frames (iOS_TapKeyHeld) so Homeworld's frame-polled input system registers every touch button reliably.
