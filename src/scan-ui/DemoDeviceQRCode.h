#import <Foundation/Foundation.h>
#include <stdint.h>

NSDictionary<NSString *, NSString *> *OHCParseDemoHost(NSData *data);
NSString *OHCDemoDevicePayload(NSDictionary<NSString *, NSString *> *host, const uint8_t address[6], NSString *pin);
