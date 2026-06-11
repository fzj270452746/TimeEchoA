#import "TEEventHub.h"

@implementation TEGameEvent
@end

@implementation TEEventHub {
    NSMutableArray<TEEventHandler> *_handlers;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _handlers = [NSMutableArray array];
    }
    return self;
}

- (void)listen:(TEEventHandler)handler {
    if (!handler) return;
    [_handlers addObject:[handler copy]];
}

- (void)emit:(TEGameEvent *)event {
    if (!event) return;
    NSArray<TEEventHandler> *handlers = [_handlers copy];
    for (TEEventHandler handler in handlers) {
        handler(event);
    }
}

- (void)sendKind:(TEEventKind)kind {
    TEGameEvent *event = [TEGameEvent new];
    event.kind = kind;
    [self emit:event];
}

@end
