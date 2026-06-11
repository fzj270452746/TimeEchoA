#import <Foundation/Foundation.h>
#import "TEModels.h"

@interface TELevelRecord : NSObject <NSSecureCoding>
@property (nonatomic) NSInteger bestScore;
@property (nonatomic, copy) NSString *bestRank;
@property (nonatomic) NSInteger fewestLoops;
@property (nonatomic) NSTimeInterval fastest;
@property (nonatomic) BOOL cleared;
@end

@interface TESaveLedger : NSObject
@property (nonatomic, readonly) NSDictionary<NSNumber *, TELevelRecord *> *records;
+ (instancetype)shared;
- (TELevelRecord *)recordForLevel:(NSInteger)levelId;
- (BOOL)isCleared:(NSInteger)levelId;
- (NSInteger)frontier;
- (void)recordClear:(TEClearReport *)report;
- (void)reset;
@end

@interface TERelicStore : NSObject
@property (nonatomic, readonly) NSSet<NSString *> *found;
+ (instancetype)shared;
- (BOOL)hasRelicAtLevel:(NSInteger)levelId kind:(TERelicKind)kind;
- (void)collectRelicAtLevel:(NSInteger)levelId kind:(TERelicKind)kind;
- (NSInteger)countForKind:(TERelicKind)kind;
- (NSInteger)total;
- (void)reset;
@end

@interface TEPreferences : NSObject
+ (BOOL)soundEnabled;
+ (void)setSoundEnabled:(BOOL)enabled;
+ (BOOL)hapticsEnabled;
+ (void)setHapticsEnabled:(BOOL)enabled;
+ (BOOL)hintsEnabled;
+ (void)setHintsEnabled:(BOOL)enabled;
+ (NSString *)skin;
+ (void)setSkin:(NSString *)skin;
+ (NSInteger)dailyStreak;
+ (void)setDailyStreak:(NSInteger)streak;
+ (NSString *)dailyLastKey;
+ (void)setDailyLastKey:(NSString *)key;
+ (NSInteger)labDepth;
+ (void)setLabDepth:(NSInteger)depth;
+ (void)reset;
@end
