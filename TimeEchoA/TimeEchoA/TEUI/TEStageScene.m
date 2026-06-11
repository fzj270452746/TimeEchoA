#import "TEStageScene.h"
#import "TEStyle.h"
#import "TEWidgets.h"

@implementation TEStageScene {
    TETimeEngine *_engine;
    CGFloat _cell;
    CGPoint _origin;
    SKNode *_world;
    SKShapeNode *_pilot;
    NSMutableArray<SKShapeNode *> *_echoNodes;
    NSMutableDictionary<NSNumber *, SKNode *> *_thingNodes;
    SKNode *_darkHalo;
}

- (instancetype)initWithEngine:(TETimeEngine *)engine size:(CGSize)size {
    self = [super initWithSize:size];
    if (self) {
        _engine = engine;
        _echoNodes = [NSMutableArray array];
        _thingNodes = [NSMutableDictionary dictionary];
        self.scaleMode = SKSceneScaleModeResizeFill;
        self.backgroundColor = UIColor.clearColor;
        _world = [SKNode node];
        [self addChild:_world];
    }
    return self;
}

- (void)didMoveToView:(SKView *)view {
    view.allowsTransparency = YES;
    [self layoutBoard];
    [self paintStaticBoard];
    [self makePilot];
    if (_engine.level.twist == TETwistKindGloom) [self installGloom];
    __weak typeof(self) weakSelf = self;
    [_engine.events listen:^(TEGameEvent *event) {
        __strong typeof(weakSelf) self = weakSelf;
        if (event.kind == TEEventRelic) {
            [self puffAt:self->_pilot.position tint:[TEStyle goal]];
            [TEToast show:[NSString stringWithFormat:@"Found %@", TERelicTitle(event.relic)]
                   symbol:TERelicSymbol(event.relic)
                     tint:[TEStyle goal]];
        }
    }];
}

- (void)layoutBoard {
    CGFloat cols = _engine.map.cols;
    CGFloat rows = _engine.map.rows;
    CGFloat pad = 24;
    CGFloat usableW = self.size.width - pad * 2;
    CGFloat usableH = self.size.height - pad * 2;
    _cell = MIN(usableW / cols, usableH / rows);
    CGFloat gridW = _cell * cols;
    CGFloat gridH = _cell * rows;
    _origin = CGPointMake((self.size.width - gridW) / 2.0, (self.size.height - gridH) / 2.0);
}

- (CGPoint)pointFor:(CGPoint)p {
    return CGPointMake(_origin.x + p.x * _cell, self.size.height - _origin.y - p.y * _cell);
}

- (CGPoint)centerCol:(NSInteger)col row:(NSInteger)row {
    return [self pointFor:CGPointMake(col + 0.5, row + 0.5)];
}

- (void)paintStaticBoard {
    SKShapeNode *grid = [SKShapeNode shapeNodeWithPath:[self gridPath]];
    grid.strokeColor = [TEStyle grid];
    grid.lineWidth = 0.5;
    grid.alpha = 0.6;
    [_world addChild:grid];
    for (NSInteger r = 0; r < _engine.map.rows; r++) {
        for (NSInteger c = 0; c < _engine.map.cols; c++) {
            if ([_engine.map cellAtCol:c row:r] != TECellKindWall) continue;
            SKShapeNode *block = [SKShapeNode shapeNodeWithRectOfSize:CGSizeMake(_cell, _cell) cornerRadius:3];
            block.position = [self centerCol:c row:r];
            block.fillColor = [TEStyle wall];
            block.strokeColor = [TEStyle wallEdge];
            block.lineWidth = 1;
            [_world addChild:block];
        }
    }
}

- (CGPathRef)gridPath {
    CGMutablePathRef path = CGPathCreateMutable();
    for (NSInteger c = 0; c <= _engine.map.cols; c++) {
        CGFloat x = _origin.x + c * _cell;
        CGPathMoveToPoint(path, nil, x, self.size.height - _origin.y);
        CGPathAddLineToPoint(path, nil, x, self.size.height - _origin.y - _engine.map.rows * _cell);
    }
    for (NSInteger r = 0; r <= _engine.map.rows; r++) {
        CGFloat y = self.size.height - _origin.y - r * _cell;
        CGPathMoveToPoint(path, nil, _origin.x, y);
        CGPathAddLineToPoint(path, nil, _origin.x + _engine.map.cols * _cell, y);
    }
    return path;
}

- (SKShapeNode *)disc:(CGFloat)radius {
    return [SKShapeNode shapeNodeWithCircleOfRadius:radius];
}

- (void)makePilot {
    CGFloat radius = _cell * 0.34;
    _pilot = [self disc:radius];
    _pilot.fillColor = [TEStyle pilot];
    _pilot.strokeColor = [TEStyle pilotCore];
    _pilot.lineWidth = 2;
    _pilot.glowWidth = 3;
    SKShapeNode *core = [self disc:radius * 0.42];
    core.fillColor = [TEStyle pilotCore];
    core.strokeColor = UIColor.clearColor;
    [_pilot addChild:core];
    [_world addChild:_pilot];
}

- (void)refresh {
    _pilot.position = [self pointFor:_engine.pilotPosition];
    [self syncEchoes];
    for (NSInteger i = 0; i < _echoNodes.count; i++) {
        BOOL exists = NO;
        CGPoint p = [_engine echoPositionAtIndex:i exists:&exists];
        if (exists) _echoNodes[(NSUInteger)i].position = [self pointFor:p];
    }
    for (TEThingView *view in [_engine thingSnapshots]) {
        [self paintThing:view];
    }
    _darkHalo.position = _pilot.position;
}

- (void)syncEchoes {
    CGFloat radius = _cell * 0.34;
    while (_echoNodes.count < (NSUInteger)_engine.echoCount) {
        SKShapeNode *echo = [self disc:radius];
        echo.fillColor = [[TEStyle echo] colorWithAlphaComponent:0.4];
        echo.strokeColor = [[TEStyle echo] colorWithAlphaComponent:0.7];
        echo.lineWidth = 1.5;
        [_world addChild:echo];
        [_echoNodes addObject:echo];
        echo.xScale = 0.1;
        echo.yScale = 0.1;
        [echo runAction:[SKAction scaleTo:1 duration:0.35]];
        [self puffAt:echo.position tint:[TEStyle echo]];
    }
    while (_echoNodes.count > (NSUInteger)_engine.echoCount) {
        [_echoNodes.lastObject removeFromParent];
        [_echoNodes removeLastObject];
    }
}

- (void)paintThing:(TEThingView *)view {
    NSNumber *key = @(view.thingId);
    SKNode *node = _thingNodes[key];
    if (!node) {
        node = [self nodeForThing:view];
        [_world addChild:node];
        _thingNodes[key] = node;
    }
    node.position = [self pointFor:view.position];
    node.hidden = (!view.live && (view.kind == TEFixtureKindCore || view.kind == TEFixtureKindKey || view.kind == TEFixtureKindRelic));
    SKShapeNode *body = (SKShapeNode *)[node childNodeWithName:@"body"];
    if ([body isKindOfClass:SKShapeNode.class]) {
        switch (view.kind) {
            case TEFixtureKindGate:
                if (view.channel == 99) {
                    body.alpha = 1;
                } else {
                    body.alpha = view.on ? 0.12 : 0.95;
                    body.fillColor = view.on ? [[TEStyle mint] colorWithAlphaComponent:0.12] : [[TEStyle amber] colorWithAlphaComponent:0.9];
                }
                break;
            case TEFixtureKindLaser:
                body.alpha = view.on ? 0.85 : 0.0;
                break;
            case TEFixtureKindPlate:
            case TEFixtureKindSyncPad:
            case TEFixtureKindScale:
                body.fillColor = [[TEStyle mint] colorWithAlphaComponent:view.on ? 0.5 : 0.18];
                break;
            case TEFixtureKindConduit:
                body.strokeColor = view.on ? [TEStyle mint] : [TEStyle violet];
                body.glowWidth = view.on ? 6 : 0;
                break;
            case TEFixtureKindSpan:
                body.alpha = view.on ? 0.5 : 0.05;
                break;
            default:
                break;
        }
    }
    if (view.kind == TEFixtureKindLever) {
        SKNode *stick = [node childNodeWithName:@"stick"];
        stick.zRotation = view.on ? -0.5 : 0.5;
    }
}

- (SKNode *)nodeForThing:(TEThingView *)view {
    SKNode *node = [SKNode node];
    CGFloat s = _cell;
    switch (view.kind) {
        case TEFixtureKindGate:
            if (view.channel == 99) {
                SKShapeNode *frame = [SKShapeNode shapeNodeWithRectOfSize:CGSizeMake(s * 0.92, s * 0.92) cornerRadius:8];
                frame.fillColor = [[TEStyle goal] colorWithAlphaComponent:0.22];
                frame.strokeColor = [TEStyle goal];
                frame.lineWidth = 3;
                frame.glowWidth = 8;
                frame.name = @"body";
                [node addChild:frame];
                SKShapeNode *mouth = [SKShapeNode shapeNodeWithRectOfSize:CGSizeMake(s * 0.46, s * 0.62) cornerRadius:6];
                mouth.fillColor = [[TEStyle goal] colorWithAlphaComponent:0.5];
                mouth.strokeColor = UIColor.clearColor;
                [node addChild:mouth];
                [node addChild:[self symbol:@"flag.checkered" size:s * 0.42 tint:UIColor.whiteColor]];
                [frame runAction:[SKAction repeatActionForever:[SKAction sequence:@[[SKAction scaleTo:1.08 duration:0.9],
                                                                                    [SKAction scaleTo:1 duration:0.9]]]]];
            } else {
                SKShapeNode *bar = [SKShapeNode shapeNodeWithRectOfSize:CGSizeMake(s * 0.8, s * 0.8) cornerRadius:4];
                bar.fillColor = [[TEStyle amber] colorWithAlphaComponent:0.9];
                bar.strokeColor = [TEStyle amber];
                bar.name = @"body";
                [node addChild:bar];
            }
            break;
        case TEFixtureKindLaser: {
            SKShapeNode *beam = [SKShapeNode shapeNodeWithRectOfSize:CGSizeMake(s * 0.9, s * 0.9)];
            beam.fillColor = [[TEStyle danger] colorWithAlphaComponent:0.5];
            beam.strokeColor = [TEStyle danger];
            beam.glowWidth = 4;
            beam.name = @"body";
            [node addChild:beam];
            break;
        }
        case TEFixtureKindPlate:
        case TEFixtureKindSyncPad:
        case TEFixtureKindScale: {
            SKShapeNode *pad = [SKShapeNode shapeNodeWithRectOfSize:CGSizeMake(s * 0.7, s * 0.7) cornerRadius:6];
            pad.fillColor = [[TEStyle mint] colorWithAlphaComponent:0.18];
            pad.strokeColor = [TEStyle mint];
            pad.lineWidth = 2;
            pad.name = @"body";
            [node addChild:pad];
            break;
        }
        case TEFixtureKindLever: {
            SKShapeNode *base = [SKShapeNode shapeNodeWithCircleOfRadius:s * 0.28];
            base.fillColor = [[TEStyle violet] colorWithAlphaComponent:0.25];
            base.strokeColor = [TEStyle violet];
            base.name = @"body";
            [node addChild:base];
            SKShapeNode *stick = [SKShapeNode shapeNodeWithRectOfSize:CGSizeMake(3, s * 0.34) cornerRadius:1.5];
            stick.fillColor = [TEStyle violet];
            stick.strokeColor = UIColor.clearColor;
            stick.position = CGPointMake(0, s * 0.12);
            stick.name = @"stick";
            [node addChild:stick];
            break;
        }
        case TEFixtureKindCore: {
            SKShapeNode *gem = [SKShapeNode shapeNodeWithCircleOfRadius:s * 0.22];
            gem.fillColor = [TEStyle azure];
            gem.strokeColor = [TEStyle pilotCore];
            gem.glowWidth = 6;
            gem.name = @"body";
            [node addChild:gem];
            break;
        }
        case TEFixtureKindConduit: {
            SKShapeNode *ring = [SKShapeNode shapeNodeWithCircleOfRadius:s * 0.26];
            ring.fillColor = UIColor.clearColor;
            ring.strokeColor = [TEStyle violet];
            ring.lineWidth = 3;
            ring.name = @"body";
            [node addChild:ring];
            break;
        }
        case TEFixtureKindKey:
            [node addChild:[self symbol:@"key.fill" size:s * 0.5 tint:[TEStyle goal]]];
            break;
        case TEFixtureKindLock:
            [node addChild:[self symbol:@"lock.fill" size:s * 0.5 tint:[TEStyle amber]]];
            break;
        case TEFixtureKindCrate: {
            SKShapeNode *box = [SKShapeNode shapeNodeWithRectOfSize:CGSizeMake(s * 0.7, s * 0.7) cornerRadius:3];
            box.fillColor = [TEStyle hex:0x8A6A4A];
            box.strokeColor = [TEStyle amber];
            box.name = @"body";
            [node addChild:box];
            break;
        }
        case TEFixtureKindNPC: {
            SKShapeNode *drone = [SKShapeNode shapeNodeWithCircleOfRadius:s * 0.24];
            drone.fillColor = [[TEStyle mint] colorWithAlphaComponent:0.8];
            drone.strokeColor = [TEStyle mint];
            drone.glowWidth = 4;
            drone.name = @"body";
            [node addChild:drone];
            break;
        }
        case TEFixtureKindMark: {
            SKShapeNode *ring = [SKShapeNode shapeNodeWithCircleOfRadius:s * 0.3];
            ring.fillColor = UIColor.clearColor;
            ring.strokeColor = [TEStyle mint];
            ring.lineWidth = 2;
            ring.alpha = 0.6;
            [node addChild:ring];
            break;
        }
        case TEFixtureKindGlider:
        case TEFixtureKindLift: {
            SKShapeNode *platform = [SKShapeNode shapeNodeWithRectOfSize:CGSizeMake(s * 0.92, s * 0.5) cornerRadius:6];
            platform.fillColor = [TEStyle hex:0x3A3E66];
            platform.strokeColor = [TEStyle azure];
            platform.lineWidth = 2;
            platform.name = @"body";
            [node addChild:platform];
            break;
        }
        case TEFixtureKindSpan: {
            SKShapeNode *bridge = [SKShapeNode shapeNodeWithRectOfSize:CGSizeMake(s * 0.9, s * 0.9) cornerRadius:4];
            bridge.fillColor = [[TEStyle azure] colorWithAlphaComponent:0.3];
            bridge.strokeColor = [TEStyle azure];
            bridge.name = @"body";
            [node addChild:bridge];
            break;
        }
        case TEFixtureKindChrono:
            [node addChild:[self symbol:@"clock" size:s * 0.5 tint:[TEStyle violet]]];
            break;
        case TEFixtureKindRelic:
            [node addChild:[self symbol:@"sparkles" size:s * 0.5 tint:[TEStyle goal]]];
            break;
    }
    return node;
}

- (SKNode *)symbol:(NSString *)name size:(CGFloat)size tint:(UIColor *)tint {
    UIImageSymbolConfiguration *cfg = [UIImageSymbolConfiguration configurationWithPointSize:size weight:UIImageSymbolWeightSemibold];
    UIImage *image = [[UIImage systemImageNamed:name withConfiguration:cfg] imageWithTintColor:tint renderingMode:UIImageRenderingModeAlwaysOriginal];
    if (!image) return [SKNode node];
    SKSpriteNode *sprite = [SKSpriteNode spriteNodeWithTexture:[SKTexture textureWithImage:image]];
    sprite.size = CGSizeMake(size, size);
    return sprite;
}

- (void)puffAt:(CGPoint)point tint:(UIColor *)tint {
    for (NSInteger i = 0; i < 10; i++) {
        SKShapeNode *dot = [SKShapeNode shapeNodeWithCircleOfRadius:2];
        dot.fillColor = tint;
        dot.strokeColor = UIColor.clearColor;
        dot.position = point;
        [_world addChild:dot];
        CGFloat angle = ((CGFloat)arc4random_uniform(1000) / 1000.0) * M_PI * 2;
        CGFloat distance = 14 + ((CGFloat)arc4random_uniform(2600) / 100.0);
        SKAction *move = [SKAction moveByX:cos(angle) * distance y:sin(angle) * distance duration:0.5];
        SKAction *fade = [SKAction fadeOutWithDuration:0.5];
        [dot runAction:[SKAction sequence:@[[SKAction group:@[move, fade]], [SKAction removeFromParent]]]];
    }
}

- (void)installGloom {
    SKShapeNode *veil = [SKShapeNode shapeNodeWithRectOfSize:self.size];
    veil.position = CGPointMake(self.size.width / 2.0, self.size.height / 2.0);
    veil.fillColor = [[TEStyle voidLow] colorWithAlphaComponent:0.86];
    veil.strokeColor = UIColor.clearColor;
    veil.zPosition = 50;
    [self addChild:veil];
    _darkHalo = [SKNode node];
    _darkHalo.zPosition = 51;
    SKShapeNode *halo = [SKShapeNode shapeNodeWithCircleOfRadius:_cell * 2.4];
    halo.fillColor = [[TEStyle azure] colorWithAlphaComponent:0.18];
    halo.strokeColor = [[TEStyle azure] colorWithAlphaComponent:0.35];
    halo.glowWidth = 20;
    [_darkHalo addChild:halo];
    [self addChild:_darkHalo];
}

@end
