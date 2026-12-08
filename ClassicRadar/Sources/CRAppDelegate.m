#import "CRAppDelegate.h"
#import "CRMapViewController.h"
#import "CRListViewController.h"
#import "CRSettingsViewController.h"
#import "CRAboutViewController.h"
#import "CRAircraftStore.h"
#import "CRSettings.h"
#import "CRTheme.h"

@implementation CRAppDelegate

- (BOOL)application:(UIApplication *)app didFinishLaunchingWithOptions:(NSDictionary *)opts {
    self.window = [[UIWindow alloc] initWithFrame:[[UIScreen mainScreen] bounds]];
    NSArray *roots = @[[[CRMapViewController alloc] init], [[CRListViewController alloc] init],
                       [[CRSettingsViewController alloc] init], [[CRAboutViewController alloc] init]];
    NSArray *titles = @[CRL(@"Radar"), CRL(@"Aircraft"), CRL(@"Settings"), CRL(@"About")];
    NSMutableArray *navs = [NSMutableArray array];
    for (NSUInteger i = 0; i < roots.count; i++) {
        UINavigationController *n = [[UINavigationController alloc] initWithRootViewController:roots[i]];
        n.tabBarItem = [[UITabBarItem alloc] initWithTitle:titles[i] image:nil tag:i];
        [navs addObject:n];
    }
    self.tabs = [[UITabBarController alloc] init];
    self.tabs.viewControllers = navs;
    self.window.rootViewController = self.tabs;
    [self.window makeKeyAndVisible];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(applyTheme) name:CRSettingsDidChangeNotification object:nil];
    [self applyTheme];
    [app setStatusBarStyle:UIStatusBarStyleLightContent];
    return YES;
}

// Применяем тему к уже существующим барам — без перезапуска
- (void)applyTheme {
    for (UINavigationController *n in self.tabs.viewControllers) {
        [CRTheme styleNavigationBar:n.navigationBar];
        n.tabBarItem.image = [CRTheme tabIconKind:n.tabBarItem.tag];
        [n.tabBarItem setTitleTextAttributes:@{UITextAttributeFont: [CRTheme font:10], NSFontAttributeName: [CRTheme font:10]} forState:UIControlStateNormal];
    }
    [CRTheme styleTabBar:self.tabs.tabBar];
    self.window.backgroundColor = [CRTheme background];
}

- (void)applicationDidBecomeActive:(UIApplication *)a { [[CRAircraftStore shared] startUpdating]; }
- (void)applicationWillResignActive:(UIApplication *)a { [[CRAircraftStore shared] stopUpdating]; }

// Только портрет
- (UIInterfaceOrientationMask)application:(UIApplication *)a supportedInterfaceOrientationsForWindow:(UIWindow *)w { return UIInterfaceOrientationMaskPortrait; }
@end
