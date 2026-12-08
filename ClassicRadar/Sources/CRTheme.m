#import "CRTheme.h"
#import "CRSettings.h"

@implementation CRTheme

+ (CRSettings *)S { return [CRSettings shared]; }

#pragma mark - Цвета

+ (UIColor *)accent {
    CRSettings *s = [self S];
    return [UIColor colorWithRed:[s floatForParam:@"accent_r"] green:[s floatForParam:@"accent_g"] blue:[s floatForParam:@"accent_b"] alpha:1];
}

+ (UIColor *)background {
    CRSettings *s = [self S];
    switch ([s intForParam:@"bg_mode"]) {
        case 0: return [UIColor colorWithWhite:0.95 alpha:1];
        case 1: return [UIColor colorWithWhite:0.10 alpha:1];
        default: return [UIColor colorWithRed:[s floatForParam:@"bg_r"] green:[s floatForParam:@"bg_g"] blue:[s floatForParam:@"bg_b"] alpha:1];
    }
}

+ (CGFloat)luminanceOf:(UIColor *)c {
    CGFloat r, g, b, a, w;
    if ([c getRed:&r green:&g blue:&b alpha:&a]) return 0.299 * r + 0.587 * g + 0.114 * b;
    if ([c getWhite:&w alpha:&a]) return w;
    return 1;
}

+ (UIColor *)surface {
    UIColor *bg = [self background];
    // Светлая тема — белые ячейки, тёмная — чуть светлее фона
    return [self luminanceOf:bg] > 0.5 ? [UIColor whiteColor] : [self color:bg scaledBy:1.6];
}
+ (UIColor *)text { return [self luminanceOf:[self background]] > 0.5 ? [UIColor colorWithWhite:0.1 alpha:1] : [UIColor whiteColor]; }
+ (UIColor *)subtext { return [self luminanceOf:[self background]] > 0.5 ? [UIColor colorWithWhite:0.4 alpha:1] : [UIColor colorWithWhite:0.7 alpha:1]; }

+ (UIColor *)color:(UIColor *)c scaledBy:(CGFloat)f {
    CGFloat r, g, b, a, w;
    if ([c getRed:&r green:&g blue:&b alpha:&a]) return [UIColor colorWithRed:MIN(r*f,1) green:MIN(g*f,1) blue:MIN(b*f,1) alpha:a];
    if ([c getWhite:&w alpha:&a]) return [UIColor colorWithWhite:MIN(MAX(w*f, 0.05), 1) alpha:a];
    return c;
}

#pragma mark - Шрифты, анимации, пресет

+ (UIFont *)font:(CGFloat)sz bold:(BOOL)b {
    UIFont *f = nil;
    switch ([[self S] intForParam:@"font"]) {
        case 0: f = [UIFont fontWithName:b ? @"HelveticaNeue-Bold" : @"HelveticaNeue" size:sz]; break;
        case 1: f = [UIFont fontWithName:b ? @"Helvetica-Bold" : @"Helvetica" size:sz]; break;
        case 2: f = [UIFont fontWithName:b ? @"Avenir-Heavy" : @"Avenir-Book" size:sz]; break; // Avenir есть с iOS 7
        default: break;
    }
    if (!f) f = b ? [UIFont boldSystemFontOfSize:sz] : [UIFont systemFontOfSize:sz];
    return f;
}
+ (UIFont *)font:(CGFloat)size { return [self font:size bold:NO]; }
+ (UIFont *)boldFont:(CGFloat)size { return [self font:size bold:YES]; }
+ (CGFloat)baseFontSize { return [[self S] floatForParam:@"font_size"]; }
+ (NSTimeInterval)duration { return [[self S] boolForParam:@"anim"] ? [[self S] floatForParam:@"anim_speed"] : 0; }
+ (BOOL)isClassic { return [[[self S] presetName] isEqualToString:@"classic"]; }
+ (BOOL)isMaterial { return [[[self S] presetName] isEqualToString:@"material"]; }
+ (BOOL)isIOS7 { return [UINavigationBar instancesRespondToSelector:@selector(setBarTintColor:)]; }

// iOS 6 понимает только UITextAttribute*, iOS 7+ — ключи NSAttributedString.
+ (NSDictionary *)barTitleAttributesWithFont:(UIFont *)font {
    if ([self isIOS7]) return @{NSForegroundColorAttributeName: [UIColor whiteColor], NSFontAttributeName: font};
    return @{UITextAttributeTextColor: [UIColor whiteColor], UITextAttributeFont: font};
}
+ (NSDictionary *)tabTitleAttributesWithFont:(UIFont *)font {
    if ([self isIOS7]) return @{NSFontAttributeName: font};
    return @{UITextAttributeFont: font};
}

#pragma mark - Градиент и тени

+ (UIImage *)gradientImageFrom:(UIColor *)top to:(UIColor *)bottom height:(CGFloat)h {
    UIGraphicsBeginImageContextWithOptions(CGSizeMake(4, h), YES, 0);
    CGContextRef ctx = UIGraphicsGetCurrentContext();
    CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
    NSArray *cols = @[(id)top.CGColor, (id)bottom.CGColor];
    CGGradientRef g = CGGradientCreateWithColors(cs, (__bridge CFArrayRef)cols, NULL);
    CGContextDrawLinearGradient(ctx, g, CGPointMake(0, 0), CGPointMake(0, h), 0);
    CGGradientRelease(g); CGColorSpaceRelease(cs);
    UIImage *img = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return [img resizableImageWithCapInsets:UIEdgeInsetsZero];
}

+ (void)applyShadowToLayer:(CALayer *)l force:(BOOL)force {
    CRSettings *s = [self S];
    BOOL on = force || [s boolForParam:@"shadow"];
    if (!on) { l.shadowOpacity = 0; return; }
    CGFloat a = [s boolForParam:@"shadow"] ? [s floatForParam:@"shadow_amt"] : 0.5;
    l.shadowColor = [UIColor blackColor].CGColor;
    l.shadowOpacity = 0.15 + 0.45 * a;
    l.shadowRadius = 2 + 6 * a;
    l.shadowOffset = CGSizeMake(0, 1 + 3 * a);
}

#pragma mark - Бары

+ (void)styleNavigationBar:(UINavigationBar *)bar {
    UIColor *acc = [self accent];
    BOOL ios7 = [self isIOS7];
    bar.titleTextAttributes = [self barTitleAttributesWithFont:[self boldFont:[self baseFontSize] + 2]];
    if ([self isClassic]) {
        // Глянцевый градиент как в iOS 6
        [bar setBackgroundImage:[self gradientImageFrom:[self color:acc scaledBy:1.45] to:[self color:acc scaledBy:0.8] height:44] forBarMetrics:UIBarMetricsDefault];
        bar.tintColor = [self color:acc scaledBy:0.9];
        if (ios7) bar.tintColor = [UIColor whiteColor];
    } else {
        [bar setBackgroundImage:nil forBarMetrics:UIBarMetricsDefault];
        if (ios7) {
            bar.barTintColor = acc;
            bar.tintColor = [UIColor whiteColor];
            bar.translucent = [[self S] boolForParam:@"blur"];   // blur только iOS 7+
        } else {
            bar.tintColor = acc;                                  // iOS 6: сплошной цвет
        }
    }
    bar.layer.masksToBounds = NO;
    [self applyShadowToLayer:bar.layer force:NO];
    if (bar.layer.shadowOpacity > 0) bar.layer.shadowPath = [UIBezierPath bezierPathWithRect:bar.bounds].CGPath;
}

+ (void)styleTabBar:(UITabBar *)bar {
    UIColor *acc = [self accent];
    if ([bar respondsToSelector:@selector(setBarTintColor:)]) {
        bar.barTintColor = [self isClassic] ? [UIColor colorWithWhite:0.12 alpha:1] : [self surface];
        bar.tintColor = acc;
        bar.translucent = [[self S] boolForParam:@"blur"];
    } else {
        bar.selectedImageTintColor = acc;
    }
    if ([self isClassic]) {
        [bar setBackgroundImage:[self gradientImageFrom:[UIColor colorWithWhite:0.38 alpha:1] to:[UIColor colorWithWhite:0.08 alpha:1] height:49]];
    } else {
        [bar setBackgroundImage:nil];
    }
}

+ (void)prepareController:(UIViewController *)vc extendUnderBars:(BOOL)extend {
    if ([vc respondsToSelector:@selector(setEdgesForExtendedLayout:)]) {
        vc.edgesForExtendedLayout = extend ? UIRectEdgeAll : UIRectEdgeNone;
    }
}

#pragma mark - Иконки (UIBezierPath)

+ (UIImage *)planeImageWithColor:(UIColor *)c {
    CGFloat S = 40;
    UIGraphicsBeginImageContextWithOptions(CGSizeMake(S, S), NO, 0);
    // Мягкая тень под силуэтом
    CGContextSetShadowWithColor(UIGraphicsGetCurrentContext(), CGSizeMake(0, 1), 2, [UIColor colorWithWhite:0 alpha:0.45].CGColor);
    UIBezierPath *p = [UIBezierPath bezierPath];
    p.lineJoinStyle = kCGLineJoinRound;
    CGPoint pts[] = {{20,2},{23,10},{23,16},{38,24},{38,28},{23,24},{23,32},{28,36},{28,38},{20,36},{12,38},{12,36},{17,32},{17,24},{2,28},{2,24},{17,16},{17,10}};
    [p moveToPoint:pts[0]];
    for (int i = 1; i < 18; i++) [p addLineToPoint:pts[i]];
    [p closePath];
    [c setFill]; [p fill];
    [[UIColor whiteColor] setStroke]; p.lineWidth = 1.4; [p stroke];
    UIImage *img = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return img;
}

+ (UIImage *)locateIcon {
    UIGraphicsBeginImageContextWithOptions(CGSizeMake(28, 28), NO, 0);
    [[UIColor whiteColor] setStroke]; [[UIColor whiteColor] setFill];
    UIBezierPath *ring = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(6, 6, 16, 16)]; ring.lineWidth = 2; [ring stroke];
    [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(11, 11, 6, 6)] fill];
    UIBezierPath *cross = [UIBezierPath bezierPath]; cross.lineWidth = 2;
    [cross moveToPoint:CGPointMake(14, 0)]; [cross addLineToPoint:CGPointMake(14, 6)];
    [cross moveToPoint:CGPointMake(14, 22)]; [cross addLineToPoint:CGPointMake(14, 28)];
    [cross moveToPoint:CGPointMake(0, 14)]; [cross addLineToPoint:CGPointMake(6, 14)];
    [cross moveToPoint:CGPointMake(22, 14)]; [cross addLineToPoint:CGPointMake(28, 14)];
    [cross stroke];
    UIImage *img = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return img;
}

// Иконки таб-бара: стиль 0 = «SF-like» (тонкий контур), 1 = залитые глифы, 2 = буквы
+ (UIImage *)tabIconKind:(NSInteger)kind {
    NSInteger style = [[self S] intForParam:@"tab_icons"];
    UIGraphicsBeginImageContextWithOptions(CGSizeMake(30, 30), NO, 0);
    CGContextRef ctx = UIGraphicsGetCurrentContext();
    [[UIColor blackColor] setStroke]; [[UIColor blackColor] setFill];
    if (style == 2) {
        NSString *letters[] = {@"M", @"L", @"S", @"i"};
        [letters[kind] drawInRect:CGRectMake(0, 3, 30, 26) withFont:[UIFont boldSystemFontOfSize:22] lineBreakMode:NSLineBreakByClipping alignment:NSTextAlignmentCenter];
    } else {
        BOOL fill = (style == 1);
        CGFloat lw = fill ? 3 : 1.5;
        UIBezierPath *p = [UIBezierPath bezierPath]; p.lineWidth = lw;
        switch (kind) {
            case 0: { // карта: «булавка»
                UIBezierPath *pin = [UIBezierPath bezierPath]; pin.lineWidth = lw;
                [pin addArcWithCenter:CGPointMake(15, 12) radius:8 startAngle:M_PI * 0.8 endAngle:M_PI * 0.2 clockwise:YES];
                [pin addLineToPoint:CGPointMake(15, 28)]; [pin closePath];
                fill ? [pin fill] : [pin stroke];
                if (fill) { CGContextSetBlendMode(ctx, kCGBlendModeClear); [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(12, 9, 6, 6)] fill]; }
                break; }
            case 1: { // список
                for (int i = 0; i < 3; i++) {
                    CGFloat y = 7 + i * 8;
                    [p moveToPoint:CGPointMake(8, y)]; [p addLineToPoint:CGPointMake(26, y)];
                    [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(3, y - 1.5, 3, 3)] fill];
                }
                [p stroke]; break; }
            case 2: { // настройки: два ползунка
                [p moveToPoint:CGPointMake(3, 9)]; [p addLineToPoint:CGPointMake(27, 9)];
                [p moveToPoint:CGPointMake(3, 21)]; [p addLineToPoint:CGPointMake(27, 21)]; [p stroke];
                UIBezierPath *k1 = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(7, 4, 10, 10)];
                UIBezierPath *k2 = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(15, 16, 10, 10)];
                if (fill) { [k1 fill]; [k2 fill]; } else { CGContextSetBlendMode(ctx, kCGBlendModeClear); [k1 fill]; [k2 fill]; CGContextSetBlendMode(ctx, kCGBlendModeNormal); k1.lineWidth = lw; k2.lineWidth = lw; [k1 stroke]; [k2 stroke]; }
                break; }
            default: { // инфо
                UIBezierPath *c = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(3, 3, 24, 24)]; c.lineWidth = lw;
                fill ? [c fill] : [c stroke];
                if (fill) CGContextSetBlendMode(ctx, kCGBlendModeClear);
                [[UIBezierPath bezierPathWithRect:CGRectMake(14, 13, 2.5, 8)] fill];
                [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(13.5, 8, 3.5, 3.5)] fill];
                break; }
        }
    }
    UIImage *img = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return img;
}

#pragma mark - Сообщения

+ (void)showMessage:(NSString *)msg inView:(UIView *)host {
    if ([self isMaterial] && host) {
        // Snackbar вместо UIAlertView
        UILabel *l = [[UILabel alloc] initWithFrame:CGRectMake(8, host.bounds.size.height - 60, host.bounds.size.width - 16, 48)];
        l.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleTopMargin;
        l.backgroundColor = [UIColor colorWithWhite:0.2 alpha:0.96];
        l.textColor = [UIColor whiteColor]; l.font = [self font:14]; l.numberOfLines = 2;
        l.text = [@"  " stringByAppendingString:msg]; l.alpha = 0;
        l.layer.cornerRadius = 2; l.layer.masksToBounds = YES;
        [host addSubview:l];
        [UIView animateWithDuration:0.2 animations:^{ l.alpha = 1; } completion:^(BOOL f) {
            [UIView animateWithDuration:0.2 delay:3.5 options:0 animations:^{ l.alpha = 0; } completion:^(BOOL f2) { [l removeFromSuperview]; }];
        }];
    } else {
        UIAlertView *a = [[UIAlertView alloc] initWithTitle:@"ClassicRadar" message:msg delegate:nil cancelButtonTitle:@"OK" otherButtonTitles:nil];
        [a show];
    }
}
@end
