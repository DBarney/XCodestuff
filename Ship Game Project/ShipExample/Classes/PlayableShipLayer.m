//
//  ShipLayer.m
//  ShipExample
//
//  Created by Daniel on 8/12/09.
//  Copyright 2009 BYU-I. All rights reserved.
//

#import "PlayableShipLayer.h"

@interface CALayer (Private)

-(oneway void) setSpeedValue:(double) speed;
-(oneway void) deviceAtAngle:(double) angle;
-(oneway void) setShip:(id)aShip;

@end



@implementation PlayableShipLayer

@synthesize xySpeed;

+(id)instance{
	static PlayableShipLayer *singleton = nil;
	@synchronized(self){
		if(singleton == nil){
			singleton = [PlayableShipLayer alloc];
		}
	}
	return singleton;
}

-(id) init{
	if(self = [super init]){
		UIImage *shipImage = [UIImage imageNamed:@"SmallShipTrans.png"];
		maxSpeed = 15.0;
		
		xySpeed = CGPointMake(0, 0);
		shouldAcel = NO;
		acceleration = 3.0;
		
		[self setPosition:CGPointMake(160, 240)];
		[self setContents:(id)[shipImage CGImage]];
		[self setBounds:CGRectMake(0, 0, [shipImage size].width, [shipImage size].height)];
		[self setFrame:[self bounds]];
		
		theButtons = [[ButtonLayer alloc] initWithFrame:CGRectMake(0, 0, shipImage.size.width, shipImage.size.height)];
		[theButtons setShip:self];
		[self addSublayer:theButtons];
		
		rotation = [CABasicAnimation animationWithKeyPath:@"transform.rotation.z"];
		
		rotation.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionLinear]; 
		rotation.duration = accelerometerUpdateInverval;
		rotation.removedOnCompletion = NO;
		rotation.fillMode = kCAFillModeBoth; 
		rotation.autoreverses = NO;
		[rotation retain];
		
		
		move = [CABasicAnimation animationWithKeyPath:@"position"];
		move.duration = accelerometerUpdateInverval;
		move.removedOnCompletion = NO;
		move.fillMode = kCAFillModeBoth; 
		move.autoreverses = NO;
		[move retain];
		
		ShipUIAccelerometerDelegate *delegate = [ShipUIAccelerometerDelegate instance];
		[delegate schedule:self forAngleUpdateEvery:0.0];
		
	}
	return self;
}

-(void)scheduleTargetForXYUpdate:(id<XYUpdate>)target{
	theScreen = target;
}

-(oneway void)fireBullet{
	
}

-(oneway void)accel{
	shouldAcel = !shouldAcel;
	MESSAGE(@"inverting speed flag");
}

-(oneway void)deviceAtAngle:(double)angle{
	rotation.fromValue = rotation.toValue;
	rotation.toValue = [NSNumber numberWithFloat:angle];
	[self addAnimation:rotation forKey:@"rotate"];
	[theButtons deviceAtAngle:angle];
	if(shouldAcel){
		xySpeed.x = xySpeed.x - sin(angle)*(acceleration * accelerometerUpdateInverval);
		xySpeed.y = xySpeed.y + cos(angle)*(acceleration * accelerometerUpdateInverval);
	}
	double curSpeed = sqrt(xySpeed.x*xySpeed.x+xySpeed.y*xySpeed.y);
	if(curSpeed > maxSpeed){
		xySpeed.x = xySpeed.x + sin(angle)*(acceleration * accelerometerUpdateInverval);
		xySpeed.y = xySpeed.y - cos(angle)*(acceleration * accelerometerUpdateInverval);
	}
	move.fromValue = [NSValue valueWithCGPoint:self.position];
	self.position = CGPointMake(self.position.x - xySpeed.x, self.position.y - xySpeed.y);
	move.toValue = [NSValue valueWithCGPoint:self.position];
	[self addAnimation:move forKey:@"position"];
	
	[theScreen updateX:xySpeed.x Y:xySpeed.y];
	[theButtons setSpeedValue:curSpeed/maxSpeed];
}

- (BOOL)containsPoint:(CGPoint)thePoint{
	if([super containsPoint:[[self presentationLayer] convertPoint:thePoint fromLayer:self.superlayer]]){
		MESSAGE(@"ship touched");
		return YES;
	}
	return [theButtons containsPoint:thePoint];
}

@end
