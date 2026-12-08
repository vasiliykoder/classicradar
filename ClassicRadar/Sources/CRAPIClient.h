#import <MapKit/MapKit.h>
extern NSString *const CRErrorDomain;
// Сетевой слой: NSURLSession (iOS 7+), иначе NSURLConnection
@interface CRAPIClient : NSObject
+ (void)fetchStatesInRegion:(MKCoordinateRegion)region completion:(void (^)(NSArray *aircraft, NSError *error))completion;
@end
