#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>

@interface SBIconView : UIView
- (void)_updateNeonRGBBorder;
@end

static char kNeonContainerKey;
static char kNeonOuterMaskKey;
static char kNeonInnerMaskKey;

%hook SBIconView

- (void)layoutSubviews {
    %orig;
    [self _updateNeonRGBBorder];
}

%new
- (void)_updateNeonRGBBorder {
    CGFloat iconSize = (kCFCoreFoundationVersionNumber >= 847.20) ? 60.0 : 57.0;
    CGFloat cornerRadius = (kCFCoreFoundationVersionNumber >= 847.20) ? 13.5 : 10.0;
    
    CGFloat x = (self.bounds.size.width - iconSize) / 2.0;
    CGFloat y = 0.0;
    CGRect iconRect = CGRectMake(x, y, iconSize, iconSize);
    
    CGFloat borderWidth = 2.2;
    CGFloat outerHaloWidth = 5.5;
    CGRect maxRect = CGRectInset(iconRect, -outerHaloWidth, -outerHaloWidth);

    CALayer *container = objc_getAssociatedObject(self, &kNeonContainerKey);
    CAShapeLayer *outerMask = objc_getAssociatedObject(self, &kNeonOuterMaskKey);
    CAShapeLayer *innerMask = objc_getAssociatedObject(self, &kNeonInnerMaskKey);

    if (!container) {
        container = [CALayer layer];
        container.drawsAsynchronously = YES;

        NSArray *colors1 = @[
            (id)[UIColor colorWithRed:1.0 green:0.0 blue:0.45 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:0.0 green:1.0 blue:0.95 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:0.55 green:0.0 blue:1.0 alpha:1.0].CGColor
        ];
        NSArray *colors2 = @[
            (id)[UIColor colorWithRed:0.0 green:1.0 blue:0.95 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:0.55 green:0.0 blue:1.0 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:1.0 green:0.0 blue:0.45 alpha:1.0].CGColor
        ];
        NSArray *colors3 = @[
            (id)[UIColor colorWithRed:0.55 green:0.0 blue:1.0 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:1.0 green:0.0 blue:0.45 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:0.0 green:1.0 blue:0.95 alpha:1.0].CGColor
        ];

        // 1. Soft outer glow halo (replaces laggy shadowRadius)
        CAGradientLayer *outerGlow = [CAGradientLayer layer];
        outerGlow.name = @"outerGlow";
        outerGlow.startPoint = CGPointMake(0.0, 0.0);
        outerGlow.endPoint = CGPointMake(1.0, 1.0);
        outerGlow.colors = colors1;
        outerGlow.opacity = 0.35;

        outerMask = [CAShapeLayer layer];
        outerMask.fillColor = [UIColor clearColor].CGColor;
        outerMask.strokeColor = [UIColor whiteColor].CGColor;
        outerMask.lineWidth = outerHaloWidth;
        outerGlow.mask = outerMask;

        // 2. Crisp bright neon core tube
        CAGradientLayer *coreLine = [CAGradientLayer layer];
        coreLine.name = @"coreLine";
        coreLine.startPoint = CGPointMake(0.0, 0.0);
        coreLine.endPoint = CGPointMake(1.0, 1.0);
        coreLine.colors = colors1;

        innerMask = [CAShapeLayer layer];
        innerMask.fillColor = [UIColor clearColor].CGColor;
        innerMask.strokeColor = [UIColor whiteColor].CGColor;
        innerMask.lineWidth = borderWidth;
        coreLine.mask = innerMask;

        // Shared smooth color animation
        CAKeyframeAnimation *colorAnim = [CAKeyframeAnimation animationWithKeyPath:@"colors"];
        colorAnim.values = @[colors1, colors2, colors3, colors1];
        colorAnim.duration = 4.0;
        colorAnim.repeatCount = HUGE_VALF;
        colorAnim.removedOnCompletion = NO;

        [outerGlow addAnimation:colorAnim forKey:@"neonRGBCycle"];
        [coreLine addAnimation:colorAnim forKey:@"neonRGBCycle"];

        [container addSublayer:outerGlow];
        [container addSublayer:coreLine];
        [self.layer addSublayer:container];

        objc_setAssociatedObject(self, &kNeonContainerKey, container, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        objc_setAssociatedObject(self, &kNeonOuterMaskKey, outerMask, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        objc_setAssociatedObject(self, &kNeonInnerMaskKey, innerMask, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }

    [CATransaction begin];
    [CATransaction setDisableActions:YES];
    
    container.frame = maxRect;
    
    for (CALayer *sub in container.sublayers) {
        sub.frame = container.bounds;
    }

    CGRect outerStrokeRect = CGRectInset(container.bounds, outerHaloWidth / 2.0, outerHaloWidth / 2.0);
    outerMask.frame = container.bounds;
    outerMask.path = [UIBezierPath bezierPathWithRoundedRect:outerStrokeRect
                                                cornerRadius:cornerRadius + (outerHaloWidth / 2.0)].CGPath;

    CGRect innerStrokeRect = CGRectInset(container.bounds, outerHaloWidth - (borderWidth / 2.0), outerHaloWidth - (borderWidth / 2.0));
    innerMask.frame = container.bounds;
    innerMask.path = [UIBezierPath bezierPathWithRoundedRect:innerStrokeRect
                                                cornerRadius:cornerRadius + (borderWidth / 2.0)].CGPath;
    
    [CATransaction commit];
}

%end
