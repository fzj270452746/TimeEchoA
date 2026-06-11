#import <Foundation/Foundation.h>
#import "TEModels.h"

typedef NS_ENUM(NSInteger, TEEventKind) {
    TEEventLoopStarted = 0,
    TEEventLoopClosed,
    TEEventEchoAdded,
    TEEventObjective,
    TEEventDeviceChanged,
    TEEventPickup,
    TEEventRelic,
    TEEventVictory
};

@interface TEGameEvent : NSObject
@property (nonatomic) TEEventKind kind;
@property (nonatomic) NSInteger index;
@property (nonatomic) NSInteger done;
@property (nonatomic) NSInteger total;
@property (nonatomic) NSInteger objectId;
@property (nonatomic) BOOL on;
@property (nonatomic) TECarryItem carry;
@property (nonatomic) TERelicKind relic;
@property (nonatomic, strong) TEClearReport *report;
@end

typedef void (^TEEventHandler)(TEGameEvent *event);

@interface TEEventHub : NSObject
- (void)listen:(TEEventHandler)handler;
- (void)emit:(TEGameEvent *)event;
- (void)sendKind:(TEEventKind)kind;
@end
