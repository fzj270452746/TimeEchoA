#import <UIKit/UIKit.h>
#import "TEModels.h"

@interface TEPlayViewController : UIViewController
@property (nonatomic, copy) void (^exit)(void);
@property (nonatomic, copy) void (^advance)(NSInteger nextLevelId);
- (instancetype)initWithLevel:(TELevelSpec *)level NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil NS_UNAVAILABLE;
- (instancetype)initWithCoder:(NSCoder *)coder NS_UNAVAILABLE;
@end
