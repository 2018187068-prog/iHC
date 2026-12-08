#import "DemoDeviceQRCode.h"
#import <CoreFoundation/CoreFoundation.h>

NSDictionary<NSString *, NSString *> *OHCParseDemoHost(NSData *data) {
    if (!data.length || data.length > 4096) return nil;
    id root = [NSJSONSerialization JSONObjectWithData:data options:0 error:NULL];
    if (![root isKindOfClass:NSDictionary.class]) return nil;
    id version = root[@"format"];
    if (![version isKindOfClass:NSNumber.class] || CFGetTypeID((__bridge CFTypeRef)version) == CFBooleanGetTypeID() ||
        ![version isEqualToNumber:@1]) return nil;
    id host = root[@"host"];
    if (![host isKindOfClass:NSDictionary.class]) return nil;
    NSString *model = host[@"modelId"];
    NSString *subModel = host[@"subModelId"];
    NSString *name = host[@"deviceName"];
    if (![model isKindOfClass:NSString.class] || model.length != 6 ||
        ![subModel isKindOfClass:NSString.class] || subModel.length != 2 ||
        ![name isKindOfClass:NSString.class] || [name lengthOfBytesUsingEncoding:NSUTF8StringEncoding] > 256 ||
        ![name stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet].length ||
        [name rangeOfCharacterFromSet:NSCharacterSet.controlCharacterSet].location != NSNotFound) return nil;
    NSCharacterSet *nonHex = [NSCharacterSet characterSetWithCharactersInString:@"0123456789abcdefABCDEF"].invertedSet;
    if ([model rangeOfCharacterFromSet:nonHex].location != NSNotFound ||
        [subModel rangeOfCharacterFromSet:nonHex].location != NSNotFound) return nil;
    return @{@"modelId": model.uppercaseString, @"subModelId": subModel.uppercaseString, @"deviceName": name};
}

NSString *OHCDemoDevicePayload(NSDictionary<NSString *, NSString *> *host, const uint8_t address[6], NSString *pin) {
    NSString *addressText = [NSString stringWithFormat:@"%02X:%02X:%02X:%02X:%02X:%02X",
        (unsigned)address[0], (unsigned)address[1], (unsigned)address[2],
        (unsigned)address[3], (unsigned)address[4], (unsigned)address[5]];
    NSURLComponents *url = [NSURLComponents new];
    url.scheme = @"openhc";
    url.host = @"device";
    url.queryItems = @[
        [NSURLQueryItem queryItemWithName:@"modelId" value:host[@"modelId"]],
        [NSURLQueryItem queryItemWithName:@"subModelId" value:host[@"subModelId"]],
        [NSURLQueryItem queryItemWithName:@"deviceName" value:host[@"deviceName"]],
        [NSURLQueryItem queryItemWithName:@"bdAddr" value:addressText],
        [NSURLQueryItem queryItemWithName:@"pin" value:pin],
    ];
    url.percentEncodedQuery = [url.percentEncodedQuery stringByReplacingOccurrencesOfString:@"+" withString:@"%2B"];
    return url.string;
}
