#import "CRMapViewController.h"
#import "CRListViewController.h"
#import "CRAircraftStore.h"
#import "CRButton.h"
#import "CRTheme.h"
#import "CRSettings.h"
#import "CRCrashLog.h"

@interface CRMapViewController () <MKMapViewDelegate>
@end

@implementation CRMapViewController {
    MKMapView *_map; CRButton *_fab; CRListViewController *_list;
    NSMutableDictionary *_byID; MKPolygon *_dark; CLLocationManager *_lm;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    CRCrumb(@"map: viewDidLoad");
    self.title = CRL(@"Radar");
    _byID = [NSMutableDictionary dictionary];

    _map = [[MKMapView alloc] initWithFrame:self.view.bounds];
    _map.delegate = self;
    CRCrumb(@"map: MKMapView created");
    [_map setRegion:[CRAircraftStore shared].region];
    [self.view addSubview:_map];
    CRCrumb(@"map: region set");

    // Список, встроенный под/над картой (если раскладка не fullscreen)
    _list = [[CRListViewController alloc] init];
    _list.embedded = YES;
    [self addChildViewController:_list];
    [self.view addSubview:_list.view];
    [_list didMoveToParentViewController:self];

    CRCrumb(@"map: list embedded");
    _fab = [[CRButton alloc] initWithFrame:CGRectZero];   // buttonWithType: вернул бы обычный UIButton
    _fab.isFAB = YES;
    _fab.frame = CGRectMake(0, 0, 56, 56);
    [_fab setImage:[CRTheme locateIcon] forState:UIControlStateNormal];
    [_fab addTarget:self action:@selector(locateTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:_fab];

    NSNotificationCenter *nc = [NSNotificationCenter defaultCenter];
    [nc addObserver:self selector:@selector(aircraftUpdated) name:CRAircraftDidUpdateNotification object:nil];
    [nc addObserver:self selector:@selector(aircraftFailed:) name:CRAircraftDidFailNotification object:nil];
    [nc addObserver:self selector:@selector(aircraftSelected:) name:CRAircraftSelectedNotification object:nil];
    [nc addObserver:self selector:@selector(settingsChanged) name:CRSettingsDidChangeNotification object:nil];
    CRCrumb(@"map: fab added");
    [self settingsChanged];
    CRCrumb(@"map: viewDidLoad done");
}

- (void)dealloc { [[NSNotificationCenter defaultCenter] removeObserver:self]; }

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self settingsChanged];
}

#pragma mark - Раскладка

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGFloat W = self.view.bounds.size.width, H = self.view.bounds.size.height;
    NSInteger layout = [[CRSettings shared] intForParam:@"layout"];
    CGRect mapR = CGRectMake(0, 0, W, H), listR = CGRectZero;
    if (layout == 0)      { mapR = CGRectMake(0, 0, W, H * 0.6);        listR = CGRectMake(0, H * 0.6, W, H * 0.4); }   // карта сверху
    else if (layout == 1) { listR = CGRectMake(0, 0, W, H * 0.4);       mapR = CGRectMake(0, H * 0.4, W, H * 0.6); }   // карта снизу
    _map.frame = mapR;
    _list.view.frame = listR;
    _list.view.hidden = (layout == 2);                                                                                 // fullscreen
    _fab.frame = CGRectMake(W - 72, CGRectGetMaxY(mapR) - 72, 56, 56);
}

- (void)settingsChanged {
    CRSettings *s = [CRSettings shared];
    BOOL full = ([s intForParam:@"layout"] == 2);
    // В fullscreen и с blur карта просвечивает под полупрозрачным nav bar
    [CRTheme prepareController:self extendUnderBars:(full && [s boolForParam:@"blur"])];
    self.view.backgroundColor = [CRTheme background];
    [self.view setNeedsLayout];
    [_fab setNeedsLayout];
    // Тёмная карта = стандартный mapType + затемняющий оверлей
    if ([s intForParam:@"map_style"] == 1) {
        if (!_dark) {
            CLLocationCoordinate2D c[4] = {{85,-180},{85,180},{-85,180},{-85,-180}};
            _dark = [MKPolygon polygonWithCoordinates:c count:4];
            [_map addOverlay:_dark];
        }
    } else if (_dark) { [_map removeOverlay:_dark]; _dark = nil; }
    _map.mapType = MKMapTypeStandard;
    // Перекрашиваем иконки самолётов
    UIImage *img = [CRTheme planeImageWithColor:[CRTheme accent]];
    for (CRAircraft *a in _byID.allValues) [_map viewForAnnotation:a].image = img;
}

#pragma mark - Данные

- (void)aircraftUpdated {
    NSMutableSet *seen = [NSMutableSet set];
    NSMutableArray *toAdd = [NSMutableArray array], *toRemove = [NSMutableArray array];
    NSTimeInterval dur = [CRTheme duration] > 0 ? 1.5 : 0;   // плавное перемещение между опросами
    for (CRAircraft *n in [CRAircraftStore shared].aircraft) {
        [seen addObject:n.icao24];
        CRAircraft *old = _byID[n.icao24];
        if (old) {
            void (^apply)(void) = ^{ [old updateFrom:n]; };
            if (dur > 0) [UIView animateWithDuration:dur delay:0 options:UIViewAnimationOptionCurveLinear animations:apply completion:nil];
            else apply();
            [self rotateView:[_map viewForAnnotation:old] forAircraft:old];
        } else {
            _byID[n.icao24] = n; [toAdd addObject:n];
        }
    }
    for (NSString *k in [_byID allKeys]) if (![seen containsObject:k]) { [toRemove addObject:_byID[k]]; [_byID removeObjectForKey:k]; }
    if (toRemove.count) [_map removeAnnotations:toRemove];
    if (toAdd.count) [_map addAnnotations:toAdd];
}

- (void)aircraftFailed:(NSNotification *)n { [CRTheme showMessage:n.userInfo[@"message"] inView:self.view]; }

- (void)aircraftSelected:(NSNotification *)n {
    CRAircraft *a = _byID[n.object];
    if (!a) return;
    [_map setCenterCoordinate:a.coordinate animated:YES];
    [_map selectAnnotation:a animated:YES];
}

- (void)rotateView:(MKAnnotationView *)v forAircraft:(CRAircraft *)a {
    if (!v) return;
    v.transform = CGAffineTransformMakeRotation(a.heading * M_PI / 180.0);   // иконка по курсу
    v.alpha = a.onGround ? 0.5 : 1.0;                                         // на земле — полупрозрачная
}

#pragma mark - FAB

- (void)locateTapped {
    if (!_lm) { _lm = [[CLLocationManager alloc] init]; }
    if ([_lm respondsToSelector:@selector(requestWhenInUseAuthorization)]) [_lm requestWhenInUseAuthorization];   // iOS 8+
    _map.showsUserLocation = YES;
    CLLocation *loc = _map.userLocation.location;
    if (loc) [_map setCenterCoordinate:loc.coordinate animated:YES];
    else [CRTheme showMessage:CRL(@"Determining your location…") inView:self.view];
}

- (void)mapView:(MKMapView *)m didUpdateUserLocation:(MKUserLocation *)u {
    static BOOL centered;
    if (!centered && u.location) { centered = YES; [m setCenterCoordinate:u.location.coordinate animated:YES]; }
}

#pragma mark - MKMapViewDelegate

- (void)mapView:(MKMapView *)m regionDidChangeAnimated:(BOOL)animated {
    [CRAircraftStore shared].region = m.region;
    [[CRAircraftStore shared] refreshNow];
}

- (MKAnnotationView *)mapView:(MKMapView *)m viewForAnnotation:(id<MKAnnotation>)ann {
    if (![ann isKindOfClass:[CRAircraft class]]) return nil;
    MKAnnotationView *v = [m dequeueReusableAnnotationViewWithIdentifier:@"plane"];
    if (!v) { v = [[MKAnnotationView alloc] initWithAnnotation:ann reuseIdentifier:@"plane"]; v.canShowCallout = YES; }
    v.annotation = ann;
    v.image = [CRTheme planeImageWithColor:[CRTheme accent]];
    [self rotateView:v forAircraft:(CRAircraft *)ann];
    return v;
}

// iOS 7+
- (MKOverlayRenderer *)mapView:(MKMapView *)m rendererForOverlay:(id<MKOverlay>)o {
    MKPolygonRenderer *r = [[MKPolygonRenderer alloc] initWithPolygon:(MKPolygon *)o];
    r.fillColor = [UIColor colorWithWhite:0 alpha:0.5]; r.strokeColor = [UIColor clearColor];
    return r;
}
// iOS 6
- (MKOverlayView *)mapView:(MKMapView *)m viewForOverlay:(id<MKOverlay>)o {
    MKPolygonView *v = [[MKPolygonView alloc] initWithPolygon:(MKPolygon *)o];
    v.fillColor = [UIColor colorWithWhite:0 alpha:0.5]; v.strokeColor = [UIColor clearColor];
    return v;
}
@end
