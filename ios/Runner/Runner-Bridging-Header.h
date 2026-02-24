#import "GeneratedPluginRegistrant.h"
#import <CleverTapSDK/CleverTap.h>

// Tell the compiler that this private method exists
@interface CleverTap (PrivateExposed)
- (void)_asyncSwitchUser:(NSDictionary *)properties
          withCachedGuid:(NSString *)cachedGUID
         andCleverTapID:(NSString *)cleverTapID
              forAction:(NSString *)action;
@end
