#import "TEStores.h"

static NSString *TEApplicationSupportPath(NSString *filename) {
    NSURL *dir = [[NSFileManager defaultManager] URLsForDirectory:NSApplicationSupportDirectory
                                                        inDomains:NSUserDomainMask].firstObject;
    [[NSFileManager defaultManager] createDirectoryAtURL:dir withIntermediateDirectories:YES attributes:nil error:nil];
    return [dir URLByAppendingPathComponent:filename].path;
}

static NSString *TEDocumentsPath(NSString *filename) {
    NSURL *dir = [[NSFileManager defaultManager] URLsForDirectory:NSDocumentDirectory
                                                        inDomains:NSUserDomainMask].firstObject;
    return [dir URLByAppendingPathComponent:filename].path;
}

@implementation TELevelRecord

+ (BOOL)supportsSecureCoding {
    return YES;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _bestScore = 0;
        _bestRank = @"C";
        _fewestLoops = NSIntegerMax;
        _fastest = DBL_MAX;
        _cleared = NO;
    }
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    self = [super init];
    if (self) {
        _bestScore = [coder decodeIntegerForKey:@"bestScore"];
        _bestRank = [coder decodeObjectOfClass:NSString.class forKey:@"bestRank"] ?: @"C";
        _fewestLoops = [coder decodeIntegerForKey:@"fewestLoops"];
        if (_fewestLoops <= 0) _fewestLoops = NSIntegerMax;
        _fastest = [coder decodeDoubleForKey:@"fastest"];
        if (_fastest <= 0) _fastest = DBL_MAX;
        _cleared = [coder decodeBoolForKey:@"cleared"];
    }
    return self;
}

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeInteger:self.bestScore forKey:@"bestScore"];
    [coder encodeObject:self.bestRank forKey:@"bestRank"];
    [coder encodeInteger:self.fewestLoops forKey:@"fewestLoops"];
    [coder encodeDouble:self.fastest forKey:@"fastest"];
    [coder encodeBool:self.cleared forKey:@"cleared"];
}

@end

@implementation TESaveLedger {
    NSMutableDictionary<NSNumber *, TELevelRecord *> *_mutableRecords;
    NSString *_path;
}

+ (instancetype)shared {
    static TESaveLedger *shared;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        shared = [[TESaveLedger alloc] initPrivate];
    });
    return shared;
}

- (instancetype)initPrivate {
    self = [super init];
    if (self) {
        _path = TEApplicationSupportPath(@"te-ledger.archive");
        _mutableRecords = [NSMutableDictionary dictionary];
        [self load];
    }
    return self;
}

- (NSDictionary<NSNumber *,TELevelRecord *> *)records {
    return [_mutableRecords copy];
}

- (TELevelRecord *)recordForLevel:(NSInteger)levelId {
    return _mutableRecords[@(levelId)];
}

- (BOOL)isCleared:(NSInteger)levelId {
    return [self recordForLevel:levelId].cleared;
}

- (NSInteger)frontier {
    NSInteger highest = 0;
    for (NSNumber *key in _mutableRecords) {
        TELevelRecord *record = _mutableRecords[key];
        if (record.cleared && key.integerValue > highest) highest = key.integerValue;
    }
    return highest + 1;
}

- (void)recordClear:(TEClearReport *)report {
    if (!report) return;
    NSNumber *key = @(report.levelId);
    TELevelRecord *record = _mutableRecords[key] ?: [TELevelRecord new];
    record.cleared = YES;
    NSInteger score = [report score];
    if (score > record.bestScore) {
        record.bestScore = score;
        record.bestRank = [report rank];
    }
    record.fewestLoops = MIN(record.fewestLoops, report.loopsUsed);
    record.fastest = MIN(record.fastest, report.seconds);
    _mutableRecords[key] = record;
    [self flush];
}

- (void)reset {
    [_mutableRecords removeAllObjects];
    [[NSFileManager defaultManager] removeItemAtPath:_path error:nil];
}

- (void)load {
    NSData *data = [NSData dataWithContentsOfFile:_path];
    if (!data) return;
    NSSet *classes = [NSSet setWithObjects:NSDictionary.class, NSNumber.class, TELevelRecord.class, NSString.class, nil];
    NSDictionary *decoded = [NSKeyedUnarchiver unarchivedObjectOfClasses:classes fromData:data error:nil];
    if ([decoded isKindOfClass:NSDictionary.class]) {
        [_mutableRecords addEntriesFromDictionary:decoded];
    }
}

- (void)flush {
    NSData *data = [NSKeyedArchiver archivedDataWithRootObject:_mutableRecords requiringSecureCoding:YES error:nil];
    [data writeToFile:_path atomically:YES];
}

@end

@implementation TERelicStore {
    NSMutableSet<NSString *> *_mutableFound;
    NSString *_path;
}

+ (instancetype)shared {
    static TERelicStore *shared;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        shared = [[TERelicStore alloc] initPrivate];
    });
    return shared;
}

- (instancetype)initPrivate {
    self = [super init];
    if (self) {
        _path = TEDocumentsPath(@"te-relics.plist");
        NSArray *items = [NSArray arrayWithContentsOfFile:_path];
        _mutableFound = [NSMutableSet setWithArray:items ?: @[]];
    }
    return self;
}

- (NSSet<NSString *> *)found {
    return [_mutableFound copy];
}

- (NSString *)tagForLevel:(NSInteger)levelId kind:(TERelicKind)kind {
    return [NSString stringWithFormat:@"%ld:%@", (long)levelId, TERelicKey(kind)];
}

- (BOOL)hasRelicAtLevel:(NSInteger)levelId kind:(TERelicKind)kind {
    return [_mutableFound containsObject:[self tagForLevel:levelId kind:kind]];
}

- (void)collectRelicAtLevel:(NSInteger)levelId kind:(TERelicKind)kind {
    [_mutableFound addObject:[self tagForLevel:levelId kind:kind]];
    [self flush];
}

- (NSInteger)countForKind:(TERelicKind)kind {
    NSString *suffix = [NSString stringWithFormat:@":%@", TERelicKey(kind)];
    NSInteger count = 0;
    for (NSString *tag in _mutableFound) {
        if ([tag hasSuffix:suffix]) count += 1;
    }
    return count;
}

- (NSInteger)total {
    return _mutableFound.count;
}

- (void)reset {
    [_mutableFound removeAllObjects];
    [[NSFileManager defaultManager] removeItemAtPath:_path error:nil];
}

- (void)flush {
    [[_mutableFound allObjects] writeToFile:_path atomically:YES];
}

@end

@implementation TEPreferences

+ (NSUserDefaults *)defaults {
    return NSUserDefaults.standardUserDefaults;
}

+ (BOOL)boolForKey:(NSString *)key fallback:(BOOL)fallback {
    id value = [[self defaults] objectForKey:key];
    return value ? [[self defaults] boolForKey:key] : fallback;
}

+ (NSString *)stringForKey:(NSString *)key fallback:(NSString *)fallback {
    return [[self defaults] stringForKey:key] ?: fallback;
}

+ (NSInteger)integerForKey:(NSString *)key fallback:(NSInteger)fallback {
    id value = [[self defaults] objectForKey:key];
    return value ? [[self defaults] integerForKey:key] : fallback;
}

+ (BOOL)soundEnabled { return [self boolForKey:@"sound.on" fallback:YES]; }
+ (void)setSoundEnabled:(BOOL)enabled { [[self defaults] setBool:enabled forKey:@"sound.on"]; }
+ (BOOL)hapticsEnabled { return [self boolForKey:@"haptics.on" fallback:YES]; }
+ (void)setHapticsEnabled:(BOOL)enabled { [[self defaults] setBool:enabled forKey:@"haptics.on"]; }
+ (BOOL)hintsEnabled { return [self boolForKey:@"guides.on" fallback:YES]; }
+ (void)setHintsEnabled:(BOOL)enabled { [[self defaults] setBool:enabled forKey:@"guides.on"]; }
+ (NSString *)skin { return [self stringForKey:@"skin" fallback:@"azure"]; }
+ (void)setSkin:(NSString *)skin { [[self defaults] setObject:skin ?: @"azure" forKey:@"skin"]; }
+ (NSInteger)dailyStreak { return [self integerForKey:@"daily.streak" fallback:0]; }
+ (void)setDailyStreak:(NSInteger)streak { [[self defaults] setInteger:streak forKey:@"daily.streak"]; }
+ (NSString *)dailyLastKey { return [self stringForKey:@"daily.lastKey" fallback:@""]; }
+ (void)setDailyLastKey:(NSString *)key { [[self defaults] setObject:key ?: @"" forKey:@"daily.lastKey"]; }
+ (NSInteger)labDepth { return MAX(1, [self integerForKey:@"lab.depth" fallback:1]); }
+ (void)setLabDepth:(NSInteger)depth { [[self defaults] setInteger:MAX(1, depth) forKey:@"lab.depth"]; }

+ (void)reset {
    NSArray<NSString *> *keys = @[@"sound.on", @"haptics.on", @"guides.on", @"skin",
                                  @"daily.streak", @"daily.lastKey", @"lab.depth"];
    for (NSString *key in keys) {
        [[self defaults] removeObjectForKey:key];
    }
}

@end
