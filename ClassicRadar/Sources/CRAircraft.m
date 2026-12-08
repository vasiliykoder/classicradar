#import "CRAircraft.h"

static id CRVal(NSArray *a, NSUInteger i) {
    if (i >= a.count) return nil;
    id v = a[i];
    return (v == [NSNull null]) ? nil : v;
}

@implementation CRAircraft

+ (CRAircraft *)aircraftFromState:(NSArray *)s {
    if (![s isKindOfClass:[NSArray class]]) return nil;
    NSNumber *lon = CRVal(s, 5), *lat = CRVal(s, 6);
    if (!lon || !lat) return nil;
    CRAircraft *a = [[CRAircraft alloc] init];
    a.icao24 = CRVal(s, 0) ?: @"";
    NSString *cs = [CRVal(s, 1) stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
    a.callsign = cs.length ? cs : nil;
    a.country = CRVal(s, 2);
    a.coordinate = CLLocationCoordinate2DMake([lat doubleValue], [lon doubleValue]);
    NSNumber *alt = CRVal(s, 7) ?: CRVal(s, 13);          // барометрическая, иначе геометрическая
    a.altitude = [alt doubleValue];
    a.velocity = [CRVal(s, 9) doubleValue];
    a.heading = [CRVal(s, 10) doubleValue];
    a.onGround = [CRVal(s, 8) boolValue];
    a.category = [CRVal(s, 17) integerValue];
    return a;
}

- (void)updateFrom:(CRAircraft *)o {
    self.callsign = o.callsign; self.country = o.country;
    self.altitude = o.altitude; self.velocity = o.velocity; self.heading = o.heading;
    self.onGround = o.onGround; self.category = o.category;
    self.coordinate = o.coordinate;
}

- (NSString *)categoryName {
    switch (self.category) {
        case 2: return CRL(@"Light");
        case 3: return CRL(@"Small");
        case 4: return CRL(@"Large");
        case 5: return CRL(@"High vortex large");
        case 6: return CRL(@"Heavy");
        case 7: return CRL(@"High performance");
        case 8: return CRL(@"Rotorcraft");
        case 9: return CRL(@"Glider");
        case 10: return CRL(@"Lighter-than-air");
        case 11: return CRL(@"Parachutist");
        case 12: return CRL(@"Ultralight");
        case 14: return CRL(@"UAV");
        case 15: return CRL(@"Spacecraft");
        default: return CRL(@"Unknown type");
    }
}

- (NSString *)title { return self.callsign ?: [self.icao24 uppercaseString]; }

- (NSString *)subtitle {
    return [NSString stringWithFormat:CRL(@"Alt %.0f m · %.0f km/h · %@"), self.altitude, self.velocity * 3.6, [self categoryName]];
}
@end
