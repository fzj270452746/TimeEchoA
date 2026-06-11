#import <UIKit/UIKit.h>

@interface TEShellController : UINavigationController
- (void)showChapters;
- (void)showTrials;
- (void)showDaily;
- (void)showLab;
- (void)showVault;
- (void)showSettings;
- (void)playLevelId:(NSInteger)levelId advancing:(BOOL)advancing;
@end
