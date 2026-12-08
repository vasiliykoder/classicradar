#import "CRAircraftStore.h"
#import "CRAPIClient.h"

NSString *const CRAircraftDidUpdateNotification = @"CRAircraftDidUpdate";
NSString *const CRAircraftDidFailNotification = @"CRAircraftDidFail";
NSString *const CRAircraftSelectedNotification = @"CRAircraftSelected";

@implementation CRAircraftStore {
    NSTimer *_timer; BOOL _loading; NSInteger _failStreak; NSDate *_last;
}

+ (CRAircraftStore *)shared {
    static CRAircraftStore *s; static dispatch_once_t t;
    dispatch_once(&t, ^{ s = [[CRAircraftStore alloc] init]; });
    return s;
}

- (id)init {
    if ((self = [super init])) {
        _aircraft = @[];
        _region = MKCoordinateRegionMake(CLLocationCoordinate2DMake(50.0, 10.0), MKCoordinateSpanMake(8, 8));  // старт: Европа
    }
    return self;
}

- (void)startUpdating {
    if (_timer) return;
    _timer = [NSTimer scheduledTimerWithTimeInterval:8 target:self selector:@selector(refreshNow) userInfo:nil repeats:YES];
    [self refreshNow];
}
- (void)stopUpdating { [_timer invalidate]; _timer = nil; }

- (void)refreshNow {
    if (_loading) return;
    if (_last && [[NSDate date] timeIntervalSinceDate:_last] < 3) return;   // бережём анонимный лимит OpenSky
    _loading = YES; _last = [NSDate date];
    [CRAPIClient fetchStatesInRegion:self.region completion:^(NSArray *list, NSError *err) {
        _loading = NO;
        if (err) {
            _failStreak++;
            if (_failStreak == 1)   // показываем ошибку один раз за серию, не каждые 8 секунд
                [[NSNotificationCenter defaultCenter] postNotificationName:CRAircraftDidFailNotification object:nil userInfo:@{@"message": err.localizedDescription}];
            return;
        }
        _failStreak = 0;
        _aircraft = list;
        [[NSNotificationCenter defaultCenter] postNotificationName:CRAircraftDidUpdateNotification object:nil];
    }];
}
@end
