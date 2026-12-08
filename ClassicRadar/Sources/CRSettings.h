#import <Foundation/Foundation.h>
// Уведомление об ЛЮБОМ изменении настроек — на него подписаны все экраны
extern NSString *const CRSettingsDidChangeNotification;

// Хранилище настроек: NSUserDefaults, ключи cr_<param>
@interface CRSettings : NSObject
+ (CRSettings *)shared;
- (NSNumber *)numberForParam:(NSString *)p;
- (CGFloat)floatForParam:(NSString *)p;
- (NSInteger)intForParam:(NSString *)p;
- (BOOL)boolForParam:(NSString *)p;
// Запись помечает пресет как Custom
- (void)setNumber:(NSNumber *)v forParam:(NSString *)p;
- (void)setNumbersForParams:(NSDictionary *)d;
// @"classic" / @"flat" / @"material"
- (NSString *)presetName;
- (BOOL)isCustom;
- (void)applyPreset:(NSString *)name;
- (void)resetToPreset;
@end
