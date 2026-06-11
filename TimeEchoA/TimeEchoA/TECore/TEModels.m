#import "TEModels.h"

CGFloat TELerp(CGFloat a, CGFloat b, CGFloat t) {
    return a + (b - a) * t;
}

NSString *TECarrySymbol(TECarryItem item) {
    switch (item) {
        case TECarryItemKey: return @"key.fill";
        case TECarryItemCrate: return @"shippingbox.fill";
        case TECarryItemSpark: return @"bolt.fill";
        default: return @"circle";
    }
}

NSString *TERelicKey(TERelicKind kind) {
    switch (kind) {
        case TERelicKindCrystal: return @"crystal";
        case TERelicKindAncient: return @"ancient";
        case TERelicKindFragment:
        default: return @"fragment";
    }
}

NSString *TERelicSymbol(TERelicKind kind) {
    switch (kind) {
        case TERelicKindCrystal: return @"hexagon.fill";
        case TERelicKindAncient: return @"sparkles";
        case TERelicKindFragment:
        default: return @"puzzlepiece.fill";
    }
}

NSString *TERelicTitle(TERelicKind kind) {
    switch (kind) {
        case TERelicKindCrystal: return @"Time Crystal";
        case TERelicKindAncient: return @"Ancient Echo";
        case TERelicKindFragment:
        default: return @"Memory Fragment";
    }
}

NSString *TERankFromScore(NSInteger score) {
    if (score >= 96) return @"SSS";
    if (score >= 90) return @"SS";
    if (score >= 82) return @"S";
    if (score >= 70) return @"A";
    if (score >= 55) return @"B";
    return @"C";
}

@implementation TEGoalSpec

+ (instancetype)exitGoal {
    TEGoalSpec *goal = [TEGoalSpec new];
    goal.kind = TEGoalKindExit;
    goal.count = 1;
    return goal;
}

+ (instancetype)energyGoal:(NSInteger)count {
    TEGoalSpec *goal = [TEGoalSpec new];
    goal.kind = TEGoalKindEnergy;
    goal.count = MAX(1, count);
    return goal;
}

+ (instancetype)repairGoal:(NSInteger)count {
    TEGoalSpec *goal = [TEGoalSpec new];
    goal.kind = TEGoalKindRepair;
    goal.count = MAX(1, count);
    return goal;
}

+ (instancetype)escortGoal {
    TEGoalSpec *goal = [TEGoalSpec new];
    goal.kind = TEGoalKindEscort;
    goal.count = 1;
    return goal;
}

+ (instancetype)syncGoal:(NSInteger)count {
    TEGoalSpec *goal = [TEGoalSpec new];
    goal.kind = TEGoalKindSync;
    goal.count = MAX(1, count);
    return goal;
}

- (NSString *)caption {
    switch (self.kind) {
        case TEGoalKindEnergy:
            return [NSString stringWithFormat:@"Collect %ld cores", (long)self.count];
        case TEGoalKindRepair:
            return [NSString stringWithFormat:@"Mend %ld devices", (long)self.count];
        case TEGoalKindEscort:
            return @"Escort the drone";
        case TEGoalKindSync:
            return [NSString stringWithFormat:@"Hold %ld pads", (long)self.count];
        case TEGoalKindExit:
        default:
            return @"Reach the gate";
    }
}

- (id)copyWithZone:(NSZone *)zone {
    TEGoalSpec *copy = [[TEGoalSpec allocWithZone:zone] init];
    copy.kind = self.kind;
    copy.count = self.count;
    return copy;
}

@end

@implementation TEPropSpec

+ (instancetype)kind:(TEFixtureKind)kind col:(NSInteger)col row:(NSInteger)row {
    TEPropSpec *prop = [TEPropSpec new];
    prop.kind = kind;
    prop.col = col;
    prop.row = row;
    prop.channel = 0;
    prop.need = 1;
    prop.path = @[];
    prop.windowStart = 0;
    prop.windowEnd = 0;
    prop.relic = TERelicKindFragment;
    return prop;
}

- (id)copyWithZone:(NSZone *)zone {
    TEPropSpec *copy = [[TEPropSpec allocWithZone:zone] init];
    copy.kind = self.kind;
    copy.col = self.col;
    copy.row = self.row;
    copy.channel = self.channel;
    copy.need = self.need;
    copy.path = [[NSArray alloc] initWithArray:self.path copyItems:YES];
    copy.windowStart = self.windowStart;
    copy.windowEnd = self.windowEnd;
    copy.relic = self.relic;
    return copy;
}

@end

@implementation TELevelSpec

- (instancetype)initWithId:(NSInteger)levelId
                   chapter:(NSInteger)chapter
                     title:(NSString *)title
                      rows:(NSArray<NSString *> *)rows
               loopSeconds:(NSInteger)loopSeconds
                      goal:(TEGoalSpec *)goal
                     props:(NSArray<TEPropSpec *> *)props
                      hint:(NSString *)hint
                     twist:(TETwistKind)twist {
    self = [super init];
    if (self) {
        _levelId = levelId;
        _chapter = chapter;
        _title = [title copy];
        _rows = [rows copy];
        _loopSeconds = loopSeconds;
        _goal = [goal copy];
        _props = [[NSArray alloc] initWithArray:props copyItems:YES];
        _hint = [hint copy] ?: @"";
        _twist = twist;
    }
    return self;
}

- (id)copyWithZone:(NSZone *)zone {
    TELevelSpec *copy = [[TELevelSpec allocWithZone:zone] initWithId:self.levelId
                                                              chapter:self.chapter
                                                                title:self.title
                                                                 rows:self.rows
                                                          loopSeconds:self.loopSeconds
                                                                 goal:self.goal
                                                                props:self.props
                                                                 hint:self.hint
                                                                twist:self.twist];
    return copy;
}

@end

@implementation TEClearReport

- (NSInteger)score {
    double timeScore = [self clamp:self.parSeconds / MAX(self.seconds, 0.5)] * 0.30;
    double loopScore = [self clamp:(double)self.loopBudget / (double)MAX(self.loopsUsed, 1)] * 0.40;
    double collectScore = self.relicsTotal == 0 ? 1.0 : ((double)self.relicsFound / (double)self.relicsTotal);
    collectScore *= 0.20;
    double actionScore = [self clamp:(double)self.parActions / (double)MAX(self.actions, 1)] * 0.10;
    return (NSInteger)llround((timeScore + loopScore + collectScore + actionScore) * 100.0);
}

- (NSString *)rank {
    return TERankFromScore([self score]);
}

- (double)clamp:(double)value {
    return MIN(MAX(value, 0.0), 1.0);
}

@end
