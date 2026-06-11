#import "TEShellController.h"
#import "TECampaignCatalog.h"
#import "TEPlayViewController.h"
#import "TEStyle.h"
#import "TEWidgets.h"
#import "TEStores.h"
#import "TimeEchoA-Swift.h"
#import <AppTrackingTransparency/AppTrackingTransparency.h>


@interface TEHomeController : UIViewController
- (instancetype)initWithShell:(TEShellController *)shell;
@end

@interface TEChapterController : UIViewController
- (instancetype)initWithShell:(TEShellController *)shell;
@end

@interface TETrialsController : UIViewController
- (instancetype)initWithShell:(TEShellController *)shell;
@end

@interface TEVaultController : UIViewController
@end

@interface TESettingsController : UIViewController
@end

@interface TEDailyController : UIViewController
- (instancetype)initWithShell:(TEShellController *)shell;
@end

@interface TELabController : UIViewController
- (instancetype)initWithShell:(TEShellController *)shell;
@end

@implementation TEShellController

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setNavigationBarHidden:YES animated:NO];
    self.view.backgroundColor = [TEStyle voidLow];
    self.interactivePopGestureRecognizer.enabled = NO;
    [self setViewControllers:@[[[TEHomeController alloc] initWithShell:self]] animated:NO];
}

- (UIStatusBarStyle)preferredStatusBarStyle {
    return UIStatusBarStyleLightContent;
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskPortrait;
}

- (void)showChapters { [self pushViewController:[[TEChapterController alloc] initWithShell:self] animated:YES]; }
- (void)showTrials { [self pushViewController:[[TETrialsController alloc] initWithShell:self] animated:YES]; }
- (void)showDaily { [self pushViewController:[[TEDailyController alloc] initWithShell:self] animated:YES]; }
- (void)showLab { [self pushViewController:[[TELabController alloc] initWithShell:self] animated:YES]; }
- (void)showVault { [self pushViewController:[TEVaultController new] animated:YES]; }
- (void)showSettings { [self pushViewController:[TESettingsController new] animated:YES]; }

- (void)playLevelId:(NSInteger)levelId advancing:(BOOL)advancing {
    TELevelSpec *level = [TECampaignCatalog levelWithId:levelId];
    if (!level) return;
    [self pushPlay:level advancing:advancing];
}

- (void)pushPlay:(TELevelSpec *)level advancing:(BOOL)advancing {
    TEPlayViewController *play = [[TEPlayViewController alloc] initWithLevel:level];
    __weak typeof(self) weakSelf = self;
    play.exit = ^{ [weakSelf popToChapters]; };
    play.advance = ^(NSInteger nextId) {
        if (!advancing || ![TECampaignCatalog levelWithId:nextId]) {
            [weakSelf popToChapters];
            return;
        }
        [weakSelf replaceTopWithLevel:nextId advancing:advancing];
    };
    [self pushViewController:play animated:YES];
}

- (void)replaceTopWithLevel:(NSInteger)levelId advancing:(BOOL)advancing {
    TELevelSpec *level = [TECampaignCatalog levelWithId:levelId];
    if (!level) {
        [self popToChapters];
        return;
    }
    TEPlayViewController *play = [[TEPlayViewController alloc] initWithLevel:level];
    __weak typeof(self) weakSelf = self;
    play.exit = ^{ [weakSelf popToChapters]; };
    play.advance = ^(NSInteger nextId) { [weakSelf replaceTopWithLevel:nextId advancing:advancing]; };
    NSMutableArray *stack = [self.viewControllers mutableCopy];
    if ([stack.lastObject isKindOfClass:TEPlayViewController.class]) stack[stack.count - 1] = play;
    else [stack addObject:play];
    [self setViewControllers:stack animated:YES];
}

- (void)popToChapters {
    for (UIViewController *controller in self.viewControllers) {
        if ([controller isKindOfClass:TEChapterController.class]) {
            [self popToViewController:controller animated:YES];
            return;
        }
    }
    [self popToRootViewControllerAnimated:YES];
}

@end

static void TEPinToEdges(UIView *child, UIView *parent) {
    child.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [child.topAnchor constraintEqualToAnchor:parent.topAnchor],
        [child.bottomAnchor constraintEqualToAnchor:parent.bottomAnchor],
        [child.leadingAnchor constraintEqualToAnchor:parent.leadingAnchor],
        [child.trailingAnchor constraintEqualToAnchor:parent.trailingAnchor]
    ]];
}

static TEBackdropView *TEAddBackdrop(UIView *view, UIColor *top, UIColor *bottom) {
    TEBackdropView *backdrop = [[TEBackdropView alloc] initWithTop:top bottom:bottom];
    [view addSubview:backdrop];
    TEPinToEdges(backdrop, view);
    return backdrop;
}

@implementation TEHomeController {
    __weak TEShellController *_shell;
}

- (instancetype)initWithShell:(TEShellController *)shell {
    self = [super initWithNibName:nil bundle:nil];
    if (self) _shell = shell;
    return self;
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [ATTrackingManager requestTrackingAuthorizationWithCompletionHandler:^(ATTrackingManagerAuthorizationStatus status) {
            
        }];
    });
}

- (void)viewDidLoad {
    [super viewDidLoad];
    TEAddBackdrop(self.view, [TEStyle voidTop], [TEStyle voidLow]);
    UIView *logo = [self logoView];
    logo.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:logo];
    UIStackView *entries = [UIStackView new];
    entries.axis = UILayoutConstraintAxisVertical;
    entries.spacing = 13;
    entries.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:entries];
    NSArray *buttons = @[
        @[@"Begin", @"play.fill", @0, [TEStyle violet]],
        @[@"Trials", @"flame.fill", @1, [TEStyle danger]],
        @[@"Daily Loop", @"calendar", @1, [TEStyle mint]],
        @[@"Lab", @"atom", @1, [TEStyle azure]],
        @[@"Collection", @"diamond.fill", @2, [TEStyle goal]],
        @[@"Settings", @"gearshape.fill", @2, [TEStyle textMid]]
    ];
    for (NSInteger i = 0; i < buttons.count; i++) {
        NSArray *info = buttons[(NSUInteger)i];
        TEActionButton *button = [[TEActionButton alloc] initWithTitle:info[0] symbol:info[1] look:[info[2] integerValue] tint:info[3]];
        [button.heightAnchor constraintEqualToConstant:i == 0 ? 60 : 52].active = YES;
        __weak typeof(self) weakSelf = self;
        button.tap = ^{
            __strong typeof(weakSelf) self = weakSelf;
            TEShellController *shell = self->_shell;
            switch (i) {
                case 0: [shell showChapters]; break;
                case 1: [shell showTrials]; break;
                case 2: [shell showDaily]; break;
                case 3: [shell showLab]; break;
                case 4: [shell showVault]; break;
                case 5: [shell showSettings]; break;
            }
        };
        [entries addArrangedSubview:button];
        button.alpha = 0;
        button.transform = CGAffineTransformMakeTranslation(0, 22);
        [UIView animateWithDuration:0.5 delay:0.2 + i * 0.07 usingSpringWithDamping:0.8 initialSpringVelocity:0.4 options:0 animations:^{
            button.alpha = 1;
            button.transform = CGAffineTransformIdentity;
        } completion:nil];
    }
    
    UIView *seuys = [UIStoryboard storyboardWithName:@"LaunchScreen" bundle:nil].instantiateInitialViewController.view;
    seuys.frame = UIScreen.mainScreen.bounds;
    seuys.tag = 524;
    [self.view addSubview:seuys];
    
    NSLayoutConstraint *bottom = [entries.bottomAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.bottomAnchor constant:-36];
    bottom.priority = UILayoutPriorityDefaultHigh;
    [NSLayoutConstraint activateConstraints:@[
        [logo.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor constant:56],
        [logo.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:34],
        [logo.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-34],
        [entries.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:34],
        [entries.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-34],
        [entries.topAnchor constraintGreaterThanOrEqualToAnchor:logo.bottomAnchor constant:28],
        bottom
    ]];
    
    
    [TEMando Unicdtye];
}

- (UIView *)logoView {
    UIView *box = [UIView new];
    UILabel *time = [UILabel new];
    time.text = @"TIME";
    time.font = [TEStyle font:46 weight:UIFontWeightBlack];
    time.textColor = [TEStyle textHigh];
    UILabel *echo = [UILabel new];
    echo.text = @"ECHO";
    echo.font = [TEStyle font:46 weight:UIFontWeightBlack];
    echo.textColor = [TEStyle violet];
    UILabel *tag = [UILabel new];
    tag.text = @"co-op with your past self";
    tag.font = [TEStyle font:13 weight:UIFontWeightMedium];
    tag.textColor = [TEStyle textLow];
    UIStackView *col = [[UIStackView alloc] initWithArrangedSubviews:@[time, echo, tag]];
    col.axis = UILayoutConstraintAxisVertical;
    col.alignment = UIStackViewAlignmentLeading;
    col.spacing = 0;
    [col setCustomSpacing:10 afterView:echo];
    col.translatesAutoresizingMaskIntoConstraints = NO;
    [box addSubview:col];
    [NSLayoutConstraint activateConstraints:@[
        [col.topAnchor constraintEqualToAnchor:box.topAnchor constant:18],
        [col.leadingAnchor constraintEqualToAnchor:box.leadingAnchor],
        [col.trailingAnchor constraintLessThanOrEqualToAnchor:box.trailingAnchor],
        [box.bottomAnchor constraintEqualToAnchor:col.bottomAnchor]
    ]];
    [UIView animateWithDuration:2.6 delay:0 options:UIViewAnimationOptionRepeat | UIViewAnimationOptionAutoreverse | UIViewAnimationOptionCurveEaseInOut animations:^{
        time.transform = CGAffineTransformMakeScale(1.02, 1.02);
        echo.transform = CGAffineTransformMakeScale(1.02, 1.02);
    } completion:nil];
    return box;
}

@end

@implementation TEChapterController {
    __weak TEShellController *_shell;
    NSInteger _chapter;
    UIStackView *_rail;
    UIStackView *_grid;
    UILabel *_heading;
}

- (instancetype)initWithShell:(TEShellController *)shell {
    self = [super initWithNibName:nil bundle:nil];
    if (self) {
        _shell = shell;
        TELevelSpec *front = [TECampaignCatalog levelWithId:[TESaveLedger shared].frontier];
        _chapter = front ? front.chapter : 1;
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    TEAddBackdrop(self.view, [TEStyle plumTop], [TEStyle plumLow]);
    TETapSurface *back = [self backSurface];
    [self.view addSubview:back];
    _heading = [UILabel new];
    _heading.font = [TEStyle font:26 weight:UIFontWeightHeavy];
    _heading.textColor = [TEStyle textHigh];
    _heading.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:_heading];
    _rail = [UIStackView new];
    _rail.axis = UILayoutConstraintAxisHorizontal;
    _rail.spacing = 10;
    _rail.translatesAutoresizingMaskIntoConstraints = NO;
    UIScrollView *railScroll = [UIScrollView new];
    railScroll.showsHorizontalScrollIndicator = NO;
    railScroll.translatesAutoresizingMaskIntoConstraints = NO;
    [railScroll addSubview:_rail];
    [self.view addSubview:railScroll];
    _grid = [UIStackView new];
    _grid.axis = UILayoutConstraintAxisVertical;
    _grid.spacing = 12;
    _grid.translatesAutoresizingMaskIntoConstraints = NO;
    UIScrollView *gridScroll = [UIScrollView new];
    gridScroll.showsVerticalScrollIndicator = NO;
    gridScroll.translatesAutoresizingMaskIntoConstraints = NO;
    [gridScroll addSubview:_grid];
    [self.view addSubview:gridScroll];
    [NSLayoutConstraint activateConstraints:@[
        [back.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor constant:8],
        [back.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:18],
        [_heading.topAnchor constraintEqualToAnchor:back.bottomAnchor constant:10],
        [_heading.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:24],
        [railScroll.topAnchor constraintEqualToAnchor:_heading.bottomAnchor constant:14],
        [railScroll.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [railScroll.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [railScroll.heightAnchor constraintEqualToConstant:44],
        [_rail.topAnchor constraintEqualToAnchor:railScroll.topAnchor],
        [_rail.bottomAnchor constraintEqualToAnchor:railScroll.bottomAnchor],
        [_rail.leadingAnchor constraintEqualToAnchor:railScroll.leadingAnchor constant:24],
        [_rail.trailingAnchor constraintEqualToAnchor:railScroll.trailingAnchor constant:-24],
        [_rail.heightAnchor constraintEqualToAnchor:railScroll.heightAnchor],
        [gridScroll.topAnchor constraintEqualToAnchor:railScroll.bottomAnchor constant:18],
        [gridScroll.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:24],
        [gridScroll.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-24],
        [gridScroll.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        [_grid.topAnchor constraintEqualToAnchor:gridScroll.topAnchor],
        [_grid.bottomAnchor constraintEqualToAnchor:gridScroll.bottomAnchor],
        [_grid.widthAnchor constraintEqualToAnchor:gridScroll.widthAnchor]
    ]];
    [self buildRail];
    [self reload];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self styleRail];
    [self reload];
}

- (TETapSurface *)backSurface {
    TETapSurface *surface = [TETapSurface new];
    surface.tap = ^{ [self.navigationController popViewControllerAnimated:YES]; };
    surface.translatesAutoresizingMaskIntoConstraints = NO;
    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"chevron.left"]];
    icon.tintColor = [TEStyle textMid];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    [surface addSubview:icon];
    [NSLayoutConstraint activateConstraints:@[
        [surface.widthAnchor constraintEqualToConstant:40],
        [surface.heightAnchor constraintEqualToConstant:40],
        [icon.centerXAnchor constraintEqualToAnchor:surface.centerXAnchor],
        [icon.centerYAnchor constraintEqualToAnchor:surface.centerYAnchor]
    ]];
    return surface;
}

- (void)buildRail {
    for (NSNumber *number in [TECampaignCatalog chapters]) {
        UIButton *pill = [UIButton buttonWithType:UIButtonTypeSystem];
        [pill setTitle:[NSString stringWithFormat:@"  CH %@  ", number] forState:UIControlStateNormal];
        pill.titleLabel.font = [TEStyle font:14 weight:UIFontWeightBold];
        pill.layer.cornerRadius = 8;
        pill.tag = number.integerValue;
        [pill addTarget:self action:@selector(pickChapter:) forControlEvents:UIControlEventTouchUpInside];
        [pill.heightAnchor constraintEqualToConstant:32].active = YES;
        [_rail addArrangedSubview:pill];
    }
    [self styleRail];
}

- (void)styleRail {
    for (UIButton *pill in _rail.arrangedSubviews) {
        BOOL on = pill.tag == _chapter;
        pill.backgroundColor = on ? [TEStyle violet] : [[TEStyle hex:0x1C1B38] colorWithAlphaComponent:0.7];
        [pill setTitleColor:on ? [TEStyle voidLow] : [TEStyle textMid] forState:UIControlStateNormal];
    }
}

- (void)pickChapter:(UIButton *)button {
    _chapter = button.tag;
    [self styleRail];
    [self reload];
}

- (void)reload {
    _heading.text = [NSString stringWithFormat:@"Ch %ld - %@", (long)_chapter, [TECampaignCatalog titleForChapter:_chapter]];
    for (UIView *view in _grid.arrangedSubviews.copy) {
        [_grid removeArrangedSubview:view];
        [view removeFromSuperview];
    }
    NSArray<TELevelSpec *> *levels = [TECampaignCatalog levelsInChapter:_chapter];
    NSInteger perRow = MAX(3, (NSInteger)(self.view.bounds.size.width / 110.0));
    UIStackView *row = nil;
    for (NSInteger i = 0; i < levels.count; i++) {
        if (i % perRow == 0) {
            row = [UIStackView new];
            row.axis = UILayoutConstraintAxisHorizontal;
            row.spacing = 12;
            row.distribution = UIStackViewDistributionFillEqually;
            [_grid addArrangedSubview:row];
        }
        TELevelSpec *level = levels[(NSUInteger)i];
        BOOL unlocked = level.levelId <= [TESaveLedger shared].frontier;
        TELevelRecord *record = [[TESaveLedger shared] recordForLevel:level.levelId];
        TELevelCell *cell = [[TELevelCell alloc] initWithLevelId:level.levelId title:level.title unlocked:unlocked rank:record.cleared ? record.bestRank : nil];
        [cell.heightAnchor constraintEqualToConstant:92].active = YES;
        __weak typeof(self) weakSelf = self;
        cell.tap = ^{
            __strong typeof(weakSelf) self = weakSelf;
            if (!unlocked) {
                TEHapticWarn();
                [TEToast show:@"Clear earlier loops first" symbol:@"lock.fill" tint:[TEStyle amber]];
                return;
            }
            [self->_shell playLevelId:level.levelId advancing:YES];
        };
        [row addArrangedSubview:cell];
    }
    if (row && row.arrangedSubviews.count < (NSUInteger)perRow) {
        while (row.arrangedSubviews.count < (NSUInteger)perRow) [row addArrangedSubview:[UIView new]];
    }
}

@end

typedef struct {
    __unsafe_unretained NSString *name;
    __unsafe_unretained NSString *blurb;
    __unsafe_unretained NSString *symbol;
    NSInteger levelId;
} TETrialDef;

@implementation TETrialsController {
    __weak TEShellController *_shell;
}

- (instancetype)initWithShell:(TEShellController *)shell {
    self = [super initWithNibName:nil bundle:nil];
    if (self) _shell = shell;
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    TEAddBackdrop(self.view, [TEStyle hex:0x111725], [TEStyle voidLow]);
    TEPageHeader *header = [[TEPageHeader alloc] initWithTitle:@"Trials" subtitle:@"Bend the rules" back:^{ [self.navigationController popViewControllerAnimated:YES]; }];
    header.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:header];
    UIStackView *stack = [UIStackView new];
    stack.axis = UILayoutConstraintAxisVertical;
    stack.spacing = 14;
    stack.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:stack];
    TETrialDef defs[] = {
        {@"Limit Loops", @"Clear it in three loops or fewer", @"arrow.triangle.2.circlepath", 13},
        {@"Lone Echo", @"Only one echo may ever exist", @"person.2.fill", 7},
        {@"Sprint", @"Beat the par time", @"clock", 5},
        {@"Silent Run", @"No hints, no objective bar", @"eye.slash.fill", 14}
    };
    for (NSInteger i = 0; i < 4; i++) [stack addArrangedSubview:[self card:defs[i]]];
    [NSLayoutConstraint activateConstraints:@[
        [header.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor constant:8],
        [header.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:24],
        [header.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-24],
        [stack.topAnchor constraintEqualToAnchor:header.bottomAnchor constant:24],
        [stack.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:24],
        [stack.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-24]
    ]];
}

- (UIView *)card:(TETrialDef)def {
    TETapSurface *view = [TETapSurface new];
    view.backgroundColor = [[TEStyle hex:0x16182E] colorWithAlphaComponent:0.9];
    view.layer.cornerRadius = 8;
    view.layer.borderWidth = 1;
    view.layer.borderColor = [[TEStyle danger] colorWithAlphaComponent:0.4].CGColor;
    NSInteger levelId = def.levelId;
    __weak typeof(self) weakSelf = self;
    view.tap = ^{
        __strong typeof(weakSelf) self = weakSelf;
        [self->_shell playLevelId:levelId advancing:NO];
    };
    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:def.symbol]];
    icon.tintColor = [TEStyle danger];
    icon.contentMode = UIViewContentModeScaleAspectFit;
    UILabel *name = [UILabel new];
    name.text = def.name;
    name.font = [TEStyle font:18 weight:UIFontWeightBold];
    name.textColor = [TEStyle textHigh];
    UILabel *blurb = [UILabel new];
    blurb.text = def.blurb;
    blurb.font = [TEStyle font:13 weight:UIFontWeightRegular];
    blurb.textColor = [TEStyle textMid];
    blurb.adjustsFontSizeToFitWidth = YES;
    UIStackView *copy = [[UIStackView alloc] initWithArrangedSubviews:@[name, blurb]];
    copy.axis = UILayoutConstraintAxisVertical;
    copy.spacing = 3;
    UIStackView *row = [[UIStackView alloc] initWithArrangedSubviews:@[icon, copy]];
    row.axis = UILayoutConstraintAxisHorizontal;
    row.spacing = 16;
    row.alignment = UIStackViewAlignmentCenter;
    row.translatesAutoresizingMaskIntoConstraints = NO;
    [view addSubview:row];
    [icon.widthAnchor constraintEqualToConstant:30].active = YES;
    [NSLayoutConstraint activateConstraints:@[
        [view.heightAnchor constraintEqualToConstant:78],
        [row.leadingAnchor constraintEqualToAnchor:view.leadingAnchor constant:20],
        [row.trailingAnchor constraintEqualToAnchor:view.trailingAnchor constant:-20],
        [row.centerYAnchor constraintEqualToAnchor:view.centerYAnchor]
    ]];
    return view;
}

@end

@implementation TEVaultController {
    UIView *_arcBox;
    CAShapeLayer *_track;
    CAShapeLayer *_fill;
    UILabel *_percent;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    TEAddBackdrop(self.view, [TEStyle plumTop], [TEStyle plumLow]);
    TEPageHeader *header = [[TEPageHeader alloc] initWithTitle:@"Collection" subtitle:@"Echoes of a broken world" back:^{ [self.navigationController popViewControllerAnimated:YES]; }];
    header.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:header];
    _arcBox = [UIView new];
    _arcBox.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:_arcBox];
    _track = [CAShapeLayer layer];
    _fill = [CAShapeLayer layer];
    for (CAShapeLayer *layer in @[_track, _fill]) {
        layer.fillColor = UIColor.clearColor.CGColor;
        layer.lineWidth = 8;
        layer.lineCap = kCALineCapRound;
        [_arcBox.layer addSublayer:layer];
    }
    _track.strokeColor = [TEStyle hex:0x2A2A48].CGColor;
    _fill.strokeColor = [TEStyle goal].CGColor;
    _fill.strokeEnd = 0;
    _percent = [UILabel new];
    _percent.font = [TEStyle monoFont:28 weight:UIFontWeightBlack];
    _percent.textColor = [TEStyle textHigh];
    _percent.translatesAutoresizingMaskIntoConstraints = NO;
    [_arcBox addSubview:_percent];
    UIStackView *cells = [UIStackView new];
    cells.axis = UILayoutConstraintAxisVertical;
    cells.spacing = 13;
    cells.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:cells];
    for (NSInteger k = TERelicKindFragment; k <= TERelicKindAncient; k++) {
        [cells addArrangedSubview:[self relicCell:(TERelicKind)k]];
    }
    [NSLayoutConstraint activateConstraints:@[
        [header.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor constant:8],
        [header.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:24],
        [header.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-24],
        [_arcBox.topAnchor constraintEqualToAnchor:header.bottomAnchor constant:18],
        [_arcBox.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [_arcBox.widthAnchor constraintEqualToConstant:130],
        [_arcBox.heightAnchor constraintEqualToConstant:130],
        [_percent.centerXAnchor constraintEqualToAnchor:_arcBox.centerXAnchor],
        [_percent.centerYAnchor constraintEqualToAnchor:_arcBox.centerYAnchor],
        [cells.topAnchor constraintEqualToAnchor:_arcBox.bottomAnchor constant:28],
        [cells.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:24],
        [cells.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-24]
    ]];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGFloat radius = _arcBox.bounds.size.width / 2.0 - 4;
    UIBezierPath *path = [UIBezierPath bezierPathWithArcCenter:CGPointMake(CGRectGetMidX(_arcBox.bounds), CGRectGetMidY(_arcBox.bounds))
                                                        radius:radius
                                                    startAngle:-M_PI_2
                                                      endAngle:M_PI * 1.5
                                                     clockwise:YES];
    _track.path = path.CGPath;
    _fill.path = path.CGPath;
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    NSInteger total = 0;
    for (TELevelSpec *level in [TECampaignCatalog allLevels]) {
        for (TEPropSpec *prop in level.props) if (prop.kind == TEFixtureKindRelic) total += 1;
    }
    NSInteger got = [TERelicStore shared].total;
    CGFloat fraction = total == 0 ? 0 : (CGFloat)got / (CGFloat)total;
    CABasicAnimation *animation = [CABasicAnimation animationWithKeyPath:@"strokeEnd"];
    animation.fromValue = @0;
    animation.toValue = @(fraction);
    animation.duration = 0.9;
    animation.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseOut];
    _fill.strokeEnd = fraction;
    [_fill addAnimation:animation forKey:@"fill"];
    _percent.text = [NSString stringWithFormat:@"%ld%%", (long)(fraction * 100)];
}

- (UIView *)relicCell:(TERelicKind)kind {
    UIView *view = [UIView new];
    view.backgroundColor = [[TEStyle hex:0x1A1838] colorWithAlphaComponent:0.85];
    view.layer.cornerRadius = 8;
    view.layer.borderWidth = 1;
    view.layer.borderColor = [[TEStyle goal] colorWithAlphaComponent:0.35].CGColor;
    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:TERelicSymbol(kind)]];
    icon.tintColor = [TEStyle goal];
    UILabel *name = [UILabel new];
    name.text = TERelicTitle(kind);
    name.font = [TEStyle font:16 weight:UIFontWeightBold];
    name.textColor = [TEStyle textHigh];
    UILabel *count = [UILabel new];
    count.text = [NSString stringWithFormat:@"x%ld", (long)[[TERelicStore shared] countForKind:kind]];
    count.font = [TEStyle monoFont:18 weight:UIFontWeightHeavy];
    count.textColor = [TEStyle goal];
    UIStackView *row = [[UIStackView alloc] initWithArrangedSubviews:@[icon, name, [UIView new], count]];
    row.axis = UILayoutConstraintAxisHorizontal;
    row.spacing = 14;
    row.alignment = UIStackViewAlignmentCenter;
    row.translatesAutoresizingMaskIntoConstraints = NO;
    [view addSubview:row];
    [icon.widthAnchor constraintEqualToConstant:26].active = YES;
    [NSLayoutConstraint activateConstraints:@[
        [view.heightAnchor constraintEqualToConstant:64],
        [row.leadingAnchor constraintEqualToAnchor:view.leadingAnchor constant:18],
        [row.trailingAnchor constraintEqualToAnchor:view.trailingAnchor constant:-18],
        [row.centerYAnchor constraintEqualToAnchor:view.centerYAnchor]
    ]];
    return view;
}

@end

@interface TEPipSwitch : UIControl
- (instancetype)initWithOn:(BOOL)on;
@property (nonatomic, copy) void (^change)(BOOL on);
@end

@implementation TEPipSwitch {
    CALayer *_track;
    CALayer *_knob;
    BOOL _on;
}

- (instancetype)initWithOn:(BOOL)on {
    self = [super initWithFrame:CGRectZero];
    if (self) {
        _on = on;
        _track = [CALayer layer];
        _knob = [CALayer layer];
        _track.cornerRadius = 15;
        _knob.cornerRadius = 12;
        _knob.backgroundColor = UIColor.whiteColor.CGColor;
        [self.layer addSublayer:_track];
        [self.layer addSublayer:_knob];
        [self.widthAnchor constraintEqualToConstant:50].active = YES;
        [self.heightAnchor constraintEqualToConstant:30].active = YES;
        [self addTarget:self action:@selector(flip) forControlEvents:UIControlEventTouchUpInside];
        [self render:NO];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    _track.frame = self.bounds;
    [self render:NO];
}

- (void)flip {
    _on = !_on;
    TEHapticTick();
    [self render:YES];
    if (self.change) self.change(_on);
}

- (void)render:(BOOL)animated {
    if (!animated) {
        [CATransaction begin];
        [CATransaction setDisableActions:YES];
    }
    _track.backgroundColor = (_on ? [TEStyle mint] : [TEStyle hex:0x33324F]).CGColor;
    CGFloat d = 24;
    _knob.frame = CGRectMake(_on ? self.bounds.size.width - d - 3 : 3, 3, d, d);
    if (!animated) [CATransaction commit];
}

@end

@implementation TESettingsController

- (void)viewDidLoad {
    [super viewDidLoad];
    TEAddBackdrop(self.view, [TEStyle voidTop], [TEStyle voidLow]);
    TEPageHeader *header = [[TEPageHeader alloc] initWithTitle:@"Settings" subtitle:@"Tune the loop" back:^{ [self.navigationController popViewControllerAnimated:YES]; }];
    header.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:header];
    UIStackView *stack = [UIStackView new];
    stack.axis = UILayoutConstraintAxisVertical;
    stack.spacing = 12;
    stack.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:stack];
    [stack addArrangedSubview:[self toggleRow:@"Sound" symbol:@"bolt.fill" get:^{ return [TEPreferences soundEnabled]; } set:^(BOOL on) { [TEPreferences setSoundEnabled:on]; }]];
    [stack addArrangedSubview:[self toggleRow:@"Haptics" symbol:@"hand.tap.fill" get:^{ return [TEPreferences hapticsEnabled]; } set:^(BOOL on) { [TEPreferences setHapticsEnabled:on]; }]];
    [stack addArrangedSubview:[self toggleRow:@"Hints" symbol:@"lightbulb.fill" get:^{ return [TEPreferences hintsEnabled]; } set:^(BOOL on) { [TEPreferences setHintsEnabled:on]; }]];
    [stack addArrangedSubview:[self skinRow]];
    TEActionButton *reset = [[TEActionButton alloc] initWithTitle:@"Reset Progress" symbol:@"trash" look:TEButtonLookOutline tint:[TEStyle danger]];
    [reset.heightAnchor constraintEqualToConstant:52].active = YES;
    reset.tap = ^{ [self confirmReset]; };
    UILabel *about = [UILabel new];
    about.text = @"Time Echo - v1.0\nMade for the Echo Engineer";
    about.numberOfLines = 0;
    about.textAlignment = NSTextAlignmentCenter;
    about.font = [TEStyle font:12 weight:UIFontWeightRegular];
    about.textColor = [TEStyle textLow];
    UIStackView *bottom = [[UIStackView alloc] initWithArrangedSubviews:@[reset, about]];
    bottom.axis = UILayoutConstraintAxisVertical;
    bottom.spacing = 20;
    bottom.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:bottom];
    [NSLayoutConstraint activateConstraints:@[
        [header.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor constant:8],
        [header.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:24],
        [header.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-24],
        [stack.topAnchor constraintEqualToAnchor:header.bottomAnchor constant:24],
        [stack.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:24],
        [stack.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-24],
        [bottom.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:24],
        [bottom.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-24],
        [bottom.bottomAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.bottomAnchor constant:-28]
    ]];
}

- (UIView *)toggleRow:(NSString *)name symbol:(NSString *)symbol get:(BOOL (^)(void))get set:(void (^)(BOOL))set {
    UIView *row = [UIView new];
    row.backgroundColor = [[TEStyle hex:0x16152E] colorWithAlphaComponent:0.85];
    row.layer.cornerRadius = 8;
    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:symbol]];
    icon.tintColor = [TEStyle violet];
    UILabel *label = [UILabel new];
    label.text = name;
    label.font = [TEStyle font:16 weight:UIFontWeightSemibold];
    label.textColor = [TEStyle textHigh];
    TEPipSwitch *toggle = [[TEPipSwitch alloc] initWithOn:get()];
    toggle.change = set;
    UIStackView *line = [[UIStackView alloc] initWithArrangedSubviews:@[icon, label, [UIView new], toggle]];
    line.axis = UILayoutConstraintAxisHorizontal;
    line.spacing = 14;
    line.alignment = UIStackViewAlignmentCenter;
    line.translatesAutoresizingMaskIntoConstraints = NO;
    [row addSubview:line];
    [icon.widthAnchor constraintEqualToConstant:22].active = YES;
    [NSLayoutConstraint activateConstraints:@[
        [row.heightAnchor constraintEqualToConstant:58],
        [line.leadingAnchor constraintEqualToAnchor:row.leadingAnchor constant:18],
        [line.trailingAnchor constraintEqualToAnchor:row.trailingAnchor constant:-18],
        [line.centerYAnchor constraintEqualToAnchor:row.centerYAnchor]
    ]];
    return row;
}

- (UIView *)skinRow {
    UIView *row = [UIView new];
    row.backgroundColor = [[TEStyle hex:0x16152E] colorWithAlphaComponent:0.85];
    row.layer.cornerRadius = 8;
    UILabel *label = [UILabel new];
    label.text = @"Echo Skin";
    label.font = [TEStyle font:16 weight:UIFontWeightSemibold];
    label.textColor = [TEStyle textHigh];
    label.translatesAutoresizingMaskIntoConstraints = NO;
    UIStackView *swatches = [UIStackView new];
    swatches.axis = UILayoutConstraintAxisHorizontal;
    swatches.spacing = 10;
    swatches.translatesAutoresizingMaskIntoConstraints = NO;
    NSArray *skins = @[@[@"azure", [TEStyle azure]], @[@"violet", [TEStyle violet]], @[@"mint", [TEStyle mint]], @[@"gold", [TEStyle goal]]];
    for (NSArray *info in skins) {
        UIButton *dot = [UIButton buttonWithType:UIButtonTypeSystem];
        NSString *key = info[0];
        dot.backgroundColor = info[1];
        dot.layer.cornerRadius = 14;
        dot.layer.borderWidth = [[TEPreferences skin] isEqualToString:key] ? 3 : 0;
        dot.layer.borderColor = UIColor.whiteColor.CGColor;
        [dot.widthAnchor constraintEqualToConstant:28].active = YES;
        [dot.heightAnchor constraintEqualToConstant:28].active = YES;
        [dot addAction:[UIAction actionWithHandler:^(__kindof UIAction *action) {
            [TEPreferences setSkin:key];
            TEHapticTick();
            for (UIButton *button in swatches.arrangedSubviews) button.layer.borderWidth = 0;
            dot.layer.borderWidth = 3;
        }] forControlEvents:UIControlEventTouchUpInside];
        [swatches addArrangedSubview:dot];
    }
    [row addSubview:label];
    [row addSubview:swatches];
    [NSLayoutConstraint activateConstraints:@[
        [row.heightAnchor constraintEqualToConstant:58],
        [label.leadingAnchor constraintEqualToAnchor:row.leadingAnchor constant:18],
        [label.centerYAnchor constraintEqualToAnchor:row.centerYAnchor],
        [swatches.trailingAnchor constraintEqualToAnchor:row.trailingAnchor constant:-18],
        [swatches.centerYAnchor constraintEqualToAnchor:row.centerYAnchor]
    ]];
    return row;
}

- (void)confirmReset {
    TEModalSheet *sheet = [[TEModalSheet alloc] initWithTitle:@"Reset everything?"
                                                         body:@"Cleared loops, ranks and relics will be wiped. This cannot be undone."
                                                      choices:@[
        [TEChoice title:@"Wipe it" symbol:@"trash.fill" look:TEButtonLookSolid tint:[TEStyle danger] action:^{
            [[TESaveLedger shared] reset];
            [[TERelicStore shared] reset];
            [TEPreferences reset];
            [TEToast show:@"Progress reset" symbol:@"checkmark" tint:[TEStyle mint]];
        }],
        [TEChoice title:@"Keep it" symbol:@"xmark" look:TEButtonLookGhost tint:[TEStyle textMid] action:^{}]
    ]
                                                       symbol:@"exclamationmark.triangle.fill"];
    [sheet present];
}

@end

@implementation TEDailyController {
    __weak TEShellController *_shell;
    NSString *_todayKey;
}

- (instancetype)initWithShell:(TEShellController *)shell {
    self = [super initWithNibName:nil bundle:nil];
    if (self) _shell = shell;
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    NSDateFormatter *formatter = [NSDateFormatter new];
    formatter.dateFormat = @"yyyy-MM-dd";
    _todayKey = [formatter stringFromDate:[NSDate date]];
    TEAddBackdrop(self.view, [TEStyle hex:0x32131A], [TEStyle voidLow]);
    TEPageHeader *header = [[TEPageHeader alloc] initWithTitle:@"Daily Loop" subtitle:_todayKey back:^{ [self.navigationController popViewControllerAnimated:YES]; }];
    header.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:header];
    UIStackView *stats = [[UIStackView alloc] initWithArrangedSubviews:@[
        [self badge:@"Streak" value:[NSString stringWithFormat:@"%ld", (long)[TEPreferences dailyStreak]] symbol:@"flame.fill" tint:[TEStyle danger]],
        [self badge:@"Best Loops" value:([[TESaveLedger shared] recordForLevel:-1] ? [NSString stringWithFormat:@"%ld", (long)[[TESaveLedger shared] recordForLevel:-1].fewestLoops] : @"-") symbol:@"arrow.triangle.2.circlepath" tint:[TEStyle goal]]
    ]];
    stats.axis = UILayoutConstraintAxisHorizontal;
    stats.spacing = 14;
    stats.distribution = UIStackViewDistributionFillEqually;
    stats.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:stats];
    UILabel *blurb = [UILabel new];
    blurb.text = @"A single fresh map, the same for everyone today. Records stay on this device.";
    blurb.numberOfLines = 0;
    blurb.font = [TEStyle font:14 weight:UIFontWeightRegular];
    blurb.textColor = [TEStyle textMid];
    blurb.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:blurb];
    TEActionButton *play = [[TEActionButton alloc] initWithTitle:@"Enter Today's Loop" symbol:@"play.fill" look:TEButtonLookSolid tint:[TEStyle danger]];
    [play.heightAnchor constraintEqualToConstant:58].active = YES;
    play.translatesAutoresizingMaskIntoConstraints = NO;
    play.tap = ^{ [self enter]; };
    [self.view addSubview:play];
    [NSLayoutConstraint activateConstraints:@[
        [header.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor constant:8],
        [header.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:24],
        [header.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-24],
        [stats.topAnchor constraintEqualToAnchor:header.bottomAnchor constant:26],
        [stats.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:24],
        [stats.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-24],
        [blurb.topAnchor constraintEqualToAnchor:stats.bottomAnchor constant:24],
        [blurb.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:24],
        [blurb.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-24],
        [play.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:24],
        [play.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-24],
        [play.bottomAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.bottomAnchor constant:-30]
    ]];
}

- (UIView *)badge:(NSString *)title value:(NSString *)value symbol:(NSString *)symbol tint:(UIColor *)tint {
    UIView *view = [UIView new];
    view.backgroundColor = [[TEStyle hex:0x231223] colorWithAlphaComponent:0.85];
    view.layer.cornerRadius = 8;
    view.layer.borderWidth = 1;
    view.layer.borderColor = [tint colorWithAlphaComponent:0.4].CGColor;
    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:symbol]];
    icon.tintColor = tint;
    UILabel *val = [UILabel new];
    val.text = value;
    val.font = [TEStyle monoFont:28 weight:UIFontWeightBlack];
    val.textColor = [TEStyle textHigh];
    UILabel *cap = [UILabel new];
    cap.text = title;
    cap.font = [TEStyle font:12 weight:UIFontWeightSemibold];
    cap.textColor = [TEStyle textLow];
    UIStackView *col = [[UIStackView alloc] initWithArrangedSubviews:@[icon, val, cap]];
    col.axis = UILayoutConstraintAxisVertical;
    col.spacing = 3;
    col.alignment = UIStackViewAlignmentLeading;
    col.translatesAutoresizingMaskIntoConstraints = NO;
    [view addSubview:col];
    [icon.heightAnchor constraintEqualToConstant:20].active = YES;
    [NSLayoutConstraint activateConstraints:@[
        [view.heightAnchor constraintEqualToConstant:96],
        [col.leadingAnchor constraintEqualToAnchor:view.leadingAnchor constant:18],
        [col.centerYAnchor constraintEqualToAnchor:view.centerYAnchor]
    ]];
    return view;
}

- (void)enter {
    if (![[TEPreferences dailyLastKey] isEqualToString:_todayKey]) {
        [TEPreferences setDailyStreak:[TEPreferences dailyLastKey].length ? [TEPreferences dailyStreak] + 1 : 1];
        [TEPreferences setDailyLastKey:_todayKey];
    }
    TEPlayViewController *play = [[TEPlayViewController alloc] initWithLevel:[TEMapForge dailyForKey:_todayKey]];
    __weak typeof(self) weakSelf = self;
    play.exit = ^{ [weakSelf.navigationController popToViewController:weakSelf animated:YES]; };
    play.advance = ^(NSInteger nextId) { [weakSelf.navigationController popToViewController:weakSelf animated:YES]; };
    [self.navigationController pushViewController:play animated:YES];
}

@end

@implementation TELabController {
    __weak TEShellController *_shell;
    UILabel *_dial;
}

- (instancetype)initWithShell:(TEShellController *)shell {
    self = [super initWithNibName:nil bundle:nil];
    if (self) _shell = shell;
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    TEAddBackdrop(self.view, [TEStyle hex:0x111725], [TEStyle voidLow]);
    TEPageHeader *header = [[TEPageHeader alloc] initWithTitle:@"Lab" subtitle:@"Endless drift" back:^{ [self.navigationController popViewControllerAnimated:YES]; }];
    header.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:header];
    _dial = [UILabel new];
    _dial.text = [NSString stringWithFormat:@"%ld", (long)[TEPreferences labDepth]];
    _dial.font = [TEStyle monoFont:96 weight:UIFontWeightBlack];
    _dial.textColor = [TEStyle azure];
    _dial.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:_dial];
    UILabel *cap = [UILabel new];
    cap.text = @"CURRENT DEPTH";
    cap.font = [TEStyle font:13 weight:UIFontWeightHeavy];
    cap.textColor = [TEStyle textLow];
    cap.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:cap];
    TEActionButton *descend = [[TEActionButton alloc] initWithTitle:@"Descend" symbol:@"arrow.down.circle.fill" look:TEButtonLookSolid tint:[TEStyle azure]];
    [descend.heightAnchor constraintEqualToConstant:58].active = YES;
    descend.translatesAutoresizingMaskIntoConstraints = NO;
    descend.tap = ^{ [self descend]; };
    [self.view addSubview:descend];
    TEActionButton *reset = [[TEActionButton alloc] initWithTitle:@"Surface (reset to 1)" symbol:@"arrow.up" look:TEButtonLookGhost tint:[TEStyle textMid]];
    [reset.heightAnchor constraintEqualToConstant:46].active = YES;
    reset.translatesAutoresizingMaskIntoConstraints = NO;
    reset.tap = ^{
        [TEPreferences setLabDepth:1];
        self->_dial.text = @"1";
        TEHapticTick();
    };
    [self.view addSubview:reset];
    [NSLayoutConstraint activateConstraints:@[
        [header.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor constant:8],
        [header.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:24],
        [header.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-24],
        [_dial.centerYAnchor constraintEqualToAnchor:self.view.centerYAnchor constant:-30],
        [_dial.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [cap.topAnchor constraintEqualToAnchor:_dial.bottomAnchor constant:2],
        [cap.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [descend.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:24],
        [descend.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-24],
        [descend.bottomAnchor constraintEqualToAnchor:reset.topAnchor constant:-12],
        [reset.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:24],
        [reset.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-24],
        [reset.bottomAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.bottomAnchor constant:-30]
    ]];
}

- (void)descend {
    NSInteger depth = [TEPreferences labDepth];
    TEPlayViewController *play = [[TEPlayViewController alloc] initWithLevel:[TEMapForge labForDepth:depth]];
    __weak typeof(self) weakSelf = self;
    play.exit = ^{ [weakSelf.navigationController popToViewController:weakSelf animated:YES]; };
    play.advance = ^(NSInteger nextId) {
        __strong typeof(weakSelf) self = weakSelf;
        [TEPreferences setLabDepth:[TEPreferences labDepth] + 1];
        self->_dial.text = [NSString stringWithFormat:@"%ld", (long)[TEPreferences labDepth]];
        [self.navigationController popToViewController:self animated:YES];
    };
    [self.navigationController pushViewController:play animated:YES];
}

@end
