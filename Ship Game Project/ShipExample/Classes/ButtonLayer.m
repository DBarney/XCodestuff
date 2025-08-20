//
//  ButtonLayer.m
//  ShipExample
//
//  Created by Daniel on 8/12/09.
//  Copyright 2009 BYU-I. All rights reserved.
//

#import "ButtonLayer.h"


@implementation ButtonLayer

@synthesize ship;

-(id)initWithFrame:(CGRect)frame{
	
	if(self = [super init]){
		MESSAGE(@"loading buttons");
		self.frame = frame;
		shootImage = [UIImage imageNamed:@"LightPurpleDonught.png"];
		[shootImage retain];
		speedImage = [UIImage imageNamed:@"GreenDonught.png"];
		[speedImage retain];
		
		speedValue = 0;
		
		shootLayer = [[CALayer layer] init];
		[shootLayer setContents:(id)[shootImage CGImage]];
		[shootLayer setBounds:CGRectMake(0, 0, [shootImage size].width, [shootImage size].height)];
		rightBase = -160 + self.frame.size.width/2 + shootImage.size.width/2;
		[shootLayer setPosition:CGPointMake(rightBase,20)];
		//[shootLayer setDelegate:self];
		
		[self addSublayer:shootLayer];
		//[shootLayer setNeedsDisplay];
		
		speedLayer = [CALayer new];
		[speedLayer setContents:(id)[speedImage CGImage]];
		[speedLayer setBounds:CGRectMake(0, 0, [speedImage size].width, [speedImage size].height)];
		leftBase = 160 + self.frame.size.width/2  - shootImage.size.width/2;
		[speedLayer setPosition:CGPointMake(leftBase,20)];
		
		speedDataLayer = [CALayer new];
		speedDataLayer.position = CGPointMake(0, [speedImage size].height/2);
		[speedLayer addSublayer:speedDataLayer];
		[speedDataLayer setDelegate:self];
		[speedDataLayer setNeedsDisplay];
		
		[self addSublayer:speedLayer];
		//[speedLayer setNeedsDisplay];
		
		scaleLeft = [CABasicAnimation animationWithKeyPath:@"position.x"];
		scaleLeft.duration = accelerometerUpdateInverval;
		scaleLeft.removedOnCompletion = NO;
		scaleLeft.fillMode = kCAFillModeBoth; 
		scaleLeft.autoreverses = NO;
		[scaleLeft retain];
		
		scaleRight = [CABasicAnimation animationWithKeyPath:@"position.x"];
		scaleRight.duration = accelerometerUpdateInverval;
		scaleRight.removedOnCompletion = NO;
		scaleRight.fillMode = kCAFillModeBoth; 
		scaleRight.autoreverses = NO;
		[scaleRight retain];
	}
	
	return self;
}

- (void)drawLayer:(CALayer *)theLayer inContext:(CGContextRef)theContext{
	if(speedValue < 0){
		CGContextSetRGBFillColor(theContext, 1.0, 0.0, 0.0, 1.0);
	}else{
		CGContextSetRGBFillColor(theContext, 0.0, 1.0, 0.0, 1.0);
	}
	CGContextFillRect(theContext,CGRectMake(0, 20, 10, -19*speedValue));
	CGContextStrokePath(theContext);
}

-(oneway void)deviceAtAngle:(double)angle{
	
	scaleRight.fromValue = scaleRight.toValue;
	scaleRight.toValue = [NSNumber numberWithFloat: rightBase - abs(80*sin(angle))];
	
	scaleLeft.fromValue = scaleLeft.toValue;
	scaleLeft.toValue = [NSNumber numberWithFloat: leftBase + abs(80*sin(angle))];
	
	[shootLayer addAnimation:scaleRight forKey:@"scale"];
	[speedLayer addAnimation:scaleLeft forKey:@"scale"];
}

-(oneway void)setSpeedValue:(double) speed{
	if(speedValue != speed){
		speedValue = speed;
		[speedDataLayer setNeedsDisplay];
	}
}

- (BOOL)containsPoint:(CGPoint)thePoint{
	CALayer *speedPresentation = [speedLayer presentationLayer];
	CALayer *shootPresentation = [shootLayer presentationLayer];
	if([speedPresentation containsPoint:[speedPresentation convertPoint:thePoint fromLayer:self.superlayer.superlayer.superlayer]]){
		[ship accel];
		return YES;
	}else if([shootPresentation containsPoint:[shootPresentation convertPoint:thePoint fromLayer:self.superlayer.superlayer.superlayer]]){
		MESSAGE(@"shoot");
		[ship fireBullet];
		return YES;
	}
	return NO;
}


@end
