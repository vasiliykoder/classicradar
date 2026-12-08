#import "CRSettings.h"

NSString *const CRSettingsDidChangeNotification = @"CRSettingsDidChangeNotification";
static NSString *CRKey(NSString *p) { return [@"cr_" stringByAppendingString:p]; }

// Наборы значений трёх пресетов
static NSDictionary *CRPresetDict(NSString *name) {
    if ([name isEqualToString:@"classic"]) {
        return @{@"accent_r":@0.18,@"accent_g":@0.42,@"accent_b":@0.72,
                 @"bg_mode":@0,@"bg_r":@1,@"bg_g":@1,@"bg_b":@1,
                 @"font":@1,@"font_size":@16,@"btn_shape":@1,@"btn_radius":@8,@"border":@1,
                 @"shadow":@1,@"shadow_amt":@0.4,@"blur":@0,@"tab_icons":@1,
                 @"anim":@1,@"anim_speed":@0.3,@"map_style":@0,@"row_height":@44,@"layout":@0};
    }
    if ([name isEqualToString:@"material"]) {
        return @{@"accent_r":@0.129,@"accent_g":@0.588,@"accent_b":@0.953,
                 @"bg_mode":@2,@"bg_r":@0.98,@"bg_g":@0.98,@"bg_b":@0.98,
                 @"font":@3,@"font_size":@16,@"btn_shape":@1,@"btn_radius":@4,@"border":@0,
                 @"shadow":@1,@"shadow_amt":@0.6,@"blur":@0,@"tab_icons":@0,
                 @"anim":@1,@"anim_speed":@0.25,@"map_style":@0,@"row_height":@60,@"layout":@0};
    }
    // flat (iOS 7)
    return @{@"accent_r":@0,@"accent_g":@0.478,@"accent_b":@1,
             @"bg_mode":@0,@"bg_r":@1,@"bg_g":@1,@"bg_b":@1,
             @"font":@0,@"font_size":@16,@"btn_shape":@1,@"btn_radius":@6,@"border":@0,
             @"shadow":@0,@"shadow_amt":@0.3,@"blur":@1,@"tab_icons":@0,
             @"anim":@1,@"anim_speed":@0.25,@"map_style":@0,@"row_height":@44,@"layout":@0};
}

@implementation CRSettings

+ (CRSettings *)shared {
    static CRSettings *s; static dispatch_once_t t;
    dispatch_once(&t, ^{
        s = [[CRSettings alloc] init];
        // Первый запуск — пресет Flat
        if (![[NSUserDefaults standardUserDefaults] objectForKey:CRKey(@"preset")]) [s writePreset:@"flat"];
    });
    return s;
}

- (void)writePreset:(NSString *)name {
    NSUserDefaults *u = [NSUserDefaults standardUserDefaults];
    [CRPresetDict(name) enumerateKeysAndObjectsUsingBlock:^(id k, id v, BOOL *stop) { [u setObject:v forKey:CRKey(k)]; }];
    [u setObject:name forKey:CRKey(@"preset")];
    [u setBool:NO forKey:CRKey(@"custom")];
    [u synchronize];
}

- (NSNumber *)numberForParam:(NSString *)p {
    id v = [[NSUserDefaults standardUserDefaults] objectForKey:CRKey(p)];
    if (![v isKindOfClass:[NSNumber class]]) v = CRPresetDict(@"flat")[p];
    return v ?: @0;
}
- (CGFloat)floatForParam:(NSString *)p { return [[self numberForParam:p] floatValue]; }
- (NSInteger)intForParam:(NSString *)p { return [[self numberForParam:p] integerValue]; }
- (BOOL)boolForParam:(NSString *)p { return [[self numberForParam:p] boolValue]; }

- (void)setNumber:(NSNumber *)v forParam:(NSString *)p { [self setNumbersForParams:@{p: v}]; }

- (void)setNumbersForParams:(NSDictionary *)d {
    NSUserDefaults *u = [NSUserDefaults standardUserDefaults];
    [d enumerateKeysAndObjectsUsingBlock:^(id k, id v, BOOL *stop) { [u setObject:v forKey:CRKey(k)]; }];
    [u setBool:YES forKey:CRKey(@"custom")];   // любое изменение = Custom
    [u synchronize];
    [[NSNotificationCenter defaultCenter] postNotificationName:CRSettingsDidChangeNotification object:nil];
}

- (NSString *)presetName { return [[NSUserDefaults standardUserDefaults] stringForKey:CRKey(@"preset")] ?: @"flat"; }
- (BOOL)isCustom { return [[NSUserDefaults standardUserDefaults] boolForKey:CRKey(@"custom")]; }

- (void)applyPreset:(NSString *)name {
    [self writePreset:name];
    [[NSNotificationCenter defaultCenter] postNotificationName:CRSettingsDidChangeNotification object:nil];
}
- (void)resetToPreset { [self applyPreset:[self presetName]]; }
@end
