#import <UIKit/UIKit.h>

@interface TEStyle : NSObject
+ (UIColor *)hex:(NSUInteger)value;
+ (UIColor *)hex:(NSUInteger)value alpha:(CGFloat)alpha;
+ (UIFont *)font:(CGFloat)size weight:(UIFontWeight)weight;
+ (UIFont *)monoFont:(CGFloat)size weight:(UIFontWeight)weight;
+ (UIColor *)rankColor:(NSString *)rank;
+ (UIColor *)voidTop;
+ (UIColor *)voidLow;
+ (UIColor *)plumTop;
+ (UIColor *)plumLow;
+ (UIColor *)wall;
+ (UIColor *)wallEdge;
+ (UIColor *)grid;
+ (UIColor *)pilot;
+ (UIColor *)pilotCore;
+ (UIColor *)echo;
+ (UIColor *)violet;
+ (UIColor *)azure;
+ (UIColor *)mint;
+ (UIColor *)amber;
+ (UIColor *)danger;
+ (UIColor *)goal;
+ (UIColor *)textHigh;
+ (UIColor *)textMid;
+ (UIColor *)textLow;
@end

@interface TEBackdropView : UIView
- (instancetype)initWithTop:(UIColor *)top bottom:(UIColor *)bottom NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithFrame:(CGRect)frame NS_UNAVAILABLE;
- (instancetype)initWithCoder:(NSCoder *)coder NS_UNAVAILABLE;
@end
