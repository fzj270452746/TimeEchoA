#import "TEStyle.h"

@implementation TEStyle

+ (UIColor *)hex:(NSUInteger)value {
    return [self hex:value alpha:1.0];
}

+ (UIColor *)hex:(NSUInteger)value alpha:(CGFloat)alpha {
    return [UIColor colorWithRed:((value >> 16) & 0xFF) / 255.0
                           green:((value >> 8) & 0xFF) / 255.0
                            blue:(value & 0xFF) / 255.0
                           alpha:alpha];
}

+ (UIFont *)font:(CGFloat)size weight:(UIFontWeight)weight {
    UIFont *base = [UIFont systemFontOfSize:size weight:weight];
    UIFontDescriptor *descriptor = [base.fontDescriptor fontDescriptorWithDesign:UIFontDescriptorSystemDesignRounded];
    return descriptor ? [UIFont fontWithDescriptor:descriptor size:size] : base;
}

+ (UIFont *)monoFont:(CGFloat)size weight:(UIFontWeight)weight {
    return [UIFont monospacedDigitSystemFontOfSize:size weight:weight];
}

+ (UIColor *)rankColor:(NSString *)rank {
    if ([rank isEqualToString:@"SSS"] || [rank isEqualToString:@"SS"]) return [self goal];
    if ([rank isEqualToString:@"S"]) return [self violet];
    if ([rank isEqualToString:@"A"]) return [self azure];
    if ([rank isEqualToString:@"B"]) return [self mint];
    return [self textMid];
}

+ (UIColor *)voidTop { return [self hex:0x0B0A1F]; }
+ (UIColor *)voidLow { return [self hex:0x05040D]; }
+ (UIColor *)plumTop { return [self hex:0x241043]; }
+ (UIColor *)plumLow { return [self hex:0x0A0716]; }
+ (UIColor *)wall { return [self hex:0x2A2C46]; }
+ (UIColor *)wallEdge { return [self hex:0x4A4E78]; }
+ (UIColor *)grid { return [self hex:0x1E2142]; }
+ (UIColor *)pilot { return [self hex:0xF4F6FF]; }
+ (UIColor *)pilotCore { return [self hex:0x8FE3FF]; }
+ (UIColor *)echo { return [self hex:0x59A8FF]; }
+ (UIColor *)violet { return [self hex:0x9D6BFF]; }
+ (UIColor *)azure { return [self hex:0x4FC3FF]; }
+ (UIColor *)mint { return [self hex:0x57F2C0]; }
+ (UIColor *)amber { return [self hex:0xFFB155]; }
+ (UIColor *)danger { return [self hex:0xFF5A6E]; }
+ (UIColor *)goal { return [self hex:0xFFE15A]; }
+ (UIColor *)textHigh { return [self hex:0xF2F3FF]; }
+ (UIColor *)textMid { return [self hex:0xAEB2D8]; }
+ (UIColor *)textLow { return [self hex:0x6E7196]; }

@end

@implementation TEBackdropView {
    UIColor *_top;
    UIColor *_bottom;
}

+ (Class)layerClass {
    return [CAGradientLayer class];
}

- (instancetype)initWithTop:(UIColor *)top bottom:(UIColor *)bottom {
    self = [super initWithFrame:CGRectZero];
    if (self) {
        _top = top;
        _bottom = bottom;
        self.userInteractionEnabled = NO;
        CAGradientLayer *layer = (CAGradientLayer *)self.layer;
        layer.colors = @[(__bridge id)_top.CGColor, (__bridge id)_bottom.CGColor];
        layer.startPoint = CGPointMake(0.5, 0.0);
        layer.endPoint = CGPointMake(0.5, 1.0);
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CAGradientLayer *layer = (CAGradientLayer *)self.layer;
    layer.colors = @[(__bridge id)_top.CGColor, (__bridge id)_bottom.CGColor];
}

@end
