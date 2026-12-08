#import <Foundation/Foundation.h>
#import "DemoDeviceQRCode.h"
#include "ScanQRBitmap.h"
#include <assert.h>
#include <stdlib.h>

int main(void) {
    @autoreleasepool {
        NSDictionary *identity = @{@"format": @1,
            @"host": @{@"modelId": @"a1b2c3", @"subModelId": @"d4", @"deviceName": @"Sample & 車+ #"},
            @"nearbyKeys": @{@"rootKey": @"synthetic-ignored"}};
        NSData *data = [NSJSONSerialization dataWithJSONObject:identity options:0 error:NULL];
        NSDictionary *host = OHCParseDemoHost(data);
        assert(host.count == 3);
        assert(!OHCParseDemoHost([@"{\"format\":true}" dataUsingEncoding:NSUTF8StringEncoding]));
        assert(!OHCParseDemoHost([@"{\"format\":1,\"host\":{}}" dataUsingEncoding:NSUTF8StringEncoding]));
        assert(!OHCParseDemoHost([NSMutableData dataWithLength:4097]));
        const uint8_t address[] = {0x02, 0x11, 0x22, 0x33, 0x44, 0x55};
        NSString *payload = OHCDemoDevicePayload(host, address, @"000042");
        NSURLComponents *url = [NSURLComponents componentsWithString:payload];
        assert([url.scheme isEqualToString:@"openhc"] && [url.host isEqualToString:@"device"]);
        NSMutableDictionary *query = [NSMutableDictionary new];
        for (NSURLQueryItem *item in url.queryItems) query[item.name] = item.value;
        assert(([query isEqualToDictionary:@{@"modelId":@"A1B2C3", @"subModelId":@"D4",
            @"deviceName":@"Sample & 車+ #", @"bdAddr":@"02:11:22:33:44:55", @"pin":@"000042"}]));
        assert([payload containsString:@"%2B"]);
        NSData *utf8 = [payload dataUsingEncoding:NSUTF8StringEncoding];
        OHCScanQRBitmap qr;
        assert(OHCScanQRCreate(utf8.bytes, utf8.length, 5, &qr));
        assert(qr.edge == (size_t)(qr.modules + 8) * 5);
        free(qr.pixels);
    }
    return 0;
}
