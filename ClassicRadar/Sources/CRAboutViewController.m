#import "CRAboutViewController.h"
#import "CRButton.h"
#import "CRTheme.h"
#import "CRSettings.h"

@implementation CRAboutViewController {
    UIImageView *_icon; UILabel *_name, *_ver, *_dev, *_credits; CRButton *_tg;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = CRL(@"About");
    [CRTheme prepareController:self extendUnderBars:NO];
    _icon = [[UIImageView alloc] init]; _icon.contentMode = UIViewContentModeCenter;
    _icon.layer.cornerRadius = 18; _icon.layer.masksToBounds = YES;
    _name = [self label]; _ver = [self label]; _dev = [self label]; _credits = [self label];
    _credits.numberOfLines = 0;
    _name.text = @"ClassicRadar";
    NSDictionary *info = [[NSBundle mainBundle] infoDictionary];
    _ver.text = [NSString stringWithFormat:CRL(@"Version %@ (%@)"), info[@"CFBundleShortVersionString"], info[@"CFBundleVersion"]];
    _dev.text = CRL(@"Developer: Telegram @notch613");
    _credits.text = CRL(@"Flight data: OpenSky Network (opensky-network.org).\nMIT License © notch613");
    _tg = [CRButton buttonWithType:UIButtonTypeCustom];
    [_tg setTitle:@"t.me/notch613" forState:UIControlStateNormal];
    [_tg addTarget:self action:@selector(openTelegram) forControlEvents:UIControlEventTouchUpInside];
    for (UIView *v in @[_icon, _name, _ver, _dev, _credits, _tg]) [self.view addSubview:v];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(refreshTheme) name:CRSettingsDidChangeNotification object:nil];
    [self refreshTheme];
}
- (void)dealloc { [[NSNotificationCenter defaultCenter] removeObserver:self]; }

- (UILabel *)label {
    UILabel *l = [[UILabel alloc] init]; l.backgroundColor = [UIColor clearColor]; l.textAlignment = NSTextAlignmentCenter; return l;
}

- (void)refreshTheme {
    self.view.backgroundColor = [CRTheme background];
    _icon.backgroundColor = [CRTheme accent];
    _icon.image = [CRTheme planeImageWithColor:[UIColor whiteColor]];
    _name.font = [CRTheme boldFont:24]; _name.textColor = [CRTheme text];
    _ver.font = [CRTheme font:14]; _ver.textColor = [CRTheme subtext];
    _dev.font = [CRTheme boldFont:16]; _dev.textColor = [CRTheme text];
    _credits.font = [CRTheme font:13]; _credits.textColor = [CRTheme subtext];
    [_tg setNeedsLayout]; [self.view setNeedsLayout];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGFloat W = self.view.bounds.size.width;
    _icon.frame = CGRectMake((W - 90) / 2, 30, 90, 90);
    _name.frame = CGRectMake(10, 130, W - 20, 30);
    _ver.frame = CGRectMake(10, 162, W - 20, 20);
    _dev.frame = CGRectMake(10, 205, W - 20, 24);
    _tg.frame = CGRectMake((W - 180) / 2, 238, 180, 40);
    _credits.frame = CGRectMake(20, 295, W - 40, 60);
}

// Telegram: tg:// c fallback на https://t.me/notch613
- (void)openTelegram {
    UIApplication *app = [UIApplication sharedApplication];
    NSURL *tg = [NSURL URLWithString:@"tg://resolve?domain=notch613"];
    if ([app canOpenURL:tg]) [app openURL:tg];
    else [app openURL:[NSURL URLWithString:@"https://t.me/notch613"]];
}
@end
