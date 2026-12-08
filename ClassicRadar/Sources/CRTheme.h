#import <UIKit/UIKit.h>
// Единая точка получения цветов/шрифтов/стилей из CRSettings
@interface CRTheme : NSObject
+ (UIColor *)accent;
+ (UIColor *)background;
+ (UIColor *)surface;
+ (UIColor *)text;
+ (UIColor *)subtext;
+ (UIFont *)font:(CGFloat)size;
+ (UIFont *)boldFont:(CGFloat)size;
+ (CGFloat)baseFontSize;
+ (NSTimeInterval)duration;
+ (BOOL)isClassic;
+ (BOOL)isMaterial;
+ (BOOL)isIOS7;   // iOS 7+ (проверка по наличию barTintColor)
+ (NSDictionary *)barTitleAttributesWithFont:(UIFont *)font;
+ (NSDictionary *)tabTitleAttributesWithFont:(UIFont *)font;
+ (UIColor *)color:(UIColor *)c scaledBy:(CGFloat)f;
+ (UIImage *)gradientImageFrom:(UIColor *)top to:(UIColor *)bottom height:(CGFloat)h;
+ (void)applyShadowToLayer:(CALayer *)l force:(BOOL)force;
+ (void)styleNavigationBar:(UINavigationBar *)bar;
+ (void)styleTabBar:(UITabBar *)bar;
+ (void)prepareController:(UIViewController *)vc extendUnderBars:(BOOL)extend;
// Иконки, рисуются через UIBezierPath (без PNG)
+ (UIImage *)planeImageWithColor:(UIColor *)c;
+ (UIImage *)tabIconKind:(NSInteger)kind;   // 0 map, 1 list, 2 settings, 3 about
+ (UIImage *)locateIcon;
// Сообщение: snackbar (Material) или UIAlertView
+ (void)showMessage:(NSString *)msg inView:(UIView *)host;
@end
