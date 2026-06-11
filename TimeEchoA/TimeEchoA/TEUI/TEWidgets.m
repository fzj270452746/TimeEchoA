#import "TEWidgets.h"
#import "TEStyle.h"
#import "TEStores.h"

void TEHapticTick(void) {
    if (![TEPreferences hapticsEnabled]) return;
    UIImpactFeedbackGenerator *gen = [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleLight];
    [gen impactOccurred];
}

void TEHapticWarn(void) {
    if (![TEPreferences hapticsEnabled]) return;
    UINotificationFeedbackGenerator *gen = [UINotificationFeedbackGenerator new];
    [gen notificationOccurred:UINotificationFeedbackTypeWarning];
}

void TEHapticWin(void) {
    if (![TEPreferences hapticsEnabled]) return;
    UINotificationFeedbackGenerator *gen = [UINotificationFeedbackGenerator new];
    [gen notificationOccurred:UINotificationFeedbackTypeSuccess];
}

static UIWindow *TECurrentWindow(void) {
    for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
        if (![scene isKindOfClass:UIWindowScene.class]) continue;
        for (UIWindow *window in ((UIWindowScene *)scene).windows) {
            if (window.isKeyWindow) return window;
        }
    }
    for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
        if (![scene isKindOfClass:UIWindowScene.class]) continue;
        UIWindow *window = ((UIWindowScene *)scene).windows.firstObject;
        if (window) return window;
    }
    return nil;
}

@implementation TEActionButton {
    UILabel *_label;
    UIImageView *_icon;
    UIColor *_tint;
    TEButtonLook _look;
}

- (instancetype)initWithTitle:(NSString *)title symbol:(NSString *)symbol look:(TEButtonLook)look tint:(UIColor *)tint {
    self = [super initWithFrame:CGRectZero];
    if (self) {
        _tint = tint ?: [TEStyle violet];
        _look = look;
        self.layer.cornerRadius = 8;
        self.layer.borderWidth = look == TEButtonLookGhost ? 0 : 1;
        self.clipsToBounds = YES;

        _icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:symbol ?: @"circle"]];
        _icon.contentMode = UIViewContentModeScaleAspectFit;
        _icon.translatesAutoresizingMaskIntoConstraints = NO;
        _label = [UILabel new];
        _label.text = title;
        _label.font = [TEStyle font:16 weight:UIFontWeightBold];
        _label.adjustsFontSizeToFitWidth = YES;
        _label.minimumScaleFactor = 0.78;
        _label.textAlignment = NSTextAlignmentCenter;
        _label.translatesAutoresizingMaskIntoConstraints = NO;

        UIStackView *row = [[UIStackView alloc] initWithArrangedSubviews:@[_icon, _label]];
        row.axis = UILayoutConstraintAxisHorizontal;
        row.alignment = UIStackViewAlignmentCenter;
        row.spacing = 10;
        row.userInteractionEnabled = NO;
        _icon.userInteractionEnabled = NO;
        _label.userInteractionEnabled = NO;
        row.translatesAutoresizingMaskIntoConstraints = NO;
        [self addSubview:row];
        [_icon.widthAnchor constraintEqualToConstant:20].active = YES;
        [_icon.heightAnchor constraintEqualToConstant:20].active = YES;
        [NSLayoutConstraint activateConstraints:@[
            [row.leadingAnchor constraintGreaterThanOrEqualToAnchor:self.leadingAnchor constant:16],
            [row.trailingAnchor constraintLessThanOrEqualToAnchor:self.trailingAnchor constant:-16],
            [row.centerXAnchor constraintEqualToAnchor:self.centerXAnchor],
            [row.centerYAnchor constraintEqualToAnchor:self.centerYAnchor]
        ]];
        [self addTarget:self action:@selector(fire) forControlEvents:UIControlEventTouchUpInside];
        [self addTarget:self action:@selector(down) forControlEvents:UIControlEventTouchDown];
        [self addTarget:self action:@selector(up) forControlEvents:UIControlEventTouchUpOutside | UIControlEventTouchCancel | UIControlEventTouchUpInside];
        [self redraw];
    }
    return self;
}

- (UIView *)hitTest:(CGPoint)point withEvent:(UIEvent *)event {
    UIView *hit = [super hitTest:point withEvent:event];
    if (hit && hit != self && [hit isDescendantOfView:self]) return self;
    return hit;
}

- (void)redraw {
    UIColor *bg = [UIColor clearColor];
    UIColor *fg = _tint;
    if (_look == TEButtonLookSolid) {
        bg = [_tint colorWithAlphaComponent:0.22];
        fg = [TEStyle textHigh];
    } else if (_look == TEButtonLookOutline) {
        bg = [[TEStyle hex:0x16152E] colorWithAlphaComponent:0.72];
    }
    self.backgroundColor = bg;
    self.layer.borderColor = [_tint colorWithAlphaComponent:_look == TEButtonLookSolid ? 0.9 : 0.55].CGColor;
    _label.textColor = fg;
    _icon.tintColor = _tint;
}

- (void)fire {
    TEHapticTick();
    if (self.tap) self.tap();
}

- (void)down {
    [UIView animateWithDuration:0.1 animations:^{
        self.transform = CGAffineTransformMakeScale(0.96, 0.96);
    }];
}

- (void)up {
    [UIView animateWithDuration:0.14 animations:^{
        self.transform = CGAffineTransformIdentity;
    }];
}

@end

@implementation TEPageHeader

- (instancetype)initWithTitle:(NSString *)title subtitle:(NSString *)subtitle back:(void (^)(void))back {
    self = [super initWithFrame:CGRectZero];
    if (self) {
        TETapSurface *chevron = [TETapSurface new];
        chevron.tap = back;
        chevron.translatesAutoresizingMaskIntoConstraints = NO;
        UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"chevron.left"]];
        icon.tintColor = [TEStyle textMid];
        icon.translatesAutoresizingMaskIntoConstraints = NO;
        [chevron addSubview:icon];
        [self addSubview:chevron];

        UILabel *titleLabel = [UILabel new];
        titleLabel.text = title;
        titleLabel.font = [TEStyle font:30 weight:UIFontWeightHeavy];
        titleLabel.textColor = [TEStyle textHigh];
        UILabel *subLabel = [UILabel new];
        subLabel.text = subtitle;
        subLabel.font = [TEStyle font:14 weight:UIFontWeightMedium];
        subLabel.textColor = [TEStyle textLow];
        UIStackView *copy = [[UIStackView alloc] initWithArrangedSubviews:@[titleLabel, subLabel]];
        copy.axis = UILayoutConstraintAxisVertical;
        copy.spacing = 2;
        copy.translatesAutoresizingMaskIntoConstraints = NO;
        [self addSubview:copy];

        [NSLayoutConstraint activateConstraints:@[
            [chevron.topAnchor constraintEqualToAnchor:self.topAnchor],
            [chevron.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:-6],
            [chevron.widthAnchor constraintEqualToConstant:36],
            [chevron.heightAnchor constraintEqualToConstant:36],
            [icon.centerXAnchor constraintEqualToAnchor:chevron.centerXAnchor],
            [icon.centerYAnchor constraintEqualToAnchor:chevron.centerYAnchor],
            [copy.topAnchor constraintEqualToAnchor:chevron.bottomAnchor constant:8],
            [copy.leadingAnchor constraintEqualToAnchor:self.leadingAnchor],
            [copy.trailingAnchor constraintEqualToAnchor:self.trailingAnchor],
            [self.bottomAnchor constraintEqualToAnchor:copy.bottomAnchor]
        ]];
    }
    return self;
}

@end

@implementation TETapSurface

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(fire)]];
    }
    return self;
}

- (void)fire {
    TEHapticTick();
    if (self.tap) self.tap();
}

@end

@implementation TELevelCell {
    BOOL _unlocked;
}

- (instancetype)initWithLevelId:(NSInteger)levelId title:(NSString *)title unlocked:(BOOL)unlocked rank:(NSString *)rank {
    self = [super initWithFrame:CGRectZero];
    if (self) {
        _unlocked = unlocked;
        self.backgroundColor = unlocked ? [[TEStyle hex:0x1B1A38] colorWithAlphaComponent:0.85] : [[TEStyle hex:0x121224] colorWithAlphaComponent:0.62];
        self.layer.cornerRadius = 8;
        self.layer.borderWidth = 1;
        self.layer.borderColor = [(unlocked ? [TEStyle violet] : [TEStyle grid]) colorWithAlphaComponent:0.5].CGColor;

        UILabel *idLabel = [UILabel new];
        idLabel.text = unlocked ? [NSString stringWithFormat:@"%ld", (long)levelId] : @"";
        idLabel.font = [TEStyle monoFont:24 weight:UIFontWeightHeavy];
        idLabel.textColor = unlocked ? [TEStyle textHigh] : [TEStyle textLow];
        idLabel.textAlignment = NSTextAlignmentCenter;
        idLabel.translatesAutoresizingMaskIntoConstraints = NO;

        UILabel *name = [UILabel new];
        name.text = unlocked ? title : @"Locked";
        name.font = [TEStyle font:11 weight:UIFontWeightMedium];
        name.textColor = [TEStyle textLow];
        name.textAlignment = NSTextAlignmentCenter;
        name.adjustsFontSizeToFitWidth = YES;
        name.minimumScaleFactor = 0.75;
        name.translatesAutoresizingMaskIntoConstraints = NO;
        [self addSubview:idLabel];
        [self addSubview:name];

        if (!unlocked) {
            UIImageView *lock = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"lock.fill"]];
            lock.tintColor = [TEStyle textLow];
            lock.translatesAutoresizingMaskIntoConstraints = NO;
            [self addSubview:lock];
            [NSLayoutConstraint activateConstraints:@[
                [lock.centerXAnchor constraintEqualToAnchor:self.centerXAnchor],
                [lock.centerYAnchor constraintEqualToAnchor:self.centerYAnchor constant:-6]
            ]];
        }
        if (rank.length) {
            UILabel *badge = [UILabel new];
            badge.text = rank;
            badge.font = [TEStyle font:13 weight:UIFontWeightBlack];
            badge.textColor = [TEStyle rankColor:rank];
            badge.translatesAutoresizingMaskIntoConstraints = NO;
            [self addSubview:badge];
            [NSLayoutConstraint activateConstraints:@[
                [badge.topAnchor constraintEqualToAnchor:self.topAnchor constant:8],
                [badge.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-10]
            ]];
        }
        [NSLayoutConstraint activateConstraints:@[
            [idLabel.centerXAnchor constraintEqualToAnchor:self.centerXAnchor],
            [idLabel.centerYAnchor constraintEqualToAnchor:self.centerYAnchor constant:-6],
            [name.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:8],
            [name.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-8],
            [name.bottomAnchor constraintEqualToAnchor:self.bottomAnchor constant:-9]
        ]];
        [self addTarget:self action:@selector(fire) forControlEvents:UIControlEventTouchUpInside];
        [self addTarget:self action:@selector(down) forControlEvents:UIControlEventTouchDown];
        [self addTarget:self action:@selector(up) forControlEvents:UIControlEventTouchUpInside | UIControlEventTouchUpOutside | UIControlEventTouchCancel];
    }
    return self;
}

- (void)fire {
    if (self.tap) self.tap();
}

- (void)down {
    [UIView animateWithDuration:0.1 animations:^{
        self.transform = CGAffineTransformMakeScale(0.93, 0.93);
    }];
}

- (void)up {
    [UIView animateWithDuration:0.16 animations:^{
        self.transform = CGAffineTransformIdentity;
    }];
}

@end

@implementation TEClockDial {
    CAShapeLayer *_track;
    CAShapeLayer *_fill;
    UILabel *_label;
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        _track = [CAShapeLayer layer];
        _fill = [CAShapeLayer layer];
        for (CAShapeLayer *layer in @[_track, _fill]) {
            layer.fillColor = UIColor.clearColor.CGColor;
            layer.lineWidth = 5;
            layer.lineCap = kCALineCapRound;
            [self.layer addSublayer:layer];
        }
        _track.strokeColor = [TEStyle hex:0x2A2A48].CGColor;
        _fill.strokeColor = [TEStyle azure].CGColor;
        _fill.strokeEnd = 0;
        _label = [UILabel new];
        _label.font = [TEStyle monoFont:20 weight:UIFontWeightHeavy];
        _label.textColor = [TEStyle textHigh];
        _label.textAlignment = NSTextAlignmentCenter;
        _label.translatesAutoresizingMaskIntoConstraints = NO;
        [self addSubview:_label];
        [NSLayoutConstraint activateConstraints:@[
            [_label.centerXAnchor constraintEqualToAnchor:self.centerXAnchor],
            [_label.centerYAnchor constraintEqualToAnchor:self.centerYAnchor]
        ]];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat radius = self.bounds.size.width / 2.0 - 4.0;
    UIBezierPath *path = [UIBezierPath bezierPathWithArcCenter:CGPointMake(CGRectGetMidX(self.bounds), CGRectGetMidY(self.bounds))
                                                        radius:radius
                                                    startAngle:-M_PI_2
                                                      endAngle:M_PI * 1.5
                                                     clockwise:YES];
    _track.path = path.CGPath;
    _fill.path = path.CGPath;
}

- (void)updateFraction:(CGFloat)fraction seconds:(CGFloat)seconds {
    [CATransaction begin];
    [CATransaction setDisableActions:YES];
    _fill.strokeEnd = MAX(0, 1 - fraction);
    _fill.strokeColor = (seconds < 5 ? [TEStyle danger] : [TEStyle azure]).CGColor;
    [CATransaction commit];
    _label.text = [NSString stringWithFormat:@"%ld", (long)MAX(0, (NSInteger)llround(seconds))];
}

@end

@implementation TEStatPill {
    UILabel *_value;
}

- (instancetype)initWithSymbol:(NSString *)symbol tint:(UIColor *)tint {
    self = [super initWithFrame:CGRectZero];
    if (self) {
        self.backgroundColor = [[TEStyle hex:0x16152E] colorWithAlphaComponent:0.82];
        self.layer.cornerRadius = 8;
        UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:symbol]];
        icon.tintColor = tint;
        icon.contentMode = UIViewContentModeScaleAspectFit;
        icon.translatesAutoresizingMaskIntoConstraints = NO;
        _value = [UILabel new];
        _value.text = @"1";
        _value.font = [TEStyle monoFont:15 weight:UIFontWeightBold];
        _value.textColor = [TEStyle textHigh];
        _value.translatesAutoresizingMaskIntoConstraints = NO;
        [self addSubview:icon];
        [self addSubview:_value];
        [NSLayoutConstraint activateConstraints:@[
            [self.heightAnchor constraintEqualToConstant:30],
            [icon.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:11],
            [icon.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
            [icon.widthAnchor constraintEqualToConstant:15],
            [_value.leadingAnchor constraintEqualToAnchor:icon.trailingAnchor constant:6],
            [_value.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-12],
            [_value.centerYAnchor constraintEqualToAnchor:self.centerYAnchor]
        ]];
    }
    return self;
}

- (void)setValueText:(NSString *)text {
    _value.text = text;
    self.transform = CGAffineTransformMakeScale(1.25, 1.25);
    [UIView animateWithDuration:0.25 delay:0 usingSpringWithDamping:0.55 initialSpringVelocity:0.5 options:0 animations:^{
        self.transform = CGAffineTransformIdentity;
    } completion:nil];
}

@end

@implementation TEGoalMeter {
    UILabel *_label;
    UIStackView *_pips;
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        _label = [UILabel new];
        _label.font = [TEStyle font:13 weight:UIFontWeightSemibold];
        _label.textColor = [TEStyle textMid];
        _label.textAlignment = NSTextAlignmentCenter;
        _pips = [UIStackView new];
        _pips.axis = UILayoutConstraintAxisHorizontal;
        _pips.spacing = 5;
        _pips.alignment = UIStackViewAlignmentCenter;
        UIStackView *col = [[UIStackView alloc] initWithArrangedSubviews:@[_label, _pips]];
        col.axis = UILayoutConstraintAxisVertical;
        col.alignment = UIStackViewAlignmentCenter;
        col.spacing = 5;
        col.translatesAutoresizingMaskIntoConstraints = NO;
        [self addSubview:col];
        [NSLayoutConstraint activateConstraints:@[
            [col.topAnchor constraintEqualToAnchor:self.topAnchor],
            [col.bottomAnchor constraintEqualToAnchor:self.bottomAnchor],
            [col.centerXAnchor constraintEqualToAnchor:self.centerXAnchor]
        ]];
    }
    return self;
}

- (void)setCaption:(NSString *)caption done:(NSInteger)done total:(NSInteger)total {
    _label.text = caption;
    if (_pips.arrangedSubviews.count != (NSUInteger)total) {
        for (UIView *view in _pips.arrangedSubviews.copy) {
            [_pips removeArrangedSubview:view];
            [view removeFromSuperview];
        }
        for (NSInteger i = 0; i < total; i++) {
            UIView *dot = [UIView new];
            dot.layer.cornerRadius = 4;
            [dot.widthAnchor constraintEqualToConstant:8].active = YES;
            [dot.heightAnchor constraintEqualToConstant:8].active = YES;
            [_pips addArrangedSubview:dot];
        }
    }
    for (NSInteger i = 0; i < (NSInteger)_pips.arrangedSubviews.count; i++) {
        _pips.arrangedSubviews[(NSUInteger)i].backgroundColor = i < done ? [TEStyle mint] : [TEStyle hex:0x33324F];
    }
    _pips.hidden = total <= 1;
}

@end

@implementation TEStickView {
    CAShapeLayer *_ring;
    CAShapeLayer *_knob;
    BOOL _active;
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        _ring = [CAShapeLayer layer];
        _knob = [CAShapeLayer layer];
        _ring.fillColor = [[TEStyle violet] colorWithAlphaComponent:0.08].CGColor;
        _ring.strokeColor = [[TEStyle violet] colorWithAlphaComponent:0.45].CGColor;
        _ring.lineWidth = 1.5;
        _knob.fillColor = [[TEStyle violet] colorWithAlphaComponent:0.85].CGColor;
        _knob.strokeColor = [[UIColor whiteColor] colorWithAlphaComponent:0.4].CGColor;
        _knob.lineWidth = 1;
        [self.layer addSublayer:_ring];
        [self.layer addSublayer:_knob];
    }
    return self;
}

- (CGPoint)home {
    return CGPointMake(CGRectGetMidX(self.bounds), CGRectGetMidY(self.bounds));
}

- (void)layoutSubviews {
    [super layoutSubviews];
    [CATransaction begin];
    [CATransaction setDisableActions:YES];
    [self drawLayer:_ring at:self.home radius:56];
    if (!_active) [self drawLayer:_knob at:self.home radius:28];
    [CATransaction commit];
}

- (void)drawLayer:(CAShapeLayer *)layer at:(CGPoint)point radius:(CGFloat)radius {
    layer.path = [UIBezierPath bezierPathWithArcCenter:point radius:radius startAngle:0 endAngle:M_PI * 2 clockwise:YES].CGPath;
}

- (void)driveTo:(CGPoint)point {
    CGPoint home = self.home;
    CGFloat dx = point.x - home.x;
    CGFloat dy = point.y - home.y;
    CGFloat len = hypot(dx, dy);
    CGFloat base = 56;
    CGFloat clamped = MIN(len, base);
    if (len > 0.001) {
        dx = dx / len * clamped;
        dy = dy / len * clamped;
    }
    [CATransaction begin];
    [CATransaction setDisableActions:YES];
    [self drawLayer:_knob at:CGPointMake(home.x + dx, home.y + dy) radius:28];
    [CATransaction commit];
    if (self.steer) self.steer(len < 6 ? 0 : dx / base, len < 6 ? 0 : dy / base);
}

- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    _active = YES;
    _ring.strokeColor = [[TEStyle violet] colorWithAlphaComponent:0.8].CGColor;
    [self driveTo:[touches.anyObject locationInView:self]];
}

- (void)touchesMoved:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    if (!_active) return;
    [self driveTo:[touches.anyObject locationInView:self]];
}

- (void)touchesEnded:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    [self releaseStick];
}

- (void)touchesCancelled:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    [self releaseStick];
}

- (void)releaseStick {
    _active = NO;
    _ring.strokeColor = [[TEStyle violet] colorWithAlphaComponent:0.45].CGColor;
    if (self.steer) self.steer(0, 0);
    [self drawLayer:_knob at:self.home radius:28];
}

@end

@implementation TEToast

+ (void)show:(NSString *)message symbol:(NSString *)symbol tint:(UIColor *)tint {
    UIWindow *window = TECurrentWindow();
    if (!window) return;
    UIView *toast = [UIView new];
    toast.backgroundColor = [[TEStyle hex:0x121127] colorWithAlphaComponent:0.94];
    toast.layer.cornerRadius = 8;
    toast.layer.borderWidth = 1;
    toast.layer.borderColor = [tint ?: [TEStyle violet] colorWithAlphaComponent:0.6].CGColor;
    toast.translatesAutoresizingMaskIntoConstraints = NO;
    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:symbol ?: @"info.circle"]];
    icon.tintColor = tint ?: [TEStyle violet];
    icon.contentMode = UIViewContentModeScaleAspectFit;
    UILabel *label = [UILabel new];
    label.text = message;
    label.font = [TEStyle font:13 weight:UIFontWeightSemibold];
    label.textColor = [TEStyle textHigh];
    label.numberOfLines = 2;
    UIStackView *row = [[UIStackView alloc] initWithArrangedSubviews:@[icon, label]];
    row.axis = UILayoutConstraintAxisHorizontal;
    row.alignment = UIStackViewAlignmentCenter;
    row.spacing = 10;
    row.translatesAutoresizingMaskIntoConstraints = NO;
    [toast addSubview:row];
    [window addSubview:toast];
    [icon.widthAnchor constraintEqualToConstant:20].active = YES;
    [NSLayoutConstraint activateConstraints:@[
        [row.topAnchor constraintEqualToAnchor:toast.topAnchor constant:12],
        [row.bottomAnchor constraintEqualToAnchor:toast.bottomAnchor constant:-12],
        [row.leadingAnchor constraintEqualToAnchor:toast.leadingAnchor constant:14],
        [row.trailingAnchor constraintEqualToAnchor:toast.trailingAnchor constant:-14],
        [toast.leadingAnchor constraintGreaterThanOrEqualToAnchor:window.leadingAnchor constant:24],
        [toast.trailingAnchor constraintLessThanOrEqualToAnchor:window.trailingAnchor constant:-24],
        [toast.centerXAnchor constraintEqualToAnchor:window.centerXAnchor],
        [toast.topAnchor constraintEqualToAnchor:window.safeAreaLayoutGuide.topAnchor constant:18]
    ]];
    toast.alpha = 0;
    toast.transform = CGAffineTransformMakeTranslation(0, -12);
    [UIView animateWithDuration:0.22 animations:^{
        toast.alpha = 1;
        toast.transform = CGAffineTransformIdentity;
    } completion:^(BOOL finished) {
        [UIView animateWithDuration:0.22 delay:2.5 options:0 animations:^{
            toast.alpha = 0;
            toast.transform = CGAffineTransformMakeTranslation(0, -12);
        } completion:^(BOOL finished) {
            [toast removeFromSuperview];
        }];
    }];
}

@end

@implementation TEChoice

+ (instancetype)title:(NSString *)title symbol:(NSString *)symbol look:(TEButtonLook)look tint:(UIColor *)tint action:(void (^)(void))action {
    TEChoice *choice = [TEChoice new];
    choice.title = title;
    choice.symbol = symbol;
    choice.look = look;
    choice.tint = tint ?: [TEStyle violet];
    choice.action = action;
    return choice;
}

@end

@implementation TEModalSheet {
    UIView *_card;
    NSString *_titleText;
    NSString *_bodyText;
    NSArray<TEChoice *> *_choices;
    NSString *_symbol;
}

- (instancetype)initWithTitle:(NSString *)title body:(NSString *)body choices:(NSArray<TEChoice *> *)choices symbol:(NSString *)symbol {
    self = [super initWithFrame:CGRectZero];
    if (self) {
        _titleText = [title copy];
        _bodyText = [body copy];
        _choices = [choices copy];
        _symbol = [symbol copy];
    }
    return self;
}

- (void)present {
    UIWindow *window = TECurrentWindow();
    if (!window) return;
    [self presentInView:window];
}

- (void)presentInView:(UIView *)view {
    if (!view) return;
    self.frame = view.bounds;
    self.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [view addSubview:self];
    UIView *scrim = [[UIView alloc] initWithFrame:self.bounds];
    scrim.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    scrim.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.5];
    [self addSubview:scrim];
    _card = [UIView new];
    _card.backgroundColor = [[TEStyle hex:0x14132C] colorWithAlphaComponent:0.98];
    _card.layer.cornerRadius = 8;
    _card.layer.borderWidth = 1;
    _card.layer.borderColor = [[TEStyle violet] colorWithAlphaComponent:0.55].CGColor;
    _card.translatesAutoresizingMaskIntoConstraints = NO;
    [self addSubview:_card];

    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:_symbol ?: @"pause.fill"]];
    icon.tintColor = [TEStyle violet];
    icon.contentMode = UIViewContentModeScaleAspectFit;
    UILabel *title = [UILabel new];
    title.text = _titleText;
    title.font = [TEStyle font:26 weight:UIFontWeightHeavy];
    title.textColor = [TEStyle textHigh];
    title.textAlignment = NSTextAlignmentCenter;
    UILabel *body = [UILabel new];
    body.text = _bodyText;
    body.font = [TEStyle font:14 weight:UIFontWeightRegular];
    body.textColor = [TEStyle textMid];
    body.numberOfLines = 0;
    body.textAlignment = NSTextAlignmentCenter;
    UIStackView *buttons = [UIStackView new];
    buttons.axis = UILayoutConstraintAxisVertical;
    buttons.spacing = 10;
    for (TEChoice *choice in _choices) {
        TEActionButton *button = [[TEActionButton alloc] initWithTitle:choice.title symbol:choice.symbol look:choice.look tint:choice.tint];
        [button.heightAnchor constraintEqualToConstant:50].active = YES;
        __weak typeof(self) weakSelf = self;
        button.tap = ^{
            [weakSelf dismiss:^{
                if (choice.action) choice.action();
            }];
        };
        [buttons addArrangedSubview:button];
    }
    UIStackView *col = [[UIStackView alloc] initWithArrangedSubviews:@[icon, title, body, buttons]];
    col.axis = UILayoutConstraintAxisVertical;
    col.alignment = UIStackViewAlignmentFill;
    col.spacing = 16;
    col.translatesAutoresizingMaskIntoConstraints = NO;
    [icon.heightAnchor constraintEqualToConstant:28].active = YES;
    [_card addSubview:col];
    [NSLayoutConstraint activateConstraints:@[
        [_card.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
        [_card.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:32],
        [_card.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-32],
        [_card.widthAnchor constraintLessThanOrEqualToConstant:420],
        [col.topAnchor constraintEqualToAnchor:_card.topAnchor constant:26],
        [col.bottomAnchor constraintEqualToAnchor:_card.bottomAnchor constant:-24],
        [col.leadingAnchor constraintEqualToAnchor:_card.leadingAnchor constant:24],
        [col.trailingAnchor constraintEqualToAnchor:_card.trailingAnchor constant:-24]
    ]];
    _card.transform = CGAffineTransformMakeScale(0.86, 0.86);
    _card.alpha = 0;
    [UIView animateWithDuration:0.35 delay:0 usingSpringWithDamping:0.75 initialSpringVelocity:0.4 options:0 animations:^{
        self->_card.transform = CGAffineTransformIdentity;
        self->_card.alpha = 1;
    } completion:nil];
}

- (void)dismiss:(void (^)(void))then {
    [UIView animateWithDuration:0.22 animations:^{
        self.alpha = 0;
    } completion:^(BOOL finished) {
        [self removeFromSuperview];
        if (then) then();
    }];
}

@end

@implementation TEVictoryOverlay {
    TEClearReport *_report;
    BOOL _hasNext;
    UIView *_card;
    UILabel *_rankLabel;
}

- (instancetype)initWithReport:(TEClearReport *)report hasNext:(BOOL)hasNext {
    self = [super initWithFrame:CGRectZero];
    if (self) {
        _report = report;
        _hasNext = hasNext;
    }
    return self;
}

- (void)showOver:(UIViewController *)controller {
    self.frame = controller.view.bounds;
    self.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [controller.view addSubview:self];
    [self build];
}

- (void)build {
    UIView *scrim = [[UIView alloc] initWithFrame:self.bounds];
    scrim.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    scrim.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.55];
    [self addSubview:scrim];
    _card = [UIView new];
    _card.backgroundColor = [[TEStyle hex:0x14132C] colorWithAlphaComponent:0.97];
    _card.layer.cornerRadius = 8;
    _card.layer.borderWidth = 1;
    _card.layer.borderColor = [[TEStyle rankColor:_report.rank] colorWithAlphaComponent:0.65].CGColor;
    _card.translatesAutoresizingMaskIntoConstraints = NO;
    [self addSubview:_card];

    UILabel *header = [UILabel new];
    header.text = @"LOOP CLOSED";
    header.font = [TEStyle font:13 weight:UIFontWeightHeavy];
    header.textColor = [TEStyle textLow];
    header.textAlignment = NSTextAlignmentCenter;
    _rankLabel = [UILabel new];
    _rankLabel.text = [_report rank];
    _rankLabel.font = [TEStyle font:76 weight:UIFontWeightBlack];
    _rankLabel.textColor = [TEStyle rankColor:_rankLabel.text];
    _rankLabel.textAlignment = NSTextAlignmentCenter;

    UIStackView *rows = [UIStackView new];
    rows.axis = UILayoutConstraintAxisVertical;
    rows.spacing = 12;
    [rows addArrangedSubview:[self stat:@"arrow.triangle.2.circlepath" name:@"Loops" value:[NSString stringWithFormat:@"%ld", (long)_report.loopsUsed]]];
    [rows addArrangedSubview:[self stat:@"clock" name:@"Time" value:[NSString stringWithFormat:@"%.1fs", _report.seconds]]];
    [rows addArrangedSubview:[self stat:@"sparkles" name:@"Relics" value:[NSString stringWithFormat:@"%ld/%ld", (long)_report.relicsFound, (long)_report.relicsTotal]]];
    [rows addArrangedSubview:[self stat:@"star.fill" name:@"Score" value:[NSString stringWithFormat:@"%ld", (long)[_report score]]]];

    UIStackView *buttons = [UIStackView new];
    buttons.axis = UILayoutConstraintAxisVertical;
    buttons.spacing = 10;
    if (_hasNext) {
        TEActionButton *next = [[TEActionButton alloc] initWithTitle:@"Next Loop" symbol:@"arrow.right" look:TEButtonLookSolid tint:[TEStyle rankColor:_report.rank]];
        [next.heightAnchor constraintEqualToConstant:52].active = YES;
        __weak typeof(self) weakSelf = self;
        next.tap = ^{ [weakSelf closeAndRun:weakSelf.next]; };
        [buttons addArrangedSubview:next];
    }
    TEActionButton *replay = [[TEActionButton alloc] initWithTitle:@"Try Again" symbol:@"arrow.counterclockwise" look:TEButtonLookOutline tint:[TEStyle azure]];
    [replay.heightAnchor constraintEqualToConstant:50].active = YES;
    __weak typeof(self) weakSelf = self;
    replay.tap = ^{ [weakSelf closeAndRun:weakSelf.replay]; };
    [buttons addArrangedSubview:replay];
    TEActionButton *leave = [[TEActionButton alloc] initWithTitle:@"Chapters" symbol:@"chevron.left" look:TEButtonLookGhost tint:[TEStyle textMid]];
    [leave.heightAnchor constraintEqualToConstant:46].active = YES;
    leave.tap = ^{ [weakSelf closeAndRun:weakSelf.leave]; };
    [buttons addArrangedSubview:leave];

    UIStackView *col = [[UIStackView alloc] initWithArrangedSubviews:@[header, _rankLabel, rows, buttons]];
    col.axis = UILayoutConstraintAxisVertical;
    col.spacing = 18;
    col.translatesAutoresizingMaskIntoConstraints = NO;
    [_card addSubview:col];
    [NSLayoutConstraint activateConstraints:@[
        [_card.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
        [_card.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:32],
        [_card.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-32],
        [_card.widthAnchor constraintLessThanOrEqualToConstant:420],
        [col.topAnchor constraintEqualToAnchor:_card.topAnchor constant:26],
        [col.bottomAnchor constraintEqualToAnchor:_card.bottomAnchor constant:-24],
        [col.leadingAnchor constraintEqualToAnchor:_card.leadingAnchor constant:24],
        [col.trailingAnchor constraintEqualToAnchor:_card.trailingAnchor constant:-24]
    ]];
    _card.transform = CGAffineTransformMakeScale(0.82, 0.82);
    _card.alpha = 0;
    _rankLabel.transform = CGAffineTransformMakeScale(2.0, 2.0);
    _rankLabel.alpha = 0;
    [UIView animateWithDuration:0.5 delay:0.05 usingSpringWithDamping:0.7 initialSpringVelocity:0.5 options:0 animations:^{
        self->_card.transform = CGAffineTransformIdentity;
        self->_card.alpha = 1;
    } completion:nil];
    [UIView animateWithDuration:0.45 delay:0.3 usingSpringWithDamping:0.6 initialSpringVelocity:0.4 options:0 animations:^{
        self->_rankLabel.transform = CGAffineTransformIdentity;
        self->_rankLabel.alpha = 1;
    } completion:nil];
}

- (UIView *)stat:(NSString *)symbol name:(NSString *)name value:(NSString *)value {
    UIView *row = [UIView new];
    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:symbol]];
    icon.tintColor = [TEStyle textMid];
    icon.contentMode = UIViewContentModeScaleAspectFit;
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    UILabel *nameLabel = [UILabel new];
    nameLabel.text = name;
    nameLabel.font = [TEStyle font:15 weight:UIFontWeightRegular];
    nameLabel.textColor = [TEStyle textMid];
    nameLabel.translatesAutoresizingMaskIntoConstraints = NO;
    UILabel *valueLabel = [UILabel new];
    valueLabel.text = value;
    valueLabel.font = [TEStyle monoFont:16 weight:UIFontWeightBold];
    valueLabel.textColor = [TEStyle textHigh];
    valueLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [row addSubview:icon];
    [row addSubview:nameLabel];
    [row addSubview:valueLabel];
    [NSLayoutConstraint activateConstraints:@[
        [row.heightAnchor constraintEqualToConstant:24],
        [icon.leadingAnchor constraintEqualToAnchor:row.leadingAnchor],
        [icon.centerYAnchor constraintEqualToAnchor:row.centerYAnchor],
        [icon.widthAnchor constraintEqualToConstant:18],
        [nameLabel.leadingAnchor constraintEqualToAnchor:icon.trailingAnchor constant:10],
        [nameLabel.centerYAnchor constraintEqualToAnchor:row.centerYAnchor],
        [valueLabel.trailingAnchor constraintEqualToAnchor:row.trailingAnchor],
        [valueLabel.centerYAnchor constraintEqualToAnchor:row.centerYAnchor]
    ]];
    return row;
}

- (void)closeAndRun:(void (^)(void))block {
    [UIView animateWithDuration:0.22 animations:^{
        self.alpha = 0;
    } completion:^(BOOL finished) {
        [self removeFromSuperview];
        if (block) block();
    }];
}

@end
