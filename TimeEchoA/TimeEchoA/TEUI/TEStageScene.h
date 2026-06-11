#import <SpriteKit/SpriteKit.h>
#import "TETimeEngine.h"

@interface TEStageScene : SKScene
- (instancetype)initWithEngine:(TETimeEngine *)engine size:(CGSize)size;
- (void)refresh;
@end
