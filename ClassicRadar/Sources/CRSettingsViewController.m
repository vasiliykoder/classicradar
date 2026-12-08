#import "CRSettingsViewController.h"
#import "CRPreviewView.h"
#import "CRSettings.h"
#import "CRTheme.h"

// --- Описания строк таблицы настроек ---
static NSDictionary *SEG(NSString *t, NSString *k, NSArray *items, NSArray *vals) {
    NSMutableDictionary *d = [@{@"t":@"seg", @"title":CRL(t), @"key":k, @"items":items} mutableCopy];
    if (vals) d[@"values"] = vals;
    return d;
}
static NSDictionary *SLD(NSString *t, NSString *k, float mn, float mx, NSString *f) {
    return @{@"t":@"slider", @"title":CRL(t), @"key":k, @"min":@(mn), @"max":@(mx), @"fmt":f};
}
static NSDictionary *SWT(NSString *t, NSString *k) { return @{@"t":@"switch", @"title":CRL(t), @"key":k}; }
static NSDictionary *BTN(NSString *t, NSInteger a) { return @{@"t":@"button", @"title":CRL(t), @"action":@(a)}; }

@implementation CRSettingsViewController {
    CRPreviewView *_preview; UITableView *_table; NSArray *_sections; BOOL _lastCustom; NSArray *_palette;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = CRL(@"Settings");
    [CRTheme prepareController:self extendUnderBars:NO];
    CGFloat W = self.view.bounds.size.width, H = self.view.bounds.size.height;
    _preview = [[CRPreviewView alloc] initWithFrame:CGRectMake(0, 0, W, 200)];
    _preview.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    [self.view addSubview:_preview];
    _table = [[UITableView alloc] initWithFrame:CGRectMake(0, 200, W, H - 200) style:UITableViewStyleGrouped];
    _table.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    _table.dataSource = self; _table.delegate = self;
    [self.view addSubview:_table];

    // 12 цветов акцента (r,g,b)
    _palette = @[@[@.957,@.263,@.212], @[@.914,@.118,@.388], @[@.612,@.153,@.690], @[@.404,@.227,@.718],
                 @[@.247,@.318,@.710], @[@.129,@.588,@.953], @[@0,@.478,@1], @[@0,@.588,@.533],
                 @[@.298,@.686,@.314], @[@1,@.596,@0], @[@1,@.341,@.133], @[@.376,@.490,@.545]];

    _sections = @[
      @{@"title":CRL(@"Theme"), @"rows":@[ @{@"t":@"preset"} ]},
      @{@"title":CRL(@"Colors"), @"rows":@[
          @{@"t":@"swatch"},
          SLD(@"Accent red", @"accent_r", 0, 1, @"%.2f"), SLD(@"Accent green", @"accent_g", 0, 1, @"%.2f"), SLD(@"Accent blue", @"accent_b", 0, 1, @"%.2f"),
          SEG(@"Background", @"bg_mode", @[CRL(@"Light"), CRL(@"Dark"), CRL(@"Custom")], nil),
          SLD(@"Background red", @"bg_r", 0, 1, @"%.2f"), SLD(@"Background green", @"bg_g", 0, 1, @"%.2f"), SLD(@"Background blue", @"bg_b", 0, 1, @"%.2f")]},
      @{@"title":CRL(@"Font & shape"), @"rows":@[
          SEG(@"Font", @"font", @[@"Helv. Neue", @"Helvetica", @"Avenir", @"System"], nil),
          SLD(@"Font size", @"font_size", 10, 24, @"%.0f pt"),
          SEG(@"Button shape", @"btn_shape", @[CRL(@"Square"), CRL(@"Rounded"), CRL(@"Capsule"), CRL(@"Circle")], nil),
          SLD(@"Corner radius", @"btn_radius", 4, 20, @"%.0f pt"),
          SEG(@"Border width", @"border", @[@"0 pt", @"1 pt", @"2 pt"], @[@0, @1, @2]),
          SWT(@"Shadows", @"shadow"), SLD(@"Shadow intensity", @"shadow_amt", 0, 1, @"%.2f"),
          SWT(@"Nav bar blur (iOS 7+)", @"blur"),
          SEG(@"Tab bar icons", @"tab_icons", @[@"SF-like", CRL(@"Glyphs"), CRL(@"Letters")], nil)]},
      @{@"title":CRL(@"Animations"), @"rows":@[ SWT(@"Animations", @"anim"), SLD(@"Animation speed", @"anim_speed", 0.1, 0.5, @"%.2f s") ]},
      @{@"title":CRL(@"Map"), @"rows":@[
          SEG(@"Map style", @"map_style", @[CRL(@"Standard"), CRL(@"Dark")], nil),
          SEG(@"Layout", @"layout", @[CRL(@"Map on top"), CRL(@"Map at bottom"), CRL(@"Fullscreen")], nil)]},
      @{@"title":CRL(@"List"), @"rows":@[ SEG(@"Row height", @"row_height", @[@"32", @"44", @"60"], @[@32, @44, @60]) ]},
      @{@"title":CRL(@"Reset"), @"rows":@[ BTN(@"Reset to preset", 0), BTN(@"Restore defaults", 1) ]}
    ];
    _lastCustom = [[CRSettings shared] isCustom];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(settingsChanged) name:CRSettingsDidChangeNotification object:nil];
    [self applyTheme];
}
- (void)dealloc { [[NSNotificationCenter defaultCenter] removeObserver:self]; }

- (void)applyTheme {
    UIView *bg = [[UIView alloc] init]; bg.backgroundColor = [CRTheme background];
    _table.backgroundView = bg;
    _table.backgroundColor = [CRTheme background];
    self.view.backgroundColor = [CRTheme background];
}

- (void)settingsChanged {
    [self applyTheme];
    for (UITableViewCell *c in _table.visibleCells) {
        c.backgroundColor = [CRTheme surface];
        UILabel *t = (UILabel *)[c.contentView viewWithTag:11]; t.font = [CRTheme font:15]; t.textColor = [CRTheme text];
        UILabel *v = (UILabel *)[c.contentView viewWithTag:12]; v.font = [CRTheme font:13]; v.textColor = [CRTheme subtext];
        for (UIView *sv in c.contentView.subviews)
            if ([sv isKindOfClass:[UISegmentedControl class]])
                ((UISegmentedControl *)sv).tintColor = [CRTheme accent];   // iOS 6: tintColor есть у UISegmentedControl
    }
    BOOL custom = [[CRSettings shared] isCustom];
    if (custom != _lastCustom) {          // подпись «(Custom)» в заголовке секции «Тема»
        _lastCustom = custom;
        [_table reloadSections:[NSIndexSet indexSetWithIndex:0] withRowAnimation:UITableViewRowAnimationNone];
    }
}

#pragma mark - Table

- (NSInteger)numberOfSectionsInTableView:(UITableView *)t { return _sections.count; }
- (NSInteger)tableView:(UITableView *)t numberOfRowsInSection:(NSInteger)s { return [_sections[s][@"rows"] count]; }

- (UIView *)tableView:(UITableView *)t viewForHeaderInSection:(NSInteger)s {
    UILabel *l = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, 320, 30)];
    l.backgroundColor = [UIColor clearColor]; l.textColor = [CRTheme subtext]; l.font = [CRTheme boldFont:13];
    NSString *title = _sections[s][@"title"];
    if (s == 0) {
        NSString *names[] = {@"Classic", @"Flat", @"Material"};
        NSInteger i = [@[@"classic", @"flat", @"material"] indexOfObject:[[CRSettings shared] presetName]];
        title = [NSString stringWithFormat:@"%@ — %@%@", title, names[MAX(i, 0)], [[CRSettings shared] isCustom] ? @" (Custom)" : @""];
    }
    l.text = [@"   " stringByAppendingString:title];
    return l;
}
- (CGFloat)tableView:(UITableView *)t heightForHeaderInSection:(NSInteger)s { return 34; }

- (CGFloat)tableView:(UITableView *)t heightForRowAtIndexPath:(NSIndexPath *)ip {
    NSString *type = _sections[ip.section][@"rows"][ip.row][@"t"];
    if ([type isEqualToString:@"swatch"]) return 110;
    if ([type isEqualToString:@"switch"] || [type isEqualToString:@"button"]) return 44;
    return 66;
}

- (void)tableView:(UITableView *)t willDisplayCell:(UITableViewCell *)c forRowAtIndexPath:(NSIndexPath *)ip { c.backgroundColor = [CRTheme surface]; }

- (UITableViewCell *)tableView:(UITableView *)t cellForRowAtIndexPath:(NSIndexPath *)ip {
    NSDictionary *row = _sections[ip.section][@"rows"][ip.row];
    NSString *type = row[@"t"];
    CRSettings *S = [CRSettings shared];
    NSInteger tag = ip.section * 100 + ip.row;
    // Ячейки не переиспользуем: контролы собираются под текущие значения
    UITableViewCell *c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
    c.selectionStyle = UITableViewCellSelectionStyleNone;
    UIView *cv = c.contentView;
    UILabel *tl = [[UILabel alloc] initWithFrame:CGRectMake(15, 6, 190, 22)];
    tl.tag = 11; tl.backgroundColor = [UIColor clearColor]; tl.font = [CRTheme font:15]; tl.textColor = [CRTheme text];
    tl.text = row[@"title"];
    [cv addSubview:tl];

    if ([type isEqualToString:@"preset"]) {
        tl.text = CRL(@"Preset");
        UISegmentedControl *sc = [[UISegmentedControl alloc] initWithItems:@[@"Classic", @"Flat", @"Material"]];
        sc.segmentedControlStyle = UISegmentedControlStyleBar; sc.tintColor = [CRTheme accent];
        sc.frame = CGRectMake(15, 32, 270, 28); sc.autoresizingMask = UIViewAutoresizingFlexibleWidth;
        sc.selectedSegmentIndex = [@[@"classic", @"flat", @"material"] indexOfObject:[S presetName]];
        [sc addTarget:self action:@selector(presetChanged:) forControlEvents:UIControlEventValueChanged];
        [cv addSubview:sc];
    } else if ([type isEqualToString:@"seg"]) {
        UISegmentedControl *sc = [[UISegmentedControl alloc] initWithItems:row[@"items"]];
        sc.segmentedControlStyle = UISegmentedControlStyleBar; sc.tintColor = [CRTheme accent];
        sc.frame = CGRectMake(15, 32, 270, 28); sc.autoresizingMask = UIViewAutoresizingFlexibleWidth;
        NSArray *vals = row[@"values"]; NSNumber *cur = [S numberForParam:row[@"key"]];
        NSUInteger idx = vals ? [vals indexOfObject:cur] : [cur unsignedIntegerValue];
        sc.selectedSegmentIndex = (idx == NSNotFound) ? 0 : idx;
        sc.tag = tag;
        [sc addTarget:self action:@selector(segChanged:) forControlEvents:UIControlEventValueChanged];
        [cv addSubview:sc];
    } else if ([type isEqualToString:@"slider"]) {
        UILabel *vl = [[UILabel alloc] initWithFrame:CGRectMake(205, 6, 80, 22)];
        vl.tag = 12; vl.backgroundColor = [UIColor clearColor]; vl.textAlignment = NSTextAlignmentRight;
        vl.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin; vl.font = [CRTheme font:13]; vl.textColor = [CRTheme subtext];
        vl.text = [NSString stringWithFormat:row[@"fmt"], [S floatForParam:row[@"key"]]];
        [cv addSubview:vl];
        UISlider *sl = [[UISlider alloc] initWithFrame:CGRectMake(15, 32, 270, 28)];
        sl.autoresizingMask = UIViewAutoresizingFlexibleWidth;
        sl.minimumValue = [row[@"min"] floatValue]; sl.maximumValue = [row[@"max"] floatValue];
        sl.value = [S floatForParam:row[@"key"]]; sl.tag = tag;
        [sl addTarget:self action:@selector(sliderChanged:) forControlEvents:UIControlEventValueChanged];
        [cv addSubview:sl];
    } else if ([type isEqualToString:@"switch"]) {
        tl.frame = CGRectMake(15, 11, 190, 22);
        UISwitch *sw = [[UISwitch alloc] init];
        sw.frame = CGRectMake(cv.bounds.size.width - 79 - 15, 8, 79, 27);
        sw.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin;
        sw.on = [S boolForParam:row[@"key"]]; sw.tag = tag;
        [sw addTarget:self action:@selector(switchChanged:) forControlEvents:UIControlEventValueChanged];
        [cv addSubview:sw];
    } else if ([type isEqualToString:@"swatch"]) {
        tl.text = CRL(@"Accent color");
        for (NSUInteger i = 0; i < _palette.count; i++) {
            NSArray *rgb = _palette[i];
            UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
            b.frame = CGRectMake(15 + (i % 6) * 46, 34 + (i / 6) * 36, 34, 34);
            b.backgroundColor = [UIColor colorWithRed:[rgb[0] floatValue] green:[rgb[1] floatValue] blue:[rgb[2] floatValue] alpha:1];
            b.layer.cornerRadius = 17; b.layer.borderWidth = 2; b.layer.borderColor = [UIColor colorWithWhite:0.8 alpha:1].CGColor;
            b.tag = i;
            [b addTarget:self action:@selector(swatchTapped:) forControlEvents:UIControlEventTouchUpInside];
            [cv addSubview:b];
        }
    } else if ([type isEqualToString:@"button"]) {
        tl.frame = CGRectMake(15, 11, 270, 22); tl.textColor = [CRTheme accent];
        c.selectionStyle = UITableViewCellSelectionStyleBlue;
    }
    return c;
}

#pragma mark - Действия

- (NSDictionary *)rowForControl:(UIView *)v { return _sections[v.tag / 100][@"rows"][v.tag % 100]; }

- (void)presetChanged:(UISegmentedControl *)sc {
    [[CRSettings shared] applyPreset:@[@"classic", @"flat", @"material"][sc.selectedSegmentIndex]];
    [_table reloadData];   // все значения поменялись — перерисовываем контролы
}
- (void)segChanged:(UISegmentedControl *)sc {
    NSDictionary *row = [self rowForControl:sc];
    NSNumber *v = row[@"values"] ? row[@"values"][sc.selectedSegmentIndex] : @(sc.selectedSegmentIndex);
    [[CRSettings shared] setNumber:v forParam:row[@"key"]];
}
- (void)sliderChanged:(UISlider *)sl {
    NSDictionary *row = [self rowForControl:sl];
    [[CRSettings shared] setNumber:@(sl.value) forParam:row[@"key"]];
    UILabel *vl = (UILabel *)[sl.superview viewWithTag:12];
    vl.text = [NSString stringWithFormat:row[@"fmt"], sl.value];
}
- (void)switchChanged:(UISwitch *)sw { [[CRSettings shared] setNumber:@(sw.on) forParam:[self rowForControl:sw][@"key"]]; }

- (void)swatchTapped:(UIButton *)b {
    NSArray *rgb = _palette[b.tag];
    [[CRSettings shared] setNumbersForParams:@{@"accent_r": rgb[0], @"accent_g": rgb[1], @"accent_b": rgb[2]}];
    [_table reloadSections:[NSIndexSet indexSetWithIndex:1] withRowAnimation:UITableViewRowAnimationNone];   // обновить RGB-слайдеры
}

- (void)tableView:(UITableView *)t didSelectRowAtIndexPath:(NSIndexPath *)ip {
    [t deselectRowAtIndexPath:ip animated:YES];
    NSDictionary *row = _sections[ip.section][@"rows"][ip.row];
    if (![row[@"t"] isEqualToString:@"button"]) return;
    if ([row[@"action"] integerValue] == 0) [[CRSettings shared] resetToPreset];
    else [[CRSettings shared] applyPreset:@"flat"];
    _lastCustom = NO;
    [_table reloadData];
}
@end
