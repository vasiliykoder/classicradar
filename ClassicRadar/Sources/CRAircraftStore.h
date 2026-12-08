#import <MapKit/MapKit.h>
#import "CRAircraft.h"
extern NSString *const CRAircraftDidUpdateNotification;   // данные обновились
extern NSString *const CRAircraftDidFailNotification;     // userInfo[@"message"]
extern NSString *const CRAircraftSelectedNotification;    // object = icao24
// Общее хранилище: таймер 8 с, один запрос за раз
@interface CRAircraftStore : NSObject
@property (nonatomic, strong, readonly) NSArray *aircraft;
@property (nonatomic, assign) MKCoordinateRegion region;
+ (CRAircraftStore *)shared;
- (void)startUpdating;
- (void)stopUpdating;
- (void)refreshNow;
@end
