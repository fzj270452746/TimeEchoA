#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

typedef NS_ENUM(NSInteger, TECarryItem) {
    TECarryItemNone = 0,
    TECarryItemKey,
    TECarryItemCrate,
    TECarryItemSpark
};

typedef NS_ENUM(NSInteger, TERelicKind) {
    TERelicKindFragment = 0,
    TERelicKindCrystal,
    TERelicKindAncient
};

typedef NS_ENUM(NSInteger, TEGoalKind) {
    TEGoalKindExit = 0,
    TEGoalKindEnergy,
    TEGoalKindRepair,
    TEGoalKindEscort,
    TEGoalKindSync
};

typedef NS_ENUM(NSInteger, TEFixtureKind) {
    TEFixtureKindPlate = 0,
    TEFixtureKindLever,
    TEFixtureKindGate,
    TEFixtureKindLaser,
    TEFixtureKindGlider,
    TEFixtureKindLift,
    TEFixtureKindConduit,
    TEFixtureKindScale,
    TEFixtureKindSpan,
    TEFixtureKindChrono,
    TEFixtureKindCore,
    TEFixtureKindCrate,
    TEFixtureKindKey,
    TEFixtureKindLock,
    TEFixtureKindNPC,
    TEFixtureKindMark,
    TEFixtureKindSyncPad,
    TEFixtureKindRelic
};

typedef NS_ENUM(NSInteger, TETwistKind) {
    TETwistKindNone = 0,
    TETwistKindMirrored,
    TETwistKindRewind,
    TETwistKindGloom
};

typedef struct {
    NSInteger col;
    NSInteger row;
} TEGridCoord;

typedef struct {
    float dx;
    float dy;
    BOOL act;
} TETickFrame;

NS_INLINE TEGridCoord TEGridCoordMake(NSInteger col, NSInteger row) {
    TEGridCoord coord;
    coord.col = col;
    coord.row = row;
    return coord;
}

NS_INLINE BOOL TEGridCoordEqual(TEGridCoord a, TEGridCoord b) {
    return a.col == b.col && a.row == b.row;
}

NS_INLINE NSString *TEGridCoordKey(TEGridCoord coord) {
    return [NSString stringWithFormat:@"%ld:%ld", (long)coord.col, (long)coord.row];
}

NS_INLINE NSValue *TEValueFromGridCoord(TEGridCoord coord) {
    return [NSValue value:&coord withObjCType:@encode(TEGridCoord)];
}

NS_INLINE TEGridCoord TEGridCoordFromValue(NSValue *value) {
    TEGridCoord coord = TEGridCoordMake(0, 0);
    [value getValue:&coord];
    return coord;
}

NS_INLINE TETickFrame TETickFrameMake(float dx, float dy, BOOL act) {
    TETickFrame frame;
    frame.dx = dx;
    frame.dy = dy;
    frame.act = act;
    return frame;
}

NS_INLINE TETickFrame TETickFrameIdle(void) {
    return TETickFrameMake(0, 0, NO);
}

NS_INLINE NSValue *TEValueFromTickFrame(TETickFrame frame) {
    return [NSValue value:&frame withObjCType:@encode(TETickFrame)];
}

NS_INLINE TETickFrame TETickFrameFromValue(NSValue *value) {
    TETickFrame frame = TETickFrameIdle();
    [value getValue:&frame];
    return frame;
}

CGFloat TELerp(CGFloat a, CGFloat b, CGFloat t);
NSString *TECarrySymbol(TECarryItem item);
NSString *TERelicKey(TERelicKind kind);
NSString *TERelicSymbol(TERelicKind kind);
NSString *TERelicTitle(TERelicKind kind);
NSString *TERankFromScore(NSInteger score);

@interface TEGoalSpec : NSObject <NSCopying>
@property (nonatomic) TEGoalKind kind;
@property (nonatomic) NSInteger count;
+ (instancetype)exitGoal;
+ (instancetype)energyGoal:(NSInteger)count;
+ (instancetype)repairGoal:(NSInteger)count;
+ (instancetype)escortGoal;
+ (instancetype)syncGoal:(NSInteger)count;
- (NSString *)caption;
@end

@interface TEPropSpec : NSObject <NSCopying>
@property (nonatomic) TEFixtureKind kind;
@property (nonatomic) NSInteger col;
@property (nonatomic) NSInteger row;
@property (nonatomic) NSInteger channel;
@property (nonatomic) NSInteger need;
@property (nonatomic, copy) NSArray<NSValue *> *path;
@property (nonatomic) NSInteger windowStart;
@property (nonatomic) NSInteger windowEnd;
@property (nonatomic) TERelicKind relic;
+ (instancetype)kind:(TEFixtureKind)kind col:(NSInteger)col row:(NSInteger)row;
@end

@interface TELevelSpec : NSObject <NSCopying>
@property (nonatomic) NSInteger levelId;
@property (nonatomic) NSInteger chapter;
@property (nonatomic, copy) NSString *title;
@property (nonatomic, copy) NSArray<NSString *> *rows;
@property (nonatomic) NSInteger loopSeconds;
@property (nonatomic, strong) TEGoalSpec *goal;
@property (nonatomic, copy) NSArray<TEPropSpec *> *props;
@property (nonatomic, copy) NSString *hint;
@property (nonatomic) TETwistKind twist;
- (instancetype)initWithId:(NSInteger)levelId
                   chapter:(NSInteger)chapter
                     title:(NSString *)title
                      rows:(NSArray<NSString *> *)rows
               loopSeconds:(NSInteger)loopSeconds
                      goal:(TEGoalSpec *)goal
                     props:(NSArray<TEPropSpec *> *)props
                      hint:(NSString *)hint
                     twist:(TETwistKind)twist NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;
@end

@interface TEClearReport : NSObject
@property (nonatomic) NSInteger levelId;
@property (nonatomic) NSInteger loopsUsed;
@property (nonatomic) NSInteger loopBudget;
@property (nonatomic) NSTimeInterval seconds;
@property (nonatomic) NSTimeInterval parSeconds;
@property (nonatomic) NSInteger relicsFound;
@property (nonatomic) NSInteger relicsTotal;
@property (nonatomic) NSInteger actions;
@property (nonatomic) NSInteger parActions;
- (NSInteger)score;
- (NSString *)rank;
@end
