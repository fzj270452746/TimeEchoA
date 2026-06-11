#import <Foundation/Foundation.h>
#import "TEModels.h"

@interface TECampaignCatalog : NSObject
+ (NSArray<TELevelSpec *> *)allLevels;
+ (TELevelSpec *)levelWithId:(NSInteger)levelId;
+ (NSArray<TELevelSpec *> *)levelsInChapter:(NSInteger)chapter;
+ (NSArray<NSNumber *> *)chapters;
+ (NSString *)titleForChapter:(NSInteger)chapter;
@end

@interface TEMapForge : NSObject
+ (TELevelSpec *)dailyForKey:(NSString *)key;
+ (TELevelSpec *)labForDepth:(NSInteger)depth;
@end
