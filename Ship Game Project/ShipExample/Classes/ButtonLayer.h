//
//  ButtonLayer.h
//  ShipExample
//
//  Created by Daniel on 8/12/09.
//  Copyright 2009 BYU-I. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <QuartzCore/QuartzCore.h>
#import "ShipUIAccelerometerDelegate.h"

@protocol ShipButtonProtocol

-(oneway void)accel;
-(oneway void)fireBullet;

@end



@interface ButtonLayer : CALayer <AcceleromterTarget>{
	
	CALayer *speedLayer;
	CALayer *shootLayer;
	CALayer *speedDataLayer;
	
	UIImage *shootImage;
	UIImage *speedImage;
	
	double speedValue;
	
	CABasicAnimation *scaleLeft;
	float leftBase;
	CABasicAnimation *scaleRight;
	float rightBase;
	
	id<ShipButtonProtocol> ship;
}

@property (nonatomic, retain) id<ShipButtonProtocol> ship;

-(id)initWithFrame:(CGRect)frame;
-(void)drawLayer:(CALayer *)layer inContext:(CGContextRef)ctx;
-(oneway void)setSpeedValue:(double) speed;

@end
