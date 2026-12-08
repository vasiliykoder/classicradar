#import "CRAPIClient.h"
#import "CRAircraft.h"
#import <netinet/in.h>

NSString *const CRErrorDomain = @"ClassicRadar";

// Простейшая проверка доступности сети (SystemConfiguration)
static BOOL CRNetworkReachable(void) {
    struct sockaddr_in z; bzero(&z, sizeof(z)); z.sin_len = sizeof(z); z.sin_family = AF_INET;
    SCNetworkReachabilityRef r = SCNetworkReachabilityCreateWithAddress(NULL, (const struct sockaddr *)&z);
    if (!r) return YES;
    SCNetworkReachabilityFlags f = 0;
    BOOL ok = SCNetworkReachabilityGetFlags(r, &f);
    CFRelease(r);
    if (!ok) return YES;
    return (f & kSCNetworkReachabilityFlagsReachable) && !(f & kSCNetworkReachabilityFlagsConnectionRequired);
}

static NSError *CRErr(NSInteger code, NSString *msg) {
    return [NSError errorWithDomain:CRErrorDomain code:code userInfo:@{NSLocalizedDescriptionKey: msg}];
}

@implementation CRAPIClient

+ (void)fetchStatesInRegion:(MKCoordinateRegion)r completion:(void (^)(NSArray *, NSError *))done {
    if (!CRNetworkReachable()) { done(nil, CRErr(1, CRL(@"No internet connection."))); return; }

    NSString *url = @"https://opensky-network.org/api/states/all?extended=1";
    if (r.span.latitudeDelta < 120 && r.span.longitudeDelta < 300) {   // bounding box, чтобы не качать весь мир
        double lamin = MAX(-90, r.center.latitude - r.span.latitudeDelta / 2), lamax = MIN(90, r.center.latitude + r.span.latitudeDelta / 2);
        double lomin = MAX(-180, r.center.longitude - r.span.longitudeDelta / 2), lomax = MIN(180, r.center.longitude + r.span.longitudeDelta / 2);
        url = [url stringByAppendingFormat:@"&lamin=%.3f&lomin=%.3f&lamax=%.3f&lomax=%.3f", lamin, lomin, lamax, lomax];
    }
    NSMutableURLRequest *req = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:url] cachePolicy:NSURLRequestReloadIgnoringLocalCacheData timeoutInterval:15];

    void (^handler)(NSData *, NSURLResponse *, NSError *) = ^(NSData *data, NSURLResponse *resp, NSError *err) {
        NSError *outErr = nil; NSMutableArray *list = nil;
        NSInteger status = [resp isKindOfClass:[NSHTTPURLResponse class]] ? [(NSHTTPURLResponse *)resp statusCode] : 0;
        if (err) outErr = CRErr(2, CRL(@"Could not reach OpenSky Network. Check your connection."));
        else if (status == 429) outErr = CRErr(3, CRL(@"OpenSky rate limit reached. Try again in a minute."));
        else if (status >= 400) outErr = CRErr(4, [NSString stringWithFormat:CRL(@"Server error (HTTP %d)."), (int)status]);
        else {
            id json = data ? [NSJSONSerialization JSONObjectWithData:data options:0 error:NULL] : nil;
            id states = [json isKindOfClass:[NSDictionary class]] ? json[@"states"] : nil;
            if ([states isKindOfClass:[NSArray class]]) {
                list = [NSMutableArray array];
                for (NSArray *s in states) { CRAircraft *a = [CRAircraft aircraftFromState:s]; if (a) [list addObject:a]; }
            } else if ([json isKindOfClass:[NSDictionary class]]) {
                list = [NSMutableArray array];   // states = null — самолётов в области нет
            } else outErr = CRErr(5, CRL(@"Unexpected server response."));
        }
        dispatch_async(dispatch_get_main_queue(), ^{ done(outErr ? nil : list, outErr); });
    };

    if (NSClassFromString(@"NSURLSession")) {
        [[[NSURLSession sharedSession] dataTaskWithRequest:req completionHandler:handler] resume];
    } else {
        // iOS 6: NSURLConnection
        [NSURLConnection sendAsynchronousRequest:req queue:[[NSOperationQueue alloc] init] completionHandler:^(NSURLResponse *rs, NSData *d, NSError *e) { handler(d, rs, e); }];
    }
}
@end
