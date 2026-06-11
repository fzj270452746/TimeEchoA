#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import "TEModels.h"
#import "TEEventHub.h"

typedef NS_ENUM(NSInteger, TECellKind) {
    TECellKindFloor = 0,
    TECellKindWall,
    TECellKindBlank
};

@interface TEGridMap : NSObject
@property (nonatomic, readonly) NSInteger cols;
@property (nonatomic, readonly) NSInteger rows;
@property (nonatomic, readonly) TEGridCoord spawn;
- (instancetype)initWithRows:(NSArray<NSString *> *)rows props:(NSArray<TEPropSpec *> *)props NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithRows:(NSArray<NSString *> *)rows;
- (instancetype)init NS_UNAVAILABLE;
- (TECellKind)cellAtCol:(NSInteger)col row:(NSInteger)row;
- (BOOL)isWallAtCol:(NSInteger)col row:(NSInteger)row;
- (CGPoint)centerForCoord:(TEGridCoord)coord;
@end

@interface TEThingView : NSObject
@property (nonatomic) NSInteger thingId;
@property (nonatomic) TEFixtureKind kind;
@property (nonatomic) BOOL on;
@property (nonatomic) BOOL live;
@property (nonatomic) CGPoint position;
@property (nonatomic) BOOL carried;
@property (nonatomic) NSInteger channel;
@property (nonatomic) TERelicKind relic;
@end

@interface TETimeEngine : NSObject
@property (nonatomic, readonly) TELevelSpec *level;
@property (nonatomic, readonly) TEGridMap *map;
@property (nonatomic, readonly) TEEventHub *events;
@property (nonatomic, readonly) CGPoint pilotPosition;
@property (nonatomic, readonly) TEGridCoord pilotCell;
@property (nonatomic, readonly) NSInteger echoCount;
@property (nonatomic, readonly) CGFloat clockRemaining;
@property (nonatomic, readonly) CGFloat clockFraction;
@property (nonatomic, readonly) NSInteger loopIndex;
@property (nonatomic, readonly) NSInteger actionCount;
@property (nonatomic, readonly, getter=isFinished) BOOL finished;
@property (nonatomic, copy) void (^onFrame)(void);
- (instancetype)initWithLevel:(TELevelSpec *)level NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;
- (void)start;
- (void)stop;
- (void)setPaused:(BOOL)paused;
- (void)steerX:(CGFloat)x y:(CGFloat)y;
- (void)queueInteract;
- (void)recycle;
- (CGPoint)echoPositionAtIndex:(NSInteger)index exists:(BOOL *)exists;
- (NSArray<TEThingView *> *)thingSnapshots;
- (NSArray<TEThingView *> *)allThingSnapshots;
- (NSInteger)collectedRelicsCount;
- (NSInteger)totalRelicsCount;
@end
