#import "CRButton.h"
#import "CRTheme.h"
#import "CRSettings.h"

@implementation CRButton {
    CALayer *_clip;            // клиппинг для блика и ripple (сама кнопка не маскируется — иначе пропадёт тень)
    CAGradientLayer *_gloss;
}

- (void)ensureLayers {
    if (_clip) return;
    _clip = [CALayer layer]; _clip.masksToBounds = YES;
    [self.layer insertSublayer:_clip atIndex:0];
    _gloss = [CAGradientLayer layer];
    _gloss.locations = @[@0, @0.5, @0.5, @1];
    [_clip addSublayer:_gloss];
}

- (void)layoutSubviews { [super layoutSubviews]; [self refreshStyle]; }

- (void)setHighlighted:(BOOL)h { [super setHighlighted:h]; [self refreshBackground]; }

- (void)refreshBackground {
    UIColor *acc = [CRTheme accent];
    UIColor *c = self.highlighted ? [CRTheme color:acc scaledBy:0.78] : acc;   // состояние pressed
    if (![self.backgroundColor isEqual:c]) self.backgroundColor = c;
}

- (void)refreshStyle {
    [self ensureLayers];
    [CATransaction begin]; [CATransaction setDisableActions:YES];
    CRSettings *s = [CRSettings shared];
    CGRect b = self.bounds;
    NSInteger shape = self.isFAB ? 3 : [s intForParam:@"btn_shape"];
    CGFloat r = 0;
    switch (shape) {
        case 1: r = [s floatForParam:@"btn_radius"]; break;
        case 2: r = b.size.height / 2; break;
        case 3: r = MIN(b.size.width, b.size.height) / 2; break;
        default: r = 0;
    }
    self.layer.cornerRadius = r;
    _clip.frame = b; _clip.cornerRadius = r;
    [self refreshBackground];
    self.layer.borderWidth = [s floatForParam:@"border"];
    self.layer.borderColor = [CRTheme color:[CRTheme accent] scaledBy:0.6].CGColor;
    // Глянец только в Classic
    _gloss.hidden = ![CRTheme isClassic];
    _gloss.frame = b;
    _gloss.colors = @[(id)[UIColor colorWithWhite:1 alpha:0.55].CGColor, (id)[UIColor colorWithWhite:1 alpha:0.15].CGColor,
                      (id)[UIColor colorWithWhite:0 alpha:0.08].CGColor, (id)[UIColor colorWithWhite:0 alpha:0.20].CGColor];
    // Тень (elevation). У FAB в Material — всегда
    [CRTheme applyShadowToLayer:self.layer force:(self.isFAB && [CRTheme isMaterial])];
    if (self.layer.shadowOpacity > 0) self.layer.shadowPath = [UIBezierPath bezierPathWithRoundedRect:b cornerRadius:r].CGPath;
    // Свойства, которые заставляют UIButton перекладывать subviews, меняем только при реальном изменении —
    // иначе layoutSubviews вызывает сам себя на каждом кадре
    if (![[self titleColorForState:UIControlStateNormal] isEqual:[UIColor whiteColor]]) [self setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    UIFont *f = [CRTheme boldFont:[CRTheme baseFontSize]];
    if (![self.titleLabel.font isEqual:f]) self.titleLabel.font = f;
    [CATransaction commit];
}

#pragma mark - Ripple (Material)

- (void)touchesBegan:(NSSet *)touches withEvent:(UIEvent *)event {
    [super touchesBegan:touches withEvent:event];
    if ([CRTheme isMaterial] && [CRTheme duration] > 0) [self rippleAt:[[touches anyObject] locationInView:self]];
}

- (void)rippleAt:(CGPoint)p {
    [self ensureLayers];
    CGFloat R = MAX(self.bounds.size.width, self.bounds.size.height) * 1.2;
    CAShapeLayer *l = [CAShapeLayer layer];
    UIBezierPath *from = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(p.x - 2, p.y - 2, 4, 4)];
    UIBezierPath *to = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(p.x - R, p.y - R, 2 * R, 2 * R)];
    l.path = to.CGPath; l.fillColor = [UIColor colorWithWhite:1 alpha:0.35].CGColor;
    [_clip addSublayer:l];
    NSTimeInterval d = [CRTheme duration] * 1.6;
    [CATransaction begin];
    [CATransaction setCompletionBlock:^{ [l removeFromSuperlayer]; }];
    CABasicAnimation *grow = [CABasicAnimation animationWithKeyPath:@"path"];
    grow.fromValue = (id)from.CGPath; grow.toValue = (id)to.CGPath; grow.duration = d;
    CABasicAnimation *fade = [CABasicAnimation animationWithKeyPath:@"opacity"];
    fade.fromValue = @1; fade.toValue = @0; fade.duration = d;
    [l addAnimation:grow forKey:@"g"]; [l addAnimation:fade forKey:@"f"];
    [CATransaction commit];
}
@end
