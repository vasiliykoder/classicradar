#import "CRPreviewView.h"
#import "CRButton.h"
#import "CRTheme.h"
#import "CRSettings.h"

@implementation CRPreviewView {
    UIView *_nav; CAGradientLayer *_navGrad; UILabel *_navTitle;
    CRButton *_btn, *_fab; UIView *_cell; UILabel *_cellTitle, *_cellSub;
}

- (id)initWithFrame:(CGRect)f {
    if ((self = [super initWithFrame:f])) {
        self.clipsToBounds = YES;
        _nav = [[UIView alloc] init];
        _navGrad = [CAGradientLayer layer]; [_nav.layer addSublayer:_navGrad];
        _navTitle = [[UILabel alloc] init]; _navTitle.backgroundColor = [UIColor clearColor]; _navTitle.textColor = [UIColor whiteColor];
        _navTitle.textAlignment = NSTextAlignmentCenter; _navTitle.text = @"ClassicRadar";
        [_nav addSubview:_navTitle]; [self addSubview:_nav];
        _btn = [CRButton buttonWithType:UIButtonTypeCustom]; [_btn setTitle:CRL(@"Button") forState:UIControlStateNormal];
        [self addSubview:_btn];
        _cell = [[UIView alloc] init];
        _cellTitle = [[UILabel alloc] init]; _cellSub = [[UILabel alloc] init];
        _cellTitle.backgroundColor = _cellSub.backgroundColor = [UIColor clearColor];
        _cellTitle.text = @"BAW123"; _cellSub.text = @"10668 m  850 km/h";
        [_cell addSubview:_cellTitle]; [_cell addSubview:_cellSub]; [self addSubview:_cell];
        _fab = [CRButton buttonWithType:UIButtonTypeCustom]; _fab.isFAB = YES;
        [_fab setImage:[CRTheme locateIcon] forState:UIControlStateNormal];
        [self addSubview:_fab];
        _btn.userInteractionEnabled = _fab.userInteractionEnabled = YES;
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(refresh) name:CRSettingsDidChangeNotification object:nil];
        [self refresh];
    }
    return self;
}
- (void)dealloc { [[NSNotificationCenter defaultCenter] removeObserver:self]; }

- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat W = self.bounds.size.width;
    _nav.frame = CGRectMake(0, 0, W, 44); _navGrad.frame = _nav.bounds; _navTitle.frame = _nav.bounds;
    _btn.frame = CGRectMake(15, 56, 120, 36);
    CGFloat rh = MIN([[CRSettings shared] floatForParam:@"row_height"], 60);
    _cell.frame = CGRectMake(15, 108, W - 100, rh);
    _cellTitle.frame = CGRectMake(10, 0, W - 120, rh * 0.55);
    _cellSub.frame = CGRectMake(10, rh * 0.5, W - 120, rh * 0.45);
    _fab.frame = CGRectMake(W - 71, 100, 56, 56);
}

- (void)refresh {
    UIColor *acc = [CRTheme accent];
    self.backgroundColor = [CRTheme background];
    // Nav bar: градиент в Classic, плоский цвет иначе
    if ([CRTheme isClassic]) { _navGrad.colors = @[(id)[CRTheme color:acc scaledBy:1.45].CGColor, (id)[CRTheme color:acc scaledBy:0.8].CGColor]; }
    else { _navGrad.colors = @[(id)acc.CGColor, (id)acc.CGColor]; }
    _navTitle.font = [CRTheme boldFont:[CRTheme baseFontSize] + 2];
    _nav.layer.masksToBounds = NO;
    [CRTheme applyShadowToLayer:_nav.layer force:NO];
    _cell.backgroundColor = [CRTheme surface];
    _cell.layer.cornerRadius = [CRTheme isMaterial] ? 2 : 0;
    [CRTheme applyShadowToLayer:_cell.layer force:NO];
    _cellTitle.font = [CRTheme boldFont:[CRTheme baseFontSize]]; _cellTitle.textColor = [CRTheme text];
    _cellSub.font = [CRTheme font:MAX(9, [CRTheme baseFontSize] - 3)]; _cellSub.textColor = acc;
    [_btn setNeedsLayout]; [_fab setNeedsLayout]; [self setNeedsLayout];
}
@end
