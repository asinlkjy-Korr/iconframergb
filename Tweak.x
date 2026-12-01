#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>

@interface SBIconView : UIView
- (void)_updateNeonRGBBorder;
@end

static char kNeonLayerKey;
static char kNeonMaskKey;

%hook SBIconView

- (void)layoutSubviews {
    %orig;
    [self _updateNeonRGBBorder];
}

%new
- (void)_updateNeonRGBBorder {
    // Match standard iOS icon size (60x60 on iOS 7+, 57x57 on iOS 6)
    CGFloat iconSize = (kCFCoreFoundationVersionNumber >= 847.20) ? 60.0 : 57.0;
    CGFloat cornerRadius = (kCFCoreFoundationVersionNumber >= 847.20) ? 13.5 : 10.0;
    
    // Center the frame over the icon artwork area
    CGFloat x = (self.bounds.size.width - iconSize) / 2.0;
    CGFloat y = 0.0;
    CGRect iconRect = CGRectMake(x, y, iconSize, iconSize);
    
    // Expand slightly outward so the neon glow frames the outside edge
    CGFloat borderWidth = 2.5;
    CGRect glowRect = CGRectInset(iconRect, -borderWidth, -borderWidth);

    CAGradientLayer *gradient = objc_getAssociatedObject(self, &kNeonLayerKey);
    CAShapeLayer *maskLayer = objc_getAssociatedObject(self, &kNeonMaskKey);

    if (!gradient) {
        gradient = [CAGradientLayer layer];
        gradient.startPoint = CGPointMake(0.0, 0.0);
        gradient.endPoint = CGPointMake(1.0, 1.0);
        
        NSArray *colors1 = @[
            (id)[UIColor colorWithRed:1.0 green:0.0 blue:0.4 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:0.0 green:1.0 blue:0.9 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:0.5 green:0.0 blue:1.0 alpha:1.0].CGColor
        ];
        NSArray *colors2 = @[
            (id)[UIColor colorWithRed:0.0 green:1.0 blue:0.9 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:0.5 green:0.0 blue:1.0 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:1.0 green:0.0 blue:0.4 alpha:1.0].CGColor
        ];
        NSArray *colors3 = @[
            (id)[UIColor colorWithRed:0.5 green:0.0 blue:1.0 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:1.0 green:0.0 blue:0.4 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:0.0 green:1.0 blue:0.9 alpha:1.0].CGColor
        ];

        gradient.colors = colors1;

        // Outer neon shadow glow
        gradient.shadowColor = [UIColor cyanColor].CGColor;
        gradient.shadowOffset = CGSizeZero;
        gradient.shadowRadius = 4.5;
        gradient.shadowOpacity = 0.9;

        // Ring mask so the center of the app icon stays completely visible
        maskLayer = [CAShapeLayer layer];
        maskLayer.fillColor = [UIColor clearColor].CGColor;
        maskLayer.strokeColor = [UIColor whiteColor].CGColor;
        maskLayer.lineWidth = borderWidth;
        gradient.mask = maskLayer;

        // Smooth RGB color cycle animation
        CAKeyframeAnimation *colorAnim = [CAKeyframeAnimation animationWithKeyPath:@"colors"];
        colorAnim.values = @[colors1, colors2, colors3, colors1];
        colorAnim.duration = 3.0;
        colorAnim.repeatCount = HUGE_VALF;
        colorAnim.removedOnCompletion = NO;
        [gradient addAnimation:colorAnim forKey:@"neonRGBCycle"];

        [self.layer addSublayer:gradient];

        objc_setAssociatedObject(self, &kNeonLayerKey, gradient, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        objc_setAssociatedObject(self, &kNeonMaskKey, maskLayer, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }

    [CATransaction begin];
    [CATransaction setDisableActions:YES];
    gradient.frame = glowRect;
    maskLayer.frame = gradient.bounds;
    maskLayer.path = [UIBezierPath bezierPathWithRoundedRect:CGRectInset(gradient.bounds, borderWidth / 2.0, borderWidth / 2.0)
                                                cornerRadius:cornerRadius + (borderWidth / 2.0)].CGPath;
    [CATransaction commit];
}

%end