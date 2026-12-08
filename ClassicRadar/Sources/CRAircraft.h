#import <MapKit/MapKit.h>
// Модель самолёта + MKAnnotation
@interface CRAircraft : NSObject <MKAnnotation>
@property (nonatomic, copy) NSString *icao24;
@property (nonatomic, copy) NSString *callsign;
@property (nonatomic, copy) NSString *country;
@property (nonatomic, assign) CLLocationCoordinate2D coordinate;
@property (nonatomic, assign) double altitude;   // метры
@property (nonatomic, assign) double velocity;   // м/с
@property (nonatomic, assign) double heading;    // градусы, 0 = север
@property (nonatomic, assign) NSInteger category;
@property (nonatomic, assign) BOOL onGround;
// Разбор одного элемента массива states из OpenSky (extended=1). nil, если нет координат
+ (CRAircraft *)aircraftFromState:(NSArray *)s;
- (void)updateFrom:(CRAircraft *)other;
- (NSString *)categoryName;
- (NSString *)title;
- (NSString *)subtitle;
@end
