#import "CRListViewController.h"
#import "CRAircraftStore.h"
#import "CRTheme.h"
#import "CRSettings.h"
#import "CRCrashLog.h"

@implementation CRListViewController {
    UITableView *_table; UISegmentedControl *_sort; NSArray *_sorted;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    CRCrumb(@"list: viewDidLoad");
    self.title = CRL(@"Aircraft");
    [CRTheme prepareController:self extendUnderBars:NO];
    _table = [[UITableView alloc] initWithFrame:self.view.bounds style:UITableViewStylePlain];
    _table.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    _table.dataSource = self; _table.delegate = self;
    [self.view addSubview:_table];

    // Сортировка: высота / скорость / позывной
    _sort = [[UISegmentedControl alloc] initWithItems:@[CRL(@"Altitude"), CRL(@"Speed"), CRL(@"Callsign")]];
    _sort.segmentedControlStyle = UISegmentedControlStyleBar;
    _sort.selectedSegmentIndex = 0;
    _sort.frame = CGRectMake(8, 6, 304, 30);
    _sort.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    [_sort addTarget:self action:@selector(sortChanged) forControlEvents:UIControlEventValueChanged];
    UIView *hdr = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 320, 42)];
    hdr.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    [hdr addSubview:_sort];
    _table.tableHeaderView = hdr;

    NSNotificationCenter *nc = [NSNotificationCenter defaultCenter];
    [nc addObserver:self selector:@selector(reload) name:CRAircraftDidUpdateNotification object:nil];
    [nc addObserver:self selector:@selector(refreshTheme) name:CRSettingsDidChangeNotification object:nil];
    [self refreshTheme];
    [self reload];
}

- (void)dealloc { [[NSNotificationCenter defaultCenter] removeObserver:self]; }

- (void)sortChanged { [self reload]; }

- (void)reload {
    NSArray *src = [CRAircraftStore shared].aircraft;
    NSInteger m = _sort.selectedSegmentIndex;
    _sorted = [src sortedArrayUsingComparator:^NSComparisonResult(CRAircraft *a, CRAircraft *b) {
        if (m == 0) return a.altitude < b.altitude ? NSOrderedDescending : (a.altitude > b.altitude ? NSOrderedAscending : NSOrderedSame);
        if (m == 1) return a.velocity < b.velocity ? NSOrderedDescending : (a.velocity > b.velocity ? NSOrderedAscending : NSOrderedSame);
        return [[a title] compare:[b title]];
    }];
    if (_sorted.count > 300) _sorted = [_sorted subarrayWithRange:NSMakeRange(0, 300)];
    [_table reloadData];
}

- (void)refreshTheme {
    _table.backgroundColor = [CRTheme background];
    _table.rowHeight = [[CRSettings shared] floatForParam:@"row_height"];
    _sort.tintColor = [CRTheme accent];
    [_table reloadData];
}

- (void)viewWillAppear:(BOOL)animated { [super viewWillAppear:animated]; [self refreshTheme]; }

#pragma mark - Table

- (NSInteger)tableView:(UITableView *)t numberOfRowsInSection:(NSInteger)s { return _sorted.count; }
- (CGFloat)tableView:(UITableView *)t heightForRowAtIndexPath:(NSIndexPath *)i { return [[CRSettings shared] floatForParam:@"row_height"]; }

- (UITableViewCell *)tableView:(UITableView *)t cellForRowAtIndexPath:(NSIndexPath *)ip {
    UITableViewCell *c = [t dequeueReusableCellWithIdentifier:@"c"];
    if (!c) c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:@"c"];
    CRAircraft *a = _sorted[ip.row];
    c.textLabel.text = [a title];
    c.detailTextLabel.text = [NSString stringWithFormat:@"%.0f m  %.0f km/h", a.altitude, a.velocity * 3.6];
    c.textLabel.font = [CRTheme boldFont:[CRTheme baseFontSize]];
    c.detailTextLabel.font = [CRTheme font:MAX(9, [CRTheme baseFontSize] - 3)];
    c.textLabel.textColor = [CRTheme text];
    c.detailTextLabel.textColor = [CRTheme accent];
    return c;
}

- (void)tableView:(UITableView *)t willDisplayCell:(UITableViewCell *)c forRowAtIndexPath:(NSIndexPath *)ip {
    UIColor *base = [CRTheme surface];
    // Classic: «полоски» как в iOS 6
    c.backgroundColor = ([CRTheme isClassic] && ip.row % 2) ? [CRTheme color:base scaledBy:0.95] : base;
}

- (void)tableView:(UITableView *)t didSelectRowAtIndexPath:(NSIndexPath *)ip {
    [t deselectRowAtIndexPath:ip animated:YES];
    CRAircraft *a = _sorted[ip.row];
    if (!self.embedded) self.tabBarController.selectedIndex = 0;
    [[NSNotificationCenter defaultCenter] postNotificationName:CRAircraftSelectedNotification object:a.icao24];
}
@end
