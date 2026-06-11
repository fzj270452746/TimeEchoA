#import "TEPlayViewController.h"
#import <SpriteKit/SpriteKit.h>
#import "TETimeEngine.h"
#import "TEStageScene.h"
#import "TECampaignCatalog.h"
#import "TEStyle.h"
#import "TEWidgets.h"
#import "TEStores.h"

@interface TEPlayViewController ()
@end

@implementation TEPlayViewController {
    TETimeEngine *_engine;
    SKView *_skView;
    TEStageScene *_scene;
    TEStickView *_stick;
    UIButton *_actButton;
    TEClockDial *_clock;
    TEStatPill *_loopPill;
    TEStatPill *_echoPill;
    TEGoalMeter *_goal;
    BOOL _didFinish;
}

- (instancetype)initWithLevel:(TELevelSpec *)level {
    self = [super initWithNibName:nil bundle:nil];
    if (self) {
        _engine = [[TETimeEngine alloc] initWithLevel:level];
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [TEStyle voidLow];
    TEBackdropView *backdrop = [[TEBackdropView alloc] initWithTop:[TEStyle voidTop] bottom:[TEStyle voidLow]];
    backdrop.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:backdrop];
    [NSLayoutConstraint activateConstraints:@[
        [backdrop.topAnchor constraintEqualToAnchor:self.view.topAnchor],
        [backdrop.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        [backdrop.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [backdrop.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor]
    ]];

    _skView = [SKView new];
    _skView.backgroundColor = UIColor.clearColor;
    _skView.opaque = NO;
    _skView.allowsTransparency = YES;
    _skView.hidden = YES;
    _skView.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:_skView];
    [NSLayoutConstraint activateConstraints:@[
        [_skView.topAnchor constraintEqualToAnchor:self.view.topAnchor],
        [_skView.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        [_skView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [_skView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor]
    ]];
    [self buildHUD];
    [self bindEvents];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    if (!_scene) {
        _scene = [[TEStageScene alloc] initWithEngine:_engine size:_skView.bounds.size];
        [_skView presentScene:_scene];
        __weak typeof(self) weakSelf = self;
        _engine.onFrame = ^{
            __strong typeof(weakSelf) self = weakSelf;
            [self->_scene refresh];
            if (self->_skView.hidden) {
                self->_skView.alpha = 0;
                self->_skView.hidden = NO;
                [UIView animateWithDuration:0.25 animations:^{
                    self->_skView.alpha = 1;
                }];
            }
            [self->_clock updateFraction:self->_engine.clockFraction seconds:self->_engine.clockRemaining];
        };
        [_engine start];
        if ([TEPreferences hintsEnabled] && _engine.level.hint.length) {
            [TEToast show:_engine.level.hint symbol:@"lightbulb.fill" tint:[TEStyle violet]];
        }
    }
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    if (self.isMovingFromParentViewController || self.navigationController.isBeingDismissed) {
        [_engine stop];
    }
}

- (BOOL)prefersStatusBarHidden {
    return YES;
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskPortrait;
}

- (void)buildHUD {
    UILayoutGuide *safe = self.view.safeAreaLayoutGuide;
    _stick = [TEStickView new];
    _stick.translatesAutoresizingMaskIntoConstraints = NO;
    __weak typeof(self) weakSelf = self;
    _stick.steer = ^(CGFloat x, CGFloat y) {
        __strong typeof(weakSelf) self = weakSelf;
        [self->_engine steerX:x y:y];
    };
    [self.view addSubview:_stick];

    _actButton = [UIButton buttonWithType:UIButtonTypeCustom];
    _actButton.translatesAutoresizingMaskIntoConstraints = NO;
    _actButton.backgroundColor = [[TEStyle azure] colorWithAlphaComponent:0.16];
    _actButton.layer.cornerRadius = 44;
    _actButton.layer.borderWidth = 2;
    _actButton.layer.borderColor = [TEStyle azure].CGColor;
    UIImageSymbolConfiguration *actCfg = [UIImageSymbolConfiguration configurationWithPointSize:28 weight:UIImageSymbolWeightBold];
    [_actButton setImage:[UIImage systemImageNamed:@"hand.tap.fill" withConfiguration:actCfg] forState:UIControlStateNormal];
    _actButton.tintColor = [TEStyle azure];
    [_actButton addTarget:self action:@selector(tapAct) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:_actButton];

    _clock = [TEClockDial new];
    _clock.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:_clock];
    _loopPill = [[TEStatPill alloc] initWithSymbol:@"arrow.triangle.2.circlepath" tint:[TEStyle violet]];
    _echoPill = [[TEStatPill alloc] initWithSymbol:@"person.2.fill" tint:[TEStyle echo]];
    UIStackView *chips = [[UIStackView alloc] initWithArrangedSubviews:@[_loopPill, _echoPill]];
    chips.axis = UILayoutConstraintAxisHorizontal;
    chips.spacing = 10;
    chips.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:chips];
    _goal = [TEGoalMeter new];
    _goal.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:_goal];

    UIButton *pause = [self iconButton:@"pause.fill"];
    [pause addTarget:self action:@selector(tapPause) forControlEvents:UIControlEventTouchUpInside];
    UIButton *redo = [self iconButton:@"arrow.counterclockwise"];
    [redo addTarget:self action:@selector(tapRecycle) forControlEvents:UIControlEventTouchUpInside];
    UIStackView *tools = [[UIStackView alloc] initWithArrangedSubviews:@[redo, pause]];
    tools.axis = UILayoutConstraintAxisHorizontal;
    tools.spacing = 10;
    tools.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:tools];

    [NSLayoutConstraint activateConstraints:@[
        [_clock.topAnchor constraintEqualToAnchor:safe.topAnchor constant:14],
        [_clock.centerXAnchor constraintEqualToAnchor:safe.centerXAnchor],
        [_clock.widthAnchor constraintEqualToConstant:72],
        [_clock.heightAnchor constraintEqualToConstant:72],
        [chips.topAnchor constraintEqualToAnchor:safe.topAnchor constant:18],
        [chips.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor constant:16],
        [tools.topAnchor constraintEqualToAnchor:safe.topAnchor constant:14],
        [tools.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor constant:-16],
        [_goal.topAnchor constraintEqualToAnchor:_clock.bottomAnchor constant:8],
        [_goal.centerXAnchor constraintEqualToAnchor:safe.centerXAnchor],
        [_stick.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [_stick.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [_stick.bottomAnchor constraintEqualToAnchor:safe.bottomAnchor constant:-24],
        [_stick.heightAnchor constraintEqualToConstant:200],
        [_actButton.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor constant:-28],
        [_actButton.bottomAnchor constraintEqualToAnchor:safe.bottomAnchor constant:-40],
        [_actButton.widthAnchor constraintEqualToConstant:88],
        [_actButton.heightAnchor constraintEqualToConstant:88]
    ]];
    [_goal setCaption:[_engine.level.goal caption] done:0 total:1];
}

- (UIButton *)iconButton:(NSString *)symbol {
    UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
    UIImageSymbolConfiguration *cfg = [UIImageSymbolConfiguration configurationWithPointSize:17 weight:UIImageSymbolWeightBold];
    [button setImage:[UIImage systemImageNamed:symbol withConfiguration:cfg] forState:UIControlStateNormal];
    button.tintColor = [TEStyle textHigh];
    button.backgroundColor = [[TEStyle hex:0x1A1934] colorWithAlphaComponent:0.8];
    button.layer.cornerRadius = 8;
    [button.widthAnchor constraintEqualToConstant:38].active = YES;
    [button.heightAnchor constraintEqualToConstant:38].active = YES;
    return button;
}

- (void)tapAct {
    TEHapticTick();
    [_engine queueInteract];
}

- (void)tapRecycle {
    TEHapticTick();
    [_engine recycle];
}

- (void)tapPause {
    [_engine setPaused:YES];
    __weak typeof(self) weakSelf = self;
    TEModalSheet *sheet = [[TEModalSheet alloc] initWithTitle:@"Paused"
                                                         body:@"The loop is held. Take your time."
                                                      choices:@[
        [TEChoice title:@"Resume" symbol:@"play.fill" look:TEButtonLookSolid tint:[TEStyle violet] action:^{
            __strong typeof(weakSelf) self = weakSelf;
            [self->_engine setPaused:NO];
        }],
        [TEChoice title:@"Restart Level" symbol:@"arrow.counterclockwise" look:TEButtonLookOutline tint:[TEStyle azure] action:^{ [weakSelf restart]; }],
        [TEChoice title:@"Leave" symbol:@"chevron.left" look:TEButtonLookGhost tint:[TEStyle textMid] action:^{
            __strong typeof(weakSelf) self = weakSelf;
            [self->_engine stop];
            if (self.exit) self.exit();
        }]
    ]
                                                       symbol:@"pause.fill"];
    [sheet presentInView:self.view];
}

- (void)restart {
    [_engine stop];
    TELevelSpec *level = [TECampaignCatalog levelWithId:_engine.level.levelId] ?: [_engine.level copy];
    TEPlayViewController *fresh = [[TEPlayViewController alloc] initWithLevel:level];
    fresh.exit = self.exit;
    fresh.advance = self.advance;
    NSMutableArray *stack = [self.navigationController.viewControllers mutableCopy];
    stack[stack.count - 1] = fresh;
    [self.navigationController setViewControllers:stack animated:NO];
}

- (void)bindEvents {
    __weak typeof(self) weakSelf = self;
    [_engine.events listen:^(TEGameEvent *event) {
        __strong typeof(weakSelf) self = weakSelf;
        switch (event.kind) {
            case TEEventLoopStarted:
                [self->_loopPill setValueText:[NSString stringWithFormat:@"%ld", (long)event.index + 1]];
                [self flashLoop];
                break;
            case TEEventEchoAdded:
                [self->_echoPill setValueText:[NSString stringWithFormat:@"%ld", (long)self->_engine.echoCount]];
                break;
            case TEEventObjective:
                [self->_goal setCaption:[self->_engine.level.goal caption] done:event.done total:event.total];
                break;
            case TEEventPickup:
                [TEToast show:@"Picked up" symbol:TECarrySymbol(event.carry) tint:[TEStyle goal]];
                break;
            case TEEventVictory:
                [self win:event.report];
                break;
            default:
                break;
        }
    }];
}

- (void)flashLoop {
    UIView *flash = [[UIView alloc] initWithFrame:self.view.bounds];
    flash.backgroundColor = [[TEStyle azure] colorWithAlphaComponent:0.12];
    flash.userInteractionEnabled = NO;
    flash.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self.view addSubview:flash];
    [UIView animateWithDuration:0.4 animations:^{
        flash.alpha = 0;
    } completion:^(BOOL finished) {
        [flash removeFromSuperview];
    }];
}

- (void)win:(TEClearReport *)report {
    if (_didFinish) return;
    _didFinish = YES;
    TEHapticWin();
    [[TESaveLedger shared] recordClear:report];
    for (TEThingView *view in [_engine allThingSnapshots]) {
        if (view.kind == TEFixtureKindRelic && !view.live) {
            [[TERelicStore shared] collectRelicAtLevel:_engine.level.levelId kind:view.relic];
        }
    }
    TEVictoryOverlay *overlay = [[TEVictoryOverlay alloc] initWithReport:report hasNext:[TECampaignCatalog levelWithId:report.levelId + 1] != nil];
    __weak typeof(self) weakSelf = self;
    overlay.replay = ^{ [weakSelf restart]; };
    overlay.next = ^{
        __strong typeof(weakSelf) self = weakSelf;
        if (self.advance) self.advance(report.levelId + 1);
    };
    overlay.leave = ^{
        __strong typeof(weakSelf) self = weakSelf;
        if (self.exit) self.exit();
    };
    [overlay showOver:self];
}

@end
