#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <strings.h>
#include <unistd.h>
#include <dirent.h>
extern void iOS_RefreshWindowAfterSceneActive(void);

static UIWindowScene *gActiveScene = nil;
static UIWindow *gSDLWindow = nil;
static BOOL gPromoting = NO;

static void FixCaseSensitiveFilenames(void) {
    const char *expected[] = {
        "Homeworld.big",
        "Update.big",
        "Extra.big",
        "HW_comp.vce",
        "HW_Music.wxd",
        NULL
    };
    DIR *d = opendir(".");
    if (!d) return;
    struct dirent *dir;
    while ((dir = readdir(d)) != NULL) {
        for (int i = 0; expected[i] != NULL; i++) {
            if (strcmp(dir->d_name, expected[i]) != 0 && strcasecmp(dir->d_name, expected[i]) == 0) {
                printf("Case-fix: linking '%s' -> '%s'\n", dir->d_name, expected[i]);
                symlink(dir->d_name, expected[i]);
            }
        }
    }
    closedir(d);
}

static void PromoteSDLWindow(void) {
    if (!gActiveScene || gPromoting) return;
    gPromoting = YES;
    for (UIWindow *win in [UIApplication sharedApplication].windows) {
        if (!gSDLWindow && win.rootViewController &&
            [NSStringFromClass([win.rootViewController class]) containsString:@"SDL"]) {
            gSDLWindow = win;
        }
    }
    if (gSDLWindow) {
        if (gSDLWindow.windowScene != gActiveScene) {
            gSDLWindow.windowScene = gActiveScene;
        }
        CGRect bounds = gActiveScene.coordinateSpace.bounds;
        if (!CGRectEqualToRect(gSDLWindow.frame, bounds)) {
            gSDLWindow.frame = bounds;
        }
        gSDLWindow.windowLevel = UIWindowLevelNormal + 10;
        gSDLWindow.hidden = NO;
        [gSDLWindow makeKeyAndVisible];
        if (gSDLWindow.rootViewController && gSDLWindow.rootViewController.view) {
            gSDLWindow.rootViewController.view.frame = gSDLWindow.bounds;
            [gSDLWindow.rootViewController.view setNeedsLayout];
            [gSDLWindow.rootViewController.view layoutIfNeeded];
        }
    }
    gPromoting = NO;
    iOS_RefreshWindowAfterSceneActive();
}

@interface HWSceneDelegate : UIResponder <UIWindowSceneDelegate>
@property (strong, nonatomic) UIWindow *window;
@end

@implementation HWSceneDelegate

+ (void)load {
    setenv("LIBGL_ES", "2", 1);
    setenv("LIBGL_MIPMAP", "1", 1);
    setenv("LIBGL_NOARBPROGRAM", "1", 1);
    setenv("LIBGL_LOGSHADERERROR", "1", 1);
    setenv("LIBGL_FPS", "1", 1);
    const char *home = getenv("HOME");
    if (home) {
        char docsPath[1024];
        snprintf(docsPath, sizeof(docsPath), "%s/Documents", home);
        chdir(docsPath);
        setenv("HOME", docsPath, 1);
        freopen("homeworld_boot.log", "w", stdout);
        freopen("homeworld_boot.log", "a", stderr);
        setvbuf(stdout, NULL, _IONBF, 0);
        setvbuf(stderr, NULL, _IONBF, 0);
        printf("=== Homeworld iPadOS Early Boot Log (+load) ===\n");
        printf("Working directory: %s\n", docsPath);
        FixCaseSensitiveFilenames();
        {
            FILE *cf = fopen("Homeworld.cfg", "r");
            if (cf) {
                char buf[16384] = {0};
                size_t n = fread(buf, 1, sizeof(buf) - 1, cf);
                fclose(cf);
                if (n > 0 && strstr(buf, "/Containers/Data/Application/")) {
                    unlink("Homeworld.cfg");
                }
            }
        }
    }
    [[NSNotificationCenter defaultCenter] addObserverForName:UIWindowDidBecomeVisibleNotification
                                                      object:nil
                                                       queue:[NSOperationQueue mainQueue]
                                                  usingBlock:^(NSNotification *note) {
        UIWindow *win = (UIWindow *)note.object;
        if (win.rootViewController && [NSStringFromClass([win.rootViewController class]) containsString:@"SDL"]) {
            printf("Found SDL UIWindow: %p frame=%.0fx%.0f\n", win, win.frame.size.width, win.frame.size.height);
            gSDLWindow = win;
            PromoteSDLWindow();
        }
    }];
}

- (void)scene:(UIScene *)scene willConnectToSession:(UISceneSession *)session options:(UISceneConnectionOptions *)connectionOptions {
    printf("HWSceneDelegate: willConnectToSession\n");
    if ([scene isKindOfClass:[UIWindowScene class]]) {
        gActiveScene = (UIWindowScene *)scene;
        PromoteSDLWindow();
    }
}

- (void)sceneDidBecomeActive:(UIScene *)scene {
    printf("HWSceneDelegate: sceneDidBecomeActive\n");
    if ([scene isKindOfClass:[UIWindowScene class]]) {
        gActiveScene = (UIWindowScene *)scene;
        PromoteSDLWindow();
    }
}

@end
