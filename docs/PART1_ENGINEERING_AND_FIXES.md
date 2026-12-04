
Part 1: Engineering Solutions & iPadOS Fixes


1. UIKit Scene Lifecycle & Window Promotion

Modern iPadOS uses UIWindowScene (HWSceneDelegate), which connects after SDL_main() begins. Early SDL_CreateWindow() calls initialize with a 0x0 drawable until the scene activates. iOSSceneSupport.m attaches the SDL UIWindow to UIWindowScene, forces landscape bounds (1180x820 points / 2360x1640 pixels), and calls layoutIfNeeded on the root view controller.

2. GL4ES & Apple CAEAGLLayer FBO Synchronization

On iOS, the default OpenGL ES framebuffer is FBO 1 (g_iosFBO) rather than 0. render.c captures the active Apple GLES FBO/RBO before initialize_gl4es(), configures LIBGL_FB=2 and LIBGL_NOARBPROGRAM=1, ensures glViewport(0, 0, 2360, 1640) is active, and rebinds g_iosFBO before SDL_GL_SwapWindow().

3. Non-Blocking 60 Hz Main Loop

Instead of a blocking while (TRUE) loop that starves UIKit event delivery, __IPHONEOS__ registers ios_main_loop via SDL_iPhoneSetAnimationCallback(sdlwindow, 1, ios_main_loop, NULL) so CADisplayLink steps utyTasksDispatch() at 60 Hz.

4. APFS Case-Sensitivity & Config Persistence

On startup, iOSSceneSupport.m sets Documents/ as the working directory, creates lowercase symlinks (HW_Comp.vce -> HW_comp.vce) for APFS compatibility, and strips stale sandbox UUID paths from Homeworld.cfg while preserving user settings.
