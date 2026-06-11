#import "TECampaignCatalog.h"

static TEPropSpec *P(TEFixtureKind kind, NSInteger col, NSInteger row) {
    return [TEPropSpec kind:kind col:col row:row];
}

static TEPropSpec *PC(TEFixtureKind kind, NSInteger col, NSInteger row, NSInteger channel) {
    TEPropSpec *prop = P(kind, col, row);
    prop.channel = channel;
    return prop;
}

static TEPropSpec *PN(TEFixtureKind kind, NSInteger col, NSInteger row, NSInteger channel, NSInteger need) {
    TEPropSpec *prop = PC(kind, col, row, channel);
    prop.need = need;
    return prop;
}

static TEPropSpec *PR(NSInteger col, NSInteger row, TERelicKind relic) {
    TEPropSpec *prop = P(TEFixtureKindRelic, col, row);
    prop.relic = relic;
    return prop;
}

static TEPropSpec *PP(TEFixtureKind kind, NSInteger col, NSInteger row, NSArray<NSValue *> *path) {
    TEPropSpec *prop = P(kind, col, row);
    prop.path = path;
    return prop;
}

static NSValue *C(NSInteger col, NSInteger row) {
    return TEValueFromGridCoord(TEGridCoordMake(col, row));
}

static TELevelSpec *L(NSInteger levelId,
                      NSInteger chapter,
                      NSString *title,
                      NSArray<NSString *> *rows,
                      NSInteger seconds,
                      TEGoalSpec *goal,
                      NSArray<TEPropSpec *> *props,
                      NSString *hint) {
    return [[TELevelSpec alloc] initWithId:levelId
                                   chapter:chapter
                                     title:title
                                      rows:rows
                               loopSeconds:seconds
                                      goal:goal
                                     props:props
                                      hint:hint
                                     twist:TETwistKindNone];
}

static TELevelSpec *LT(NSInteger levelId,
                       NSInteger chapter,
                       NSString *title,
                       NSArray<NSString *> *rows,
                       NSInteger seconds,
                       TEGoalSpec *goal,
                       NSArray<TEPropSpec *> *props,
                       NSString *hint,
                       TETwistKind twist) {
    return [[TELevelSpec alloc] initWithId:levelId
                                   chapter:chapter
                                     title:title
                                      rows:rows
                               loopSeconds:seconds
                                      goal:goal
                                     props:props
                                      hint:hint
                                     twist:twist];
}

@implementation TECampaignCatalog

+ (NSArray<TELevelSpec *> *)allLevels {
    static NSArray<TELevelSpec *> *levels;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSMutableArray<TELevelSpec *> *items = [NSMutableArray array];
        [items addObjectsFromArray:@[
            L(1, 1, @"First Light",
              @[@"###########",
                @"#@........#",
                @"#.........#",
                @"#.........#",
                @"#........G#",
                @"###########"],
              30, [TEGoalSpec exitGoal],
              @[PC(TEFixtureKindGate, 9, 4, 99)],
              @"Walk to the lit gate. The clock loops - that's normal."),
            L(2, 1, @"Hold This",
              @[@"###########",
                @"#@........#",
                @"#.........#",
                @"#....P....#",
                @"#.........#",
                @"#........G#",
                @"###########"],
              30, [TEGoalSpec exitGoal],
              @[PC(TEFixtureKindPlate, 5, 3, 1),
                PC(TEFixtureKindGate, 9, 5, 1)],
              @"Stand on the plate to open the gate. Let an echo hold it."),
            L(3, 1, @"Switch",
              @[@"###########",
                @"#@...#....#",
                @"#....#....#",
                @"#L...#...G#",
                @"#....#....#",
                @"#....#....#",
                @"###########"],
              30, [TEGoalSpec exitGoal],
              @[PC(TEFixtureKindLever, 1, 3, 1),
                PC(TEFixtureKindGate, 5, 3, 1),
                PC(TEFixtureKindGate, 9, 3, 99)],
              @"A lever flips the inner gate. The exit gate is already open."),
            L(4, 1, @"Two Doors",
              @[@"#############",
                @"#@..P...#...#",
                @"#.......#...#",
                @"#...P...#..G#",
                @"#.......#...#",
                @"#############"],
              45, [TEGoalSpec exitGoal],
              @[PC(TEFixtureKindPlate, 4, 1, 1),
                PC(TEFixtureKindPlate, 4, 3, 1),
                PC(TEFixtureKindGate, 8, 3, 1),
                PC(TEFixtureKindGate, 11, 3, 99)],
              @"Both plates feed one gate. One echo each, then walk through."),
            L(5, 1, @"Spark",
              @[@"###########",
                @"#@........#",
                @"#..E...E..#",
                @"#.........#",
                @"#..E...E..#",
                @"#........G#",
                @"###########"],
              45, [TEGoalSpec energyGoal:4],
              @[P(TEFixtureKindCore, 3, 2),
                P(TEFixtureKindCore, 7, 2),
                P(TEFixtureKindCore, 3, 4),
                P(TEFixtureKindCore, 7, 4),
                PC(TEFixtureKindGate, 9, 5, 99)],
              @"Collect all four cores. Tap interact next to each."),
            L(6, 1, @"Laser Lane",
              @[@"#############",
                @"#@....X....G#",
                @"#.....X.....#",
                @"#L....X.....#",
                @"#############"],
              45, [TEGoalSpec exitGoal],
              @[PC(TEFixtureKindLever, 1, 3, 1),
                PC(TEFixtureKindLaser, 5, 1, 1),
                PC(TEFixtureKindLaser, 5, 2, 1),
                PC(TEFixtureKindLaser, 5, 3, 1),
                PC(TEFixtureKindGate, 11, 1, 99)],
              @"The lever drops the laser wall. Pull it, then cross."),
        ]];
        [items addObjectsFromArray:@[
            L(7, 2, @"Hand-Me-Down",
              @[@"#############",
                @"#@..K....#..#",
                @"#........#..#",
                @"#........O.G#",
                @"#........#..#",
                @"#############"],
              45, [TEGoalSpec exitGoal],
              @[P(TEFixtureKindKey, 4, 1),
                P(TEFixtureKindLock, 9, 3),
                PC(TEFixtureKindGate, 11, 3, 99)],
              @"Carry the key to the lock. Drop a loop where you fetch it early."),
            L(8, 2, @"Mend",
              @[@"#############",
                @"#@..C...C...#",
                @"#...........#",
                @"#...C...C..G#",
                @"#############"],
              60, [TEGoalSpec repairGoal:4],
              @[P(TEFixtureKindConduit, 4, 1),
                P(TEFixtureKindConduit, 8, 1),
                P(TEFixtureKindConduit, 4, 3),
                P(TEFixtureKindConduit, 8, 3),
                PC(TEFixtureKindGate, 11, 3, 99)],
              @"Mend all four. Split the work with an echo."),
            L(9, 2, @"Held Open",
              @[@"#############",
                @"#@......#...#",
                @"#.......#...#",
                @"#..P....G..F#",
                @"#.......#...#",
                @"#############"],
              45, [TEGoalSpec exitGoal],
              @[PC(TEFixtureKindPlate, 3, 3, 1),
                PC(TEFixtureKindGate, 8, 3, 1),
                PC(TEFixtureKindGate, 11, 3, 99),
                PR(11, 1, TERelicKindCrystal)],
              @"An echo on the plate keeps the inner gate open while you slip past."),
            L(10, 2, @"Weight",
              @[@"#############",
                @"#@..........#",
                @"#....WW.....#",
                @"#....WW....G#",
                @"#...........#",
                @"#############"],
              45, [TEGoalSpec exitGoal],
              @[PN(TEFixtureKindScale, 5, 2, 1, 2),
                PN(TEFixtureKindScale, 6, 2, 1, 2),
                PN(TEFixtureKindScale, 5, 3, 1, 2),
                PN(TEFixtureKindScale, 6, 3, 1, 2),
                PC(TEFixtureKindGate, 11, 3, 99),
                PC(TEFixtureKindGate, 9, 3, 1)],
              @"The scale needs two bodies at once. Two echoes, or an echo and you."),
            L(11, 2, @"Crate Step",
              @[@"#############",
                @"#@.....B....#",
                @"#..........G#",
                @"#####.#######",
                @"#....P......#",
                @"#############"],
              60, [TEGoalSpec exitGoal],
              @[P(TEFixtureKindCrate, 6, 1),
                PC(TEFixtureKindPlate, 5, 4, 1),
                PC(TEFixtureKindGate, 11, 2, 99),
                PC(TEFixtureKindGate, 5, 3, 1)],
              @"Drop the crate on the plate so it stays pressed, then take the lower route."),
            LT(12, 2, @"Mirror Hall",
               @[@"#############",
                 @"#@..P.......#",
                 @"#...........#",
                 @"#......#...G#",
                 @"#...........#",
                 @"#############"],
               45, [TEGoalSpec exitGoal],
               @[PC(TEFixtureKindPlate, 4, 1, 1),
                 PC(TEFixtureKindGate, 11, 3, 99)],
               @"Your controls are mirrored here. Lean into it.",
               TETwistKindMirrored),
        ]];
        [items addObjectsFromArray:@[
            L(13, 3, @"Relay",
              @[@"###############",
                @"#@..P...P...#.#",
                @"#...........#.#",
                @"#...P.......G.#",
                @"#.............#",
                @"###############"],
              60, [TEGoalSpec exitGoal],
              @[PC(TEFixtureKindPlate, 4, 1, 1),
                PC(TEFixtureKindPlate, 8, 1, 1),
                PC(TEFixtureKindPlate, 4, 3, 1),
                PC(TEFixtureKindGate, 12, 3, 1),
                PC(TEFixtureKindGate, 13, 3, 99)],
              @"Three plates, one channel. Stack echoes loop by loop."),
            L(14, 3, @"Ferry",
              @[@"###############",
                @"#@............#",
                @"#.###########.#",
                @"#.#.........#.#",
                @"#...........#G#",
                @"###############"],
              60, [TEGoalSpec exitGoal],
              @[PP(TEFixtureKindGlider, 2, 3, @[C(2, 3), C(10, 3)]),
                PC(TEFixtureKindGate, 13, 4, 99)],
              @"Ride the moving platform across the pit. Timing is everything."),
            L(15, 3, @"Escort",
              @[@"###############",
                @"#@..N.......M.#",
                @"#.............#",
                @"#.....###.....#",
                @"#............G#",
                @"###############"],
              60, [TEGoalSpec escortGoal],
              @[P(TEFixtureKindNPC, 4, 1),
                P(TEFixtureKindMark, 11, 1),
                PC(TEFixtureKindGate, 13, 4, 99)],
              @"Pick up the drone and carry it to its mark."),
            L(16, 3, @"Series",
              @[@"###############",
                @"#@..C..#..C...#",
                @"#......#......#",
                @"#L.....#.....G#",
                @"#......#......#",
                @"###############"],
              60, [TEGoalSpec repairGoal:2],
              @[PC(TEFixtureKindLever, 1, 3, 1),
                PC(TEFixtureKindGate, 7, 3, 1),
                P(TEFixtureKindConduit, 4, 1),
                P(TEFixtureKindConduit, 10, 1),
                PC(TEFixtureKindGate, 13, 3, 99)],
              @"The far conduit sits behind a lever-gate. Hold the lever-loop, mend both."),
            L(17, 3, @"Sync Three",
              @[@"###############",
                @"#@....S.......#",
                @"#.............#",
                @"#..S.......S..#",
                @"#............G#",
                @"###############"],
              60, [TEGoalSpec syncGoal:3],
              @[P(TEFixtureKindSyncPad, 5, 1),
                P(TEFixtureKindSyncPad, 3, 3),
                P(TEFixtureKindSyncPad, 10, 3),
                PC(TEFixtureKindGate, 13, 4, 99)],
              @"All three pads must be lit in the same instant."),
            L(18, 3, @"Lift Off",
              @[@"###############",
                @"#@..........#G#",
                @"#.#########.#.#",
                @"#.#.......#.#.#",
                @"#.#.......#L#.#",
                @"###############"],
              60, [TEGoalSpec exitGoal],
              @[PP(TEFixtureKindLift, 11, 1, @[C(11, 1), C(11, 4)]),
                PC(TEFixtureKindLever, 10, 4, 1),
                PC(TEFixtureKindGate, 13, 1, 99)],
              @"Time the lift. It cycles with the loop clock."),
        ]];
        [items addObjectsFromArray:@[
            L(19, 4, @"Stay Behind",
              @[@"###############",
                @"#@.....P......#",
                @"#.............#",
                @"#......#......#",
                @"#......G.....F#",
                @"###############"],
              45, [TEGoalSpec exitGoal],
              @[PC(TEFixtureKindPlate, 6, 1, 1),
                PC(TEFixtureKindGate, 6, 4, 1),
                PC(TEFixtureKindGate, 13, 4, 99),
                PR(1, 4, TERelicKindAncient)],
              @"Some plates only matter if a body never leaves them. Spend an echo."),
            L(20, 4, @"Chrono Lock",
              @[@"###############",
                @"#@....H.......#",
                @"#.............#",
                @"#......#.....G#",
                @"#.............#",
                @"###############"],
              45, [TEGoalSpec exitGoal],
              @[PN(TEFixtureKindChrono, 5, 1, 1, 3),
                PC(TEFixtureKindGate, 7, 3, 1),
                PC(TEFixtureKindGate, 13, 3, 99)],
              @"The chrono-lock needs touches at three different moments of the loop."),
            LT(21, 4, @"Rewind",
               @[@"###############",
                 @"#@...K....#...#",
                 @"#.........#...#",
                 @"#.........O..G#",
                 @"###############"],
               45, [TEGoalSpec exitGoal],
               @[P(TEFixtureKindKey, 4, 1),
                 P(TEFixtureKindLock, 9, 3),
                 PC(TEFixtureKindGate, 13, 3, 99)],
               @"Echoes here replay backwards. Plan the path in reverse.",
               TETwistKindRewind),
            LT(22, 4, @"In The Dark",
               @[@"###############",
                 @"#@....P.......#",
                 @"#.............#",
                 @"#.....#......G#",
                 @"#.............#",
                 @"###############"],
               60, [TEGoalSpec exitGoal],
               @[PC(TEFixtureKindPlate, 5, 1, 1),
                 PC(TEFixtureKindGate, 13, 3, 99),
                 PC(TEFixtureKindGate, 6, 3, 1),
                 PR(1, 1, TERelicKindFragment)],
               @"You can only see near your echoes. Light the way by leaving them behind.",
               TETwistKindGloom),
            L(23, 4, @"Two Keys",
              @[@"#################",
                @"#@..K......#....#",
                @"#..........#....#",
                @"#...K......O...G#",
                @"#..........#....#",
                @"#################"],
              60, [TEGoalSpec exitGoal],
              @[P(TEFixtureKindKey, 4, 1),
                P(TEFixtureKindKey, 4, 3),
                P(TEFixtureKindLock, 11, 3),
                PC(TEFixtureKindGate, 15, 3, 99),
                PR(1, 4, TERelicKindCrystal)],
              @"Only one key fits - but which echo carries it matters. Try both runs."),
            L(24, 4, @"Last Echo",
              @[@"#################",
                @"#@...P....P.....#",
                @"#...............#",
                @"#......#.#......#",
                @"#..P........G..F#",
                @"#################"],
              60, [TEGoalSpec exitGoal],
              @[PC(TEFixtureKindPlate, 4, 1, 1),
                PC(TEFixtureKindPlate, 9, 1, 1),
                PC(TEFixtureKindPlate, 3, 4, 1),
                PC(TEFixtureKindGate, 11, 4, 1),
                PC(TEFixtureKindGate, 15, 4, 99),
                PR(15, 1, TERelicKindAncient)],
              @"Three plates, three sacrifices, one survivor walks out."),
        ]];
        levels = [items copy];
    });
    return levels;
}

+ (TELevelSpec *)levelWithId:(NSInteger)levelId {
    for (TELevelSpec *level in [self allLevels]) {
        if (level.levelId == levelId) return [level copy];
    }
    return nil;
}

+ (NSArray<TELevelSpec *> *)levelsInChapter:(NSInteger)chapter {
    NSMutableArray<TELevelSpec *> *result = [NSMutableArray array];
    for (TELevelSpec *level in [self allLevels]) {
        if (level.chapter == chapter) [result addObject:[level copy]];
    }
    return result;
}

+ (NSArray<NSNumber *> *)chapters {
    NSMutableOrderedSet<NSNumber *> *set = [NSMutableOrderedSet orderedSet];
    for (TELevelSpec *level in [self allLevels]) {
        [set addObject:@(level.chapter)];
    }
    return set.array;
}

+ (NSString *)titleForChapter:(NSInteger)chapter {
    switch (chapter) {
        case 1: return @"Time Surfaces";
        case 2: return @"Two of You";
        case 3: return @"The Relay";
        case 4: return @"What It Costs";
        default: return @"Drift";
    }
}

@end

typedef struct {
    uint64_t state;
} TESplitmix;

static uint64_t TENext(TESplitmix *rng) {
    rng->state += 0x9E3779B97F4A7C15ULL;
    uint64_t z = rng->state;
    z = (z ^ (z >> 30)) * 0xBF58476D1CE4E5B9ULL;
    z = (z ^ (z >> 27)) * 0x94D049BB133111EBULL;
    return z ^ (z >> 31);
}

static NSInteger TERandRange(TESplitmix *rng, NSInteger upperInclusive) {
    if (upperInclusive <= 0) return 0;
    return (NSInteger)(TENext(rng) % (uint64_t)(upperInclusive + 1));
}

static BOOL TERandBool(TESplitmix *rng) {
    return (TENext(rng) & 1ULL) == 1ULL;
}

static uint64_t TEHashString(NSString *string) {
    uint64_t h = 1469598103934665603ULL;
    NSData *data = [string dataUsingEncoding:NSUTF8StringEncoding] ?: [NSData data];
    const uint8_t *bytes = data.bytes;
    for (NSUInteger i = 0; i < data.length; i++) {
        h = (h ^ bytes[i]) * 1099511628211ULL;
    }
    return h;
}

@implementation TEMapForge

+ (TELevelSpec *)dailyForKey:(NSString *)key {
    NSString *safeKey = key.length ? key : @"daily";
    return [self makeWithSeed:TEHashString(safeKey)
                      levelId:-1
                        title:[NSString stringWithFormat:@"Daily - %@", safeKey]
                         tier:2];
}

+ (TELevelSpec *)labForDepth:(NSInteger)depth {
    NSInteger d = MAX(1, depth);
    return [self makeWithSeed:(uint64_t)d * 2654435761ULL
                      levelId:-1000 - d
                        title:[NSString stringWithFormat:@"Drift %ld", (long)d]
                         tier:MIN(4, 1 + d / 3)];
}

+ (TELevelSpec *)makeWithSeed:(uint64_t)seed levelId:(NSInteger)levelId title:(NSString *)title tier:(NSInteger)tier {
    TESplitmix rng = { seed };
    NSInteger width = 11 + TERandRange(&rng, 2) * 2;
    NSInteger height = 7 + TERandRange(&rng, 1) * 2;
    NSMutableArray<NSString *> *rows = [NSMutableArray array];
    for (NSInteger r = 0; r < height; r++) {
        if (r == 0 || r == height - 1) {
            [rows addObject:[@"" stringByPaddingToLength:width withString:@"#" startingAtIndex:0]];
        } else {
            NSMutableString *line = [NSMutableString stringWithString:@"#"];
            for (NSInteger c = 0; c < width - 2; c++) [line appendString:@"."];
            [line appendString:@"#"];
            if (r % 2 == 0) {
                NSMutableArray<NSString *> *chars = [NSMutableArray array];
                for (NSUInteger i = 0; i < line.length; i++) {
                    [chars addObject:[line substringWithRange:NSMakeRange(i, 1)]];
                }
                for (NSInteger c = 3; c < width - 3; c += 3) {
                    if (TERandBool(&rng)) chars[(NSUInteger)c] = @"#";
                }
                line = [[chars componentsJoinedByString:@""] mutableCopy];
            }
            [rows addObject:line];
        }
    }
    NSMutableArray<NSString *> *chars = [NSMutableArray array];
    NSString *rowOne = rows[1];
    for (NSUInteger i = 0; i < rowOne.length; i++) [chars addObject:[rowOne substringWithRange:NSMakeRange(i, 1)]];
    chars[1] = @"@";
    rows[1] = [chars componentsJoinedByString:@""];

    NSMutableArray<TEPropSpec *> *props = [NSMutableArray array];
    NSInteger plateCount = MAX(1, tier);
    for (NSInteger i = 0; i < plateCount; i++) {
        NSInteger pc = 2 + i * 2;
        NSInteger pr = 1 + (i % (height - 2));
        if (pc < width - 1) [props addObject:PC(TEFixtureKindPlate, pc, pr, 1)];
    }
    [props addObject:PC(TEFixtureKindGate, width - 2, height - 2, 99)];
    if (tier >= 2) [props addObject:PC(TEFixtureKindGate, width - 4, height - 2, 1)];
    if (tier >= 3) {
        for (NSInteger i = 0; i < 2; i++) {
            NSInteger cc = 3 + i * 4;
            if (cc < width - 2) [props addObject:P(TEFixtureKindCore, cc, height - 3)];
        }
    }
    NSInteger coreCount = 0;
    for (TEPropSpec *prop in props) {
        if (prop.kind == TEFixtureKindCore) coreCount += 1;
    }
    TEGoalSpec *goal = coreCount > 0 ? [TEGoalSpec energyGoal:MIN(2, coreCount)] : [TEGoalSpec exitGoal];
    NSInteger seconds[] = {30, 45, 60, 60};
    NSInteger index = MIN(MAX(tier, 1), 4) - 1;
    return [[TELevelSpec alloc] initWithId:levelId
                                   chapter:tier
                                     title:title
                                      rows:rows
                               loopSeconds:seconds[index]
                                      goal:goal
                                     props:props
                                      hint:@"A fresh configuration. Read it, then loop."
                                     twist:TETwistKindNone];
}

@end
