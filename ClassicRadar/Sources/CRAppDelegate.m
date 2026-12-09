#import "CRAppDelegate.h"
#import "CRMapViewController.h"
#import "CRListViewController.h"
#import "CRSettingsViewController.h"
#import "CRAboutViewController.h"
#import "CRAircraftStore.h"
#import "CRSettings.h"
#import "CRTheme.h"
#import "CRCrashLog.h"

@interface CRAppDelegate () <UIAlertViewDelegate>
@end

@implementation CRAppDelegate

- (BOOL)application:(UIApplication *)app didFinishLaunchingWithOptions:(NSDictionary *)opts {
    [CRCrashLog install];   // записывает причину падения и шаги запуска
    CRCrumb(@"1 didFinishLaunching: start");
    self.window = [[UIWindow alloc] initWithFrame:[[UIScreen mainScreen] bounds]];
    CRCrumb(@"2 window created");
    NSArray *roots = @[[[CRMapViewController alloc] init], [[CRListViewController alloc] init],
                       [[CRSettingsViewController alloc] init], [[CRAboutViewController alloc] init]];
    NSArray *titles = @[CRL(@"Radar"), CRL(@"Aircraft"), CRL(@"Settings"), CRL(@"About")];
    NSMutableArray *navs = [NSMutableArray array];
    for (NSUInteger i = 0; i < roots.count; i++) {
        UINavigationController *n = [[UINavigationController alloc] initWithRootViewController:roots[i]];
        n.tabBarItem = [[UITabBarItem alloc] initWithTitle:titles[i] image:nil tag:i];
        [navs addObject:n];
    }
    CRCrumb(@"3 controllers created");
    self.tabs = [[UITabBarController alloc] init];
    self.tabs.viewControllers = navs;
    self.window.rootViewController = self.tabs;
    CRCrumb(@"4 tabs set, makeKeyAndVisible…");
    [self.window makeKeyAndVisible];
    CRCrumb(@"5 window visible");
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(applyTheme) name:CRSettingsDidChangeNotification object:nil];
    [self applyTheme];
    CRCrumb(@"6 theme applied");
    [app setStatusBarStyle:UIStatusBarStyleLightContent];
    if ([CRCrashLog pendingReport]) [self performSelector:@selector(showCrashReport) withObject:nil afterDelay:1.0];
    CRCrumb(@"7 didFinishLaunching: done");
    return YES;
}

// Применяем тему к уже существующим барам — без перезапуска
- (void)applyTheme {
    @try {
        for (UINavigationController *n in self.tabs.viewControllers) {
            [CRTheme styleNavigationBar:n.navigationBar];
            n.tabBarItem.image = [CRTheme tabIconKind:n.tabBarItem.tag];
            [n.tabBarItem setTitleTextAttributes:[CRTheme tabTitleAttributesWithFont:[CRTheme font:10]] forState:UIControlStateNormal];
        }
        [CRTheme styleTabBar:self.tabs.tabBar];
        self.window.backgroundColor = [CRTheme background];
    } @catch (NSException *e) {
        CRCrumb([NSString stringWithFormat:@"ERROR applyTheme: %@ — %@", e.name, e.reason]);
    }
}

// Показываем отчёт о прошлом падении: можно скопировать и прислать разработчику
- (void)showCrashReport {
    NSString *r = [CRCrashLog pendingReport];
    if (!r) return;
    NSString *shown = r.length > 900 ? [[r substringToIndex:900] stringByAppendingString:@"…"] : r;
    UIAlertView *a = [[UIAlertView alloc] initWithTitle:@"Crash report" message:shown delegate:self cancelButtonTitle:@"Close" otherButtonTitles:@"Copy", nil];
    [a show];
}

- (void)alertView:(UIAlertView *)a clickedButtonAtIndex:(NSInteger)i {
    if (i != a.cancelButtonIndex) [UIPasteboard generalPasteboard].string = [CRCrashLog pendingReport];
}

- (void)applicationDidBecomeActive:(UIApplication *)a {
    [CRCrashLog launchCompleted];
    [[CRAircraftStore shared] startUpdating];
}
- (void)applicationWillResignActive:(UIApplication *)a { [[CRAircraftStore shared] stopUpdating]; }

// Только портрет
- (UIInterfaceOrientationMask)application:(UIApplication *)a supportedInterfaceOrientationsForWindow:(UIWindow *)w { return UIInterfaceOrientationMaskPortrait; }
@end
