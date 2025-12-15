// ios/Bridging/BatteryModule.m
#import "BatteryModule.h"
#import <UIKit/UIKit.h>

@implementation BatteryModule

RCT_EXPORT_MODULE(BatteryModule);

+ (BOOL)requiresMainQueueSetup
{
  return YES;
}

RCT_REMAP_METHOD(getBatteryLevel,
                 resolver:(RCTPromiseResolveBlock)resolve
                 rejecter:(RCTPromiseRejectBlock)reject)
{
  @try {
#if TARGET_OS_SIMULATOR
    // 💡 Running on simulator — return fake battery value for testing
    NSLog(@"[BatteryModule] Simulator detected — returning mock battery value");
    resolve(@(83)); // mock 83%
#else
    UIDevice *device = [UIDevice currentDevice];
    BOOL wasMonitoring = device.isBatteryMonitoringEnabled;
    device.batteryMonitoringEnabled = YES;

    float level = device.batteryLevel; // value between 0.0 and 1.0
    device.batteryMonitoringEnabled = wasMonitoring;

    if (level < 0) {
      resolve(@(-1)); // unknown (shouldn’t happen on device)
    } else {
      NSNumber *percent = @(roundf(level * 100.0f));
      resolve(percent);
    }
#endif
  } @catch (NSException *exception) {
    NSError *error = [NSError errorWithDomain:@"BatteryModule"
                                         code:0
                                     userInfo:@{NSLocalizedDescriptionKey: exception.reason}];
    reject(@"error_battery", exception.reason, error);
  }
}

@end
