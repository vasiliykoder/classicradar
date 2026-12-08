#import <UIKit/UIKit.h>
// Кнопка, которая сама берёт форму/цвет/обводку/тень из настроек.
// Для Classic рисует глянец, для Material — ripple. Перерисовка — в layoutSubviews (setNeedsLayout).
@interface CRButton : UIButton
@property (nonatomic, assign) BOOL isFAB;   // 56pt круглая плавающая кнопка
- (void)refreshStyle;
@end
