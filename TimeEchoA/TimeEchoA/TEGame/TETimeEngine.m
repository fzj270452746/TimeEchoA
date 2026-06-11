#import "TETimeEngine.h"
#import <QuartzCore/QuartzCore.h>

static CGFloat TEVectorLength(CGVector v) {
    return hypot(v.dx, v.dy);
}

static CGVector TEClampVector(CGVector v) {
    CGFloat len = TEVectorLength(v);
    if (len <= 1.0 || len <= 0.0001) return v;
    return CGVectorMake(v.dx / len, v.dy / len);
}

static CGVector TEScaleVector(CGVector v, CGFloat k) {
    return CGVectorMake(v.dx * k, v.dy * k);
}

@implementation TEGridMap {
    NSArray<NSNumber *> *_cells;
}

- (instancetype)initWithRows:(NSArray<NSString *> *)rows {
    return [self initWithRows:rows props:@[]];
}

- (instancetype)initWithRows:(NSArray<NSString *> *)rows props:(NSArray<TEPropSpec *> *)props {
    self = [super init];
    if (self) {
        NSInteger width = 1;
        for (NSString *line in rows) width = MAX(width, (NSInteger)line.length);
        _cols = width;
        _rows = MAX(1, (NSInteger)rows.count);
        NSMutableArray<NSNumber *> *cells = [NSMutableArray arrayWithCapacity:_cols * _rows];
        for (NSInteger i = 0; i < _cols * _rows; i++) [cells addObject:@(TECellKindFloor)];
        _spawn = TEGridCoordMake(1, 1);
        for (NSInteger r = 0; r < _rows; r++) {
            NSString *line = r < (NSInteger)rows.count ? rows[(NSUInteger)r] : @"";
            for (NSInteger c = 0; c < _cols; c++) {
                unichar ch = c < (NSInteger)line.length ? [line characterAtIndex:(NSUInteger)c] : ' ';
                TECellKind kind = TECellKindFloor;
                if (ch == '#') kind = TECellKindWall;
                else if (ch == ' ') kind = TECellKindBlank;
                else if (ch == '@') {
                    kind = TECellKindFloor;
                    _spawn = TEGridCoordMake(c, r);
                }
                cells[(NSUInteger)(r * _cols + c)] = @(kind);
            }
        }
        for (TEPropSpec *prop in props) {
            if (![self propClearsStaticCollision:prop]) continue;
            if (prop.col < 0 || prop.col >= _cols || prop.row < 0 || prop.row >= _rows) continue;
            cells[(NSUInteger)(prop.row * _cols + prop.col)] = @(TECellKindFloor);
            for (NSValue *value in prop.path) {
                TEGridCoord coord = TEGridCoordFromValue(value);
                if (coord.col < 0 || coord.col >= _cols || coord.row < 0 || coord.row >= _rows) continue;
                cells[(NSUInteger)(coord.row * _cols + coord.col)] = @(TECellKindFloor);
            }
        }
        _cells = [cells copy];
    }
    return self;
}

- (BOOL)propClearsStaticCollision:(TEPropSpec *)prop {
    switch (prop.kind) {
        case TEFixtureKindGate:
        case TEFixtureKindLaser:
        case TEFixtureKindSpan:
        case TEFixtureKindGlider:
        case TEFixtureKindLift:
            return YES;
        default:
            return NO;
    }
}

- (TECellKind)cellAtCol:(NSInteger)col row:(NSInteger)row {
    if (col < 0 || col >= self.cols || row < 0 || row >= self.rows) return TECellKindWall;
    return (TECellKind)_cells[(NSUInteger)(row * self.cols + col)].integerValue;
}

- (BOOL)isWallAtCol:(NSInteger)col row:(NSInteger)row {
    return [self cellAtCol:col row:row] == TECellKindWall;
}

- (CGPoint)centerForCoord:(TEGridCoord)coord {
    return CGPointMake(coord.col + 0.5, coord.row + 0.5);
}

@end

@interface TEActor : NSObject
@property (nonatomic) NSInteger actorId;
@property (nonatomic) BOOL echo;
@property (nonatomic) CGPoint position;
@property (nonatomic) CGVector facing;
@property (nonatomic) TECarryItem carrying;
@property (nonatomic) BOOL parked;
- (instancetype)initWithId:(NSInteger)actorId spawn:(CGPoint)spawn echo:(BOOL)echo;
- (void)step:(TETickFrame)frame dt:(CGFloat)dt blocked:(BOOL (^)(NSInteger col, NSInteger row))blocked;
- (TEGridCoord)cell;
- (TEGridCoord)aimCell;
@end

@implementation TEActor

- (instancetype)initWithId:(NSInteger)actorId spawn:(CGPoint)spawn echo:(BOOL)echo {
    self = [super init];
    if (self) {
        _actorId = actorId;
        _position = spawn;
        _echo = echo;
        _facing = CGVectorMake(0, 1);
        _carrying = TECarryItemNone;
    }
    return self;
}

- (void)step:(TETickFrame)frame dt:(CGFloat)dt blocked:(BOOL (^)(NSInteger, NSInteger))blocked {
    if (self.parked) return;
    CGVector v = TEClampVector(CGVectorMake(frame.dx, frame.dy));
    if (TEVectorLength(v) > 0.01) self.facing = v;
    v = TEScaleVector(v, 4.6 * dt);
    CGPoint xMove = CGPointMake(self.position.x + v.dx, self.position.y);
    if (![self overlapsAt:xMove blocked:blocked]) self.position = xMove;
    CGPoint yMove = CGPointMake(self.position.x, self.position.y + v.dy);
    if (![self overlapsAt:yMove blocked:blocked]) self.position = yMove;
}

- (BOOL)overlapsAt:(CGPoint)point blocked:(BOOL (^)(NSInteger, NSInteger))blocked {
    CGFloat radius = 0.32;
    NSInteger minC = (NSInteger)floor(point.x - radius);
    NSInteger maxC = (NSInteger)floor(point.x + radius);
    NSInteger minR = (NSInteger)floor(point.y - radius);
    NSInteger maxR = (NSInteger)floor(point.y + radius);
    for (NSInteger c = minC; c <= maxC; c++) {
        for (NSInteger r = minR; r <= maxR; r++) {
            if (blocked(c, r)) return YES;
        }
    }
    return NO;
}

- (TEGridCoord)cell {
    return TEGridCoordMake((NSInteger)floor(self.position.x), (NSInteger)floor(self.position.y));
}

- (TEGridCoord)aimCell {
    CGVector dir = TEClampVector(self.facing);
    CGPoint aim = CGPointMake(self.position.x + dir.dx * 0.6, self.position.y + dir.dy * 0.6);
    return TEGridCoordMake((NSInteger)floor(aim.x), (NSInteger)floor(aim.y));
}

@end

@interface TEInputTape : NSObject
@property (nonatomic, readonly) NSInteger length;
- (void)push:(TETickFrame)frame;
- (TETickFrame)frameAtTick:(NSInteger)tick reversed:(BOOL)reversed;
@end

@implementation TEInputTape {
    NSMutableArray<NSValue *> *_frames;
}

- (instancetype)init {
    self = [super init];
    if (self) _frames = [NSMutableArray array];
    return self;
}

- (NSInteger)length {
    return _frames.count;
}

- (void)push:(TETickFrame)frame {
    [_frames addObject:TEValueFromTickFrame(frame)];
}

- (TETickFrame)frameAtTick:(NSInteger)tick reversed:(BOOL)reversed {
    if (_frames.count == 0) return TETickFrameIdle();
    if (reversed) {
        NSInteger index = (NSInteger)_frames.count - 1 - tick;
        if (index < 0 || index >= (NSInteger)_frames.count) return TETickFrameIdle();
        TETickFrame frame = TETickFrameFromValue(_frames[(NSUInteger)index]);
        frame.dx = -frame.dx;
        frame.dy = -frame.dy;
        return frame;
    }
    if (tick < 0 || tick >= (NSInteger)_frames.count) return TETickFrameIdle();
    return TETickFrameFromValue(_frames[(NSUInteger)tick]);
}

@end

@interface TEDevice : NSObject
@property (nonatomic) NSInteger deviceId;
@property (nonatomic) TEFixtureKind kind;
@property (nonatomic) TEGridCoord cell;
@property (nonatomic) NSInteger channel;
@property (nonatomic) NSInteger need;
@property (nonatomic, copy) NSArray<NSValue *> *path;
@property (nonatomic) NSInteger windowStart;
@property (nonatomic) NSInteger windowEnd;
@property (nonatomic) TERelicKind relic;
@property (nonatomic) BOOL on;
@property (nonatomic) BOOL live;
@property (nonatomic) CGPoint position;
@property (nonatomic) NSInteger carriedBy;
@property (nonatomic, strong) NSMutableSet<NSNumber *> *hitWindows;
- (instancetype)initWithSpec:(TEPropSpec *)spec deviceId:(NSInteger)deviceId;
@end

@implementation TEDevice

- (instancetype)initWithSpec:(TEPropSpec *)spec deviceId:(NSInteger)deviceId {
    self = [super init];
    if (self) {
        _deviceId = deviceId;
        _kind = spec.kind;
        _cell = TEGridCoordMake(spec.col, spec.row);
        _channel = spec.channel;
        _need = MAX(1, spec.need);
        _path = [spec.path copy] ?: @[];
        _windowStart = spec.windowStart;
        _windowEnd = spec.windowEnd;
        _relic = spec.relic;
        _live = YES;
        _carriedBy = NSNotFound;
        _position = CGPointMake(spec.col + 0.5, spec.row + 0.5);
        _hitWindows = [NSMutableSet set];
    }
    return self;
}

@end

@interface TEDeviceGrid : NSObject
@property (nonatomic, readonly) NSArray<TEDevice *> *devices;
- (instancetype)initWithMap:(TEGridMap *)map props:(NSArray<TEPropSpec *> *)props events:(TEEventHub *)events;
- (void)reset;
- (TEGameEvent *)interactWithActor:(TEActor *)actor aim:(TEGridCoord)aim;
- (void)resolveWithOccupied:(NSSet<NSString *> *)occupied weights:(NSDictionary<NSString *, NSNumber *> *)weights tick:(NSInteger)tick total:(NSInteger)total;
- (void)carryWithActors:(NSArray<TEActor *> *)actors;
- (BOOL)blocksCol:(NSInteger)col row:(NSInteger)row;
- (NSInteger)progressForGoal:(TEGoalSpec *)goal occupied:(NSSet<NSString *> *)occupied total:(NSInteger *)totalOut;
- (BOOL)solvedGoal:(TEGoalSpec *)goal occupied:(NSSet<NSString *> *)occupied;
- (NSArray<TEThingView *> *)snapshots;
- (NSInteger)liveRelicsFound;
- (NSInteger)relicTotal;
@end

@implementation TEDeviceGrid {
    TEGridMap *_map;
    TEEventHub *_events;
    NSMutableArray<TEDevice *> *_mutableDevices;
    NSDictionary<NSNumber *, NSNumber *> *_channels;
}

- (instancetype)initWithMap:(TEGridMap *)map props:(NSArray<TEPropSpec *> *)props events:(TEEventHub *)events {
    self = [super init];
    if (self) {
        _map = map;
        _events = events;
        _mutableDevices = [NSMutableArray array];
        NSInteger deviceId = 1;
        for (TEPropSpec *prop in props) {
            [_mutableDevices addObject:[[TEDevice alloc] initWithSpec:prop deviceId:deviceId++]];
        }
        _channels = @{};
    }
    return self;
}

- (NSArray<TEDevice *> *)devices {
    return [_mutableDevices copy];
}

- (void)reset {
    for (TEDevice *device in _mutableDevices) {
        device.on = NO;
        device.live = YES;
        device.carriedBy = NSNotFound;
        [device.hitWindows removeAllObjects];
        device.position = CGPointMake(device.cell.col + 0.5, device.cell.row + 0.5);
    }
    _channels = @{};
}

- (TEGameEvent *)interactWithActor:(TEActor *)actor aim:(TEGridCoord)aim {
    TEDevice *device = [self pickAt:aim] ?: [self pickAt:[actor cell]];
    if (!device) return nil;
    switch (device.kind) {
        case TEFixtureKindLever: {
            device.on = !device.on;
            TEGameEvent *event = [TEGameEvent new];
            event.kind = TEEventDeviceChanged;
            event.objectId = device.deviceId;
            event.on = device.on;
            return event;
        }
        case TEFixtureKindKey:
            if (actor.carrying == TECarryItemNone && device.live && device.carriedBy == NSNotFound) {
                actor.carrying = TECarryItemKey;
                device.carriedBy = actor.actorId;
                device.live = NO;
                return [self pickupEvent:TECarryItemKey];
            }
            break;
        case TEFixtureKindLock:
            if (actor.carrying == TECarryItemKey && device.live) {
                actor.carrying = TECarryItemNone;
                device.live = NO;
                return [self pickupEvent:TECarryItemKey];
            }
            break;
        case TEFixtureKindCrate:
            if (actor.carrying == TECarryItemNone && device.carriedBy == NSNotFound) {
                actor.carrying = TECarryItemCrate;
                device.carriedBy = actor.actorId;
                return [self pickupEvent:TECarryItemCrate];
            } else if (actor.carrying == TECarryItemCrate && device.carriedBy == actor.actorId) {
                actor.carrying = TECarryItemNone;
                device.carriedBy = NSNotFound;
                device.cell = aim;
                device.position = CGPointMake(aim.col + 0.5, aim.row + 0.5);
                return [self pickupEvent:TECarryItemCrate];
            }
            break;
        case TEFixtureKindCore:
            if (device.live) {
                device.live = NO;
                return [self pickupEvent:TECarryItemSpark];
            }
            break;
        case TEFixtureKindConduit:
            if (!device.on) {
                device.on = YES;
                TEGameEvent *event = [TEGameEvent new];
                event.kind = TEEventDeviceChanged;
                event.objectId = device.deviceId;
                event.on = YES;
                return event;
            }
            break;
        case TEFixtureKindNPC:
            if (actor.carrying == TECarryItemNone && device.carriedBy == NSNotFound) {
                actor.carrying = TECarryItemSpark;
                device.carriedBy = actor.actorId;
                return [self pickupEvent:TECarryItemSpark];
            }
            break;
        case TEFixtureKindRelic:
            if (device.live) {
                device.live = NO;
                TEGameEvent *event = [TEGameEvent new];
                event.kind = TEEventRelic;
                event.relic = device.relic;
                return event;
            }
            break;
        default:
            break;
    }
    return nil;
}

- (TEGameEvent *)pickupEvent:(TECarryItem)item {
    TEGameEvent *event = [TEGameEvent new];
    event.kind = TEEventPickup;
    event.carry = item;
    return event;
}

- (TEDevice *)pickAt:(TEGridCoord)coord {
    for (TEDevice *device in _mutableDevices) {
        if (!TEGridCoordEqual(device.cell, coord)) continue;
        switch (device.kind) {
            case TEFixtureKindLever:
            case TEFixtureKindConduit:
                return device;
            case TEFixtureKindKey:
            case TEFixtureKindLock:
            case TEFixtureKindCore:
            case TEFixtureKindRelic:
                if (device.live) return device;
                break;
            case TEFixtureKindCrate:
            case TEFixtureKindNPC:
                if (device.live || device.carriedBy != NSNotFound) return device;
                break;
            default:
                break;
        }
    }
    return nil;
}

- (void)resolveWithOccupied:(NSSet<NSString *> *)occupied weights:(NSDictionary<NSString *,NSNumber *> *)weights tick:(NSInteger)tick total:(NSInteger)total {
    NSMutableDictionary<NSNumber *, NSNumber *> *feed = [NSMutableDictionary dictionary];
    void (^raise)(NSInteger) = ^(NSInteger channel) {
        feed[@(channel)] = @YES;
    };
    for (TEDevice *device in _mutableDevices) {
        NSString *key = TEGridCoordKey(device.cell);
        switch (device.kind) {
            case TEFixtureKindPlate: {
                BOOL held = [occupied containsObject:key];
                device.on = held;
                if (held) raise(device.channel);
                break;
            }
            case TEFixtureKindLever:
                if (device.on) raise(device.channel);
                break;
            case TEFixtureKindScale: {
                NSInteger weight = weights[key].integerValue;
                device.on = weight >= device.need;
                if (device.on) raise(device.channel);
                break;
            }
            case TEFixtureKindChrono:
                if ([occupied containsObject:key]) {
                    NSInteger bucket = tick * device.need / MAX(total, 1);
                    [device.hitWindows addObject:@(bucket)];
                }
                device.on = device.hitWindows.count >= (NSUInteger)device.need;
                if (device.on) raise(device.channel);
                break;
            default:
                break;
        }
    }
    feed[@99] = @YES;
    for (TEDevice *device in _mutableDevices) {
        if (device.kind == TEFixtureKindGate || device.kind == TEFixtureKindLaser || device.kind == TEFixtureKindSpan) {
            if (!feed[@(device.channel)]) feed[@(device.channel)] = @NO;
        }
    }
    _channels = [feed copy];
    for (TEDevice *device in _mutableDevices) {
        switch (device.kind) {
            case TEFixtureKindGate: {
                BOOL open = [_channels[@(device.channel)] boolValue];
                if (open != device.on) [self broadcastDevice:device on:open];
                device.on = open;
                break;
            }
            case TEFixtureKindLaser: {
                BOOL blocking = ![_channels[@(device.channel)] boolValue];
                if (blocking != device.on) [self broadcastDevice:device on:blocking];
                device.on = blocking;
                break;
            }
            case TEFixtureKindSpan:
                device.on = tick >= device.windowStart && tick <= device.windowEnd;
                break;
            case TEFixtureKindLift:
            case TEFixtureKindGlider:
                [self driveDevice:device tick:tick total:total];
                break;
            default:
                break;
        }
    }
}

- (void)broadcastDevice:(TEDevice *)device on:(BOOL)on {
    TEGameEvent *event = [TEGameEvent new];
    event.kind = TEEventDeviceChanged;
    event.objectId = device.deviceId;
    event.on = on;
    [_events emit:event];
}

- (void)driveDevice:(TEDevice *)device tick:(NSInteger)tick total:(NSInteger)total {
    if (device.path.count < 2 || total <= 0) return;
    CGFloat loops = device.path.count;
    CGFloat t = (CGFloat)tick / (CGFloat)total * loops;
    NSInteger seg = ((NSInteger)floor(t)) % device.path.count;
    NSInteger next = (seg + 1) % device.path.count;
    CGFloat f = t - floor(t);
    TEGridCoord a = TEGridCoordFromValue(device.path[(NSUInteger)seg]);
    TEGridCoord b = TEGridCoordFromValue(device.path[(NSUInteger)next]);
    device.position = CGPointMake(TELerp(a.col + 0.5, b.col + 0.5, f),
                                  TELerp(a.row + 0.5, b.row + 0.5, f));
    device.cell = TEGridCoordMake((NSInteger)floor(device.position.x), (NSInteger)floor(device.position.y));
}

- (void)carryWithActors:(NSArray<TEActor *> *)actors {
    NSMutableDictionary<NSNumber *, TEActor *> *byId = [NSMutableDictionary dictionary];
    for (TEActor *actor in actors) byId[@(actor.actorId)] = actor;
    for (TEDevice *device in _mutableDevices) {
        if (device.carriedBy == NSNotFound) continue;
        TEActor *actor = byId[@(device.carriedBy)];
        if (actor) {
            device.position = actor.position;
            device.cell = [actor cell];
        }
    }
}

- (BOOL)blocksCol:(NSInteger)col row:(NSInteger)row {
    for (TEDevice *device in _mutableDevices) {
        if (device.cell.col != col || device.cell.row != row) continue;
        switch (device.kind) {
            case TEFixtureKindGate:
                if (!device.on) return YES;
                break;
            case TEFixtureKindLaser:
                if (device.on) return YES;
                break;
            case TEFixtureKindLock:
                if (device.live) return YES;
                break;
            case TEFixtureKindSpan:
                if (!device.on) return YES;
                break;
            default:
                break;
        }
    }
    return NO;
}

- (NSInteger)progressForGoal:(TEGoalSpec *)goal occupied:(NSSet<NSString *> *)occupied total:(NSInteger *)totalOut {
    NSInteger total = 1;
    NSInteger done = 0;
    switch (goal.kind) {
        case TEGoalKindExit:
            done = [self atOpenGate:occupied] ? 1 : 0;
            break;
        case TEGoalKindEnergy:
            total = goal.count;
            for (TEDevice *device in _mutableDevices) {
                if (device.kind == TEFixtureKindCore && !device.live) done += 1;
            }
            break;
        case TEGoalKindRepair:
            total = goal.count;
            for (TEDevice *device in _mutableDevices) {
                if (device.kind == TEFixtureKindConduit && device.on) done += 1;
            }
            break;
        case TEGoalKindEscort:
            done = [self escortComplete] ? 1 : 0;
            break;
        case TEGoalKindSync:
            total = goal.count;
            for (TEDevice *device in _mutableDevices) {
                if (device.kind == TEFixtureKindSyncPad && [occupied containsObject:TEGridCoordKey(device.cell)]) done += 1;
            }
            break;
    }
    if (totalOut) *totalOut = total;
    return done;
}

- (BOOL)solvedGoal:(TEGoalSpec *)goal occupied:(NSSet<NSString *> *)occupied {
    NSInteger total = 1;
    NSInteger done = [self progressForGoal:goal occupied:occupied total:&total];
    return done >= total;
}

- (BOOL)atOpenGate:(NSSet<NSString *> *)occupied {
    TEDevice *exit = nil;
    for (TEDevice *device in _mutableDevices) {
        if (device.kind == TEFixtureKindGate && device.channel == 99) {
            exit = device;
            break;
        }
    }
    if (!exit) {
        for (TEDevice *device in _mutableDevices) {
            if (device.kind == TEFixtureKindGate) {
                exit = device;
                break;
            }
        }
    }
    if (!exit) return NO;
    return exit.on && [occupied containsObject:TEGridCoordKey(exit.cell)];
}

- (BOOL)escortComplete {
    TEDevice *npc = nil;
    TEDevice *mark = nil;
    for (TEDevice *device in _mutableDevices) {
        if (device.kind == TEFixtureKindNPC) npc = device;
        if (device.kind == TEFixtureKindMark) mark = device;
    }
    return npc && mark && TEGridCoordEqual(npc.cell, mark.cell);
}

- (NSArray<TEThingView *> *)snapshots {
    NSMutableArray<TEThingView *> *views = [NSMutableArray array];
    for (TEDevice *device in _mutableDevices) {
        TEThingView *view = [TEThingView new];
        view.thingId = device.deviceId;
        view.kind = device.kind;
        view.on = device.on;
        view.live = device.live;
        view.position = device.position;
        view.carried = device.carriedBy != NSNotFound;
        view.channel = device.channel;
        view.relic = device.relic;
        [views addObject:view];
    }
    return views;
}

- (NSInteger)liveRelicsFound {
    NSInteger found = 0;
    for (TEDevice *device in _mutableDevices) {
        if (device.kind == TEFixtureKindRelic && !device.live) found += 1;
    }
    return found;
}

- (NSInteger)relicTotal {
    NSInteger total = 0;
    for (TEDevice *device in _mutableDevices) {
        if (device.kind == TEFixtureKindRelic) total += 1;
    }
    return total;
}

@end

@implementation TEThingView
@end

@implementation TETimeEngine {
    TEDeviceGrid *_grid;
    TEActor *_pilot;
    NSMutableArray<TEActor *> *_echoes;
    NSMutableArray<TEInputTape *> *_banked;
    TEInputTape *_liveTape;
    NSInteger _ticksPerLoop;
    NSInteger _tick;
    CADisplayLink *_link;
    CFTimeInterval _accumulator;
    CFTimeInterval _lastStamp;
    CFAbsoluteTime _startedAt;
    BOOL _paused;
    CGVector _intent;
    BOOL _pressQueued;
}

- (instancetype)initWithLevel:(TELevelSpec *)level {
    self = [super init];
    if (self) {
        _level = [level copy];
        _map = [[TEGridMap alloc] initWithRows:_level.rows props:_level.props];
        _events = [TEEventHub new];
        _grid = [[TEDeviceGrid alloc] initWithMap:_map props:_level.props events:_events];
        _ticksPerLoop = MAX(1, _level.loopSeconds * 60);
        _pilot = [[TEActor alloc] initWithId:0 spawn:[_map centerForCoord:_map.spawn] echo:NO];
        _echoes = [NSMutableArray array];
        _banked = [NSMutableArray array];
        _liveTape = [TEInputTape new];
        _startedAt = CFAbsoluteTimeGetCurrent();
    }
    return self;
}

- (void)start {
    if (_link) return;
    _link = [CADisplayLink displayLinkWithTarget:self selector:@selector(pump:)];
    [_link addToRunLoop:NSRunLoop.mainRunLoop forMode:NSRunLoopCommonModes];
    _lastStamp = CACurrentMediaTime();
    _startedAt = CFAbsoluteTimeGetCurrent();
    TEGameEvent *event = [TEGameEvent new];
    event.kind = TEEventLoopStarted;
    event.index = _loopIndex;
    [_events emit:event];
}

- (void)stop {
    [_link invalidate];
    _link = nil;
}

- (void)setPaused:(BOOL)paused {
    _paused = paused;
    _lastStamp = CACurrentMediaTime();
}

- (void)steerX:(CGFloat)x y:(CGFloat)y {
    _intent = self.level.twist == TETwistKindMirrored ? CGVectorMake(-x, y) : CGVectorMake(x, y);
}

- (void)queueInteract {
    _pressQueued = YES;
}

- (void)recycle {
    if (_finished) return;
    [self bankLoop];
    [self beginLoop];
}

- (void)pump:(CADisplayLink *)link {
    if (_paused || _finished) {
        _lastStamp = CACurrentMediaTime();
        return;
    }
    CFTimeInterval now = CACurrentMediaTime();
    _accumulator += MIN(now - _lastStamp, 0.1);
    _lastStamp = now;
    CGFloat dt = 1.0 / 60.0;
    while (_accumulator >= dt) {
        [self advance];
        _accumulator -= dt;
    }
    if (self.onFrame) self.onFrame();
}

- (void)advance {
    BOOL reversed = self.level.twist == TETwistKindRewind;
    CGFloat dt = 1.0 / 60.0;
    __weak typeof(self) weakSelf = self;
    BOOL (^blocked)(NSInteger, NSInteger) = ^BOOL(NSInteger col, NSInteger row) {
        __strong typeof(weakSelf) self = weakSelf;
        return [self.map isWallAtCol:col row:row] || [self->_grid blocksCol:col row:row];
    };
    for (NSInteger i = 0; i < _echoes.count; i++) {
        TEActor *echo = _echoes[(NSUInteger)i];
        TEInputTape *tape = _banked[(NSUInteger)i];
        TETickFrame frame = [tape frameAtTick:_tick reversed:reversed];
        [echo step:frame dt:dt blocked:blocked];
        if (frame.act) {
            (void)[_grid interactWithActor:echo aim:[echo aimCell]];
        }
    }

    TETickFrame live = TETickFrameMake((float)_intent.dx, (float)_intent.dy, _pressQueued);
    [_liveTape push:live];
    [_pilot step:live dt:dt blocked:blocked];
    if (_pressQueued) {
        _actionCount += 1;
        TEGameEvent *event = [_grid interactWithActor:_pilot aim:[_pilot aimCell]];
        if (event) [_events emit:event];
        _pressQueued = NO;
    }

    NSMutableArray<TEActor *> *actors = [NSMutableArray arrayWithObject:_pilot];
    [actors addObjectsFromArray:_echoes];
    NSMutableSet<NSString *> *occupied = [NSMutableSet set];
    NSMutableDictionary<NSString *, NSNumber *> *weights = [NSMutableDictionary dictionary];
    for (TEActor *actor in actors) {
        NSString *key = TEGridCoordKey([actor cell]);
        [occupied addObject:key];
        weights[key] = @(weights[key].integerValue + 1);
    }
    [_grid resolveWithOccupied:occupied weights:weights tick:_tick total:_ticksPerLoop];
    [_grid carryWithActors:actors];

    NSInteger total = 1;
    NSInteger done = [_grid progressForGoal:self.level.goal occupied:occupied total:&total];
    TEGameEvent *progress = [TEGameEvent new];
    progress.kind = TEEventObjective;
    progress.done = done;
    progress.total = total;
    [_events emit:progress];
    if ([_grid solvedGoal:self.level.goal occupied:occupied]) {
        [self triumph];
        return;
    }
    _tick += 1;
    if (_tick >= _ticksPerLoop) {
        [self bankLoop];
        [self beginLoop];
    }
}

- (void)bankLoop {
    TEGameEvent *event = [TEGameEvent new];
    event.kind = TEEventLoopClosed;
    event.index = _loopIndex;
    [_events emit:event];
    [_banked addObject:_liveTape];
    _liveTape = [TEInputTape new];
}

- (void)beginLoop {
    _loopIndex += 1;
    _tick = 0;
    if (_banked.count > 10) {
        NSRange suffix = NSMakeRange(_banked.count - 10, 10);
        _banked = [[_banked subarrayWithRange:suffix] mutableCopy];
    }
    [_echoes removeAllObjects];
    CGPoint spawn = [self.map centerForCoord:self.map.spawn];
    for (NSInteger i = 0; i < _banked.count; i++) {
        [_echoes addObject:[[TEActor alloc] initWithId:i + 1 spawn:spawn echo:YES]];
    }
    _pilot = [[TEActor alloc] initWithId:0 spawn:spawn echo:NO];
    [_grid reset];
    _intent = CGVectorMake(0, 0);
    _pressQueued = NO;

    TEGameEvent *event = [TEGameEvent new];
    event.kind = TEEventLoopStarted;
    event.index = _loopIndex;
    [_events emit:event];
    for (NSInteger i = 0; i < _echoes.count; i++) {
        TEGameEvent *birth = [TEGameEvent new];
        birth.kind = TEEventEchoAdded;
        birth.index = i;
        [_events emit:birth];
    }
}

- (void)triumph {
    _finished = YES;
    TEClearReport *report = [TEClearReport new];
    report.levelId = self.level.levelId;
    report.loopsUsed = _loopIndex + 1;
    NSInteger parLoops = MAX(2, self.level.chapter);
    report.loopBudget = MAX(_loopIndex + 1, parLoops);
    report.seconds = CFAbsoluteTimeGetCurrent() - _startedAt;
    report.parSeconds = self.level.loopSeconds * parLoops;
    report.relicsFound = [_grid liveRelicsFound];
    report.relicsTotal = [_grid relicTotal];
    report.actions = _actionCount;
    report.parActions = MAX(6, _grid.devices.count * 2);
    TEGameEvent *event = [TEGameEvent new];
    event.kind = TEEventVictory;
    event.report = report;
    [_events emit:event];
    [self stop];
}

- (CGPoint)pilotPosition {
    return _pilot.position;
}

- (TEGridCoord)pilotCell {
    return [_pilot cell];
}

- (NSInteger)echoCount {
    return _echoes.count;
}

- (CGFloat)clockRemaining {
    return (CGFloat)(_ticksPerLoop - _tick) / 60.0;
}

- (CGFloat)clockFraction {
    return (CGFloat)_tick / (CGFloat)_ticksPerLoop;
}

- (CGPoint)echoPositionAtIndex:(NSInteger)index exists:(BOOL *)exists {
    BOOL ok = index >= 0 && index < (NSInteger)_echoes.count;
    if (exists) *exists = ok;
    return ok ? _echoes[(NSUInteger)index].position : CGPointZero;
}

- (NSArray<TEThingView *> *)thingSnapshots {
    return [_grid snapshots];
}

- (NSArray<TEThingView *> *)allThingSnapshots {
    return [_grid snapshots];
}

- (NSInteger)collectedRelicsCount {
    return [_grid liveRelicsFound];
}

- (NSInteger)totalRelicsCount {
    return [_grid relicTotal];
}

@end
