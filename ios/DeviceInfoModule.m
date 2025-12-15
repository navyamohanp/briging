// ios/Bridging/DeviceInfoModule.m
#import "DeviceInfoModule.h"
#import <UIKit/UIKit.h>
#include <sys/utsname.h>

@implementation DeviceInfoModule

RCT_EXPORT_MODULE(DeviceInfo);

+ (BOOL)requiresMainQueueSetup {
  return YES;
}

RCT_REMAP_METHOD(getDeviceName,
                 resolver:(RCTPromiseResolveBlock)resolve
                 rejecter:(RCTPromiseRejectBlock)reject)
{
  @try {
    struct utsname systemInfo;
    uname(&systemInfo);

    NSString *model = [NSString stringWithCString:systemInfo.machine encoding:NSUTF8StringEncoding];
    NSString *deviceName = [UIDevice currentDevice].name;
    NSString *combinedName = [NSString stringWithFormat:@"%@ (%@)", deviceName, model];

    resolve(combinedName);
  } @catch (NSException *exception) {
    NSError *error = [NSError errorWithDomain:@"DeviceInfoModule"
                                         code:0
                                     userInfo:@{NSLocalizedDescriptionKey: exception.reason}];
    reject(@"error_device", exception.reason, error);
  }
}

@end
