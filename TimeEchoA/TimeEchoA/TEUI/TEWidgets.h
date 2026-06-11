#import <UIKit/UIKit.h>
#import "TEModels.h"

typedef NS_ENUM(NSInteger, TEButtonLook) {
    TEButtonLookSolid = 0,
    TEButtonLookOutline,
    TEButtonLookGhost
};

@interface TEActionButton : UIControl
@property (nonatomic, copy) void (^tap)(void);
- (instancetype)initWithTitle:(NSString *)title symbol:(NSString *)symbol look:(TEButtonLook)look tint:(UIColor *)tint;
@end

@interface TEPageHeader : UIView
- (instancetype)initWithTitle:(NSString *)title subtitle:(NSString *)subtitle back:(void (^)(void))back;
@end

@interface TETapSurface : UIView
@property (nonatomic, copy) void (^tap)(void);
@end

@interface TELevelCell : UIControl
@property (nonatomic, copy) void (^tap)(void);
- (instancetype)initWithLevelId:(NSInteger)levelId title:(NSString *)title unlocked:(BOOL)unlocked rank:(NSString *)rank;
@end

@interface TEClockDial : UIView
- (void)updateFraction:(CGFloat)fraction seconds:(CGFloat)seconds;
@end

@interface TEStatPill : UIView
- (instancetype)initWithSymbol:(NSString *)symbol tint:(UIColor *)tint;
- (void)setValueText:(NSString *)text;
@end

@interface TEGoalMeter : UIView
- (void)setCaption:(NSString *)caption done:(NSInteger)done total:(NSInteger)total;
@end

@interface TEStickView : UIView
@property (nonatomic, copy) void (^steer)(CGFloat x, CGFloat y);
@end

@interface TEToast : NSObject
+ (void)show:(NSString *)message symbol:(NSString *)symbol tint:(UIColor *)tint;
@end

@interface TEChoice : NSObject
@property (nonatomic, copy) NSString *title;
@property (nonatomic, copy) NSString *symbol;
@property (nonatomic) TEButtonLook look;
@property (nonatomic, strong) UIColor *tint;
@property (nonatomic, copy) void (^action)(void);
+ (instancetype)title:(NSString *)title symbol:(NSString *)symbol look:(TEButtonLook)look tint:(UIColor *)tint action:(void (^)(void))action;
@end

@interface TEModalSheet : UIView
- (instancetype)initWithTitle:(NSString *)title body:(NSString *)body choices:(NSArray<TEChoice *> *)choices symbol:(NSString *)symbol;
- (void)present;
- (void)presentInView:(UIView *)view;
@end

@interface TEVictoryOverlay : UIView
@property (nonatomic, copy) void (^replay)(void);
@property (nonatomic, copy) void (^next)(void);
@property (nonatomic, copy) void (^leave)(void);
- (instancetype)initWithReport:(TEClearReport *)report hasNext:(BOOL)hasNext;
- (void)showOver:(UIViewController *)controller;
@end

void TEHapticTick(void);
void TEHapticWarn(void);
void TEHapticWin(void);
