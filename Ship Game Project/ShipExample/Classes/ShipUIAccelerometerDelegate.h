//
//  ShipUIAccelerometerDelegate.h
//  ShipExample
//
//  Created by Daniel on 8/14/09.
//  Copyright 2009 BYU-I. All rights reserved.
//

#import <Foundation/Foundation.h>

@protocol AcceleromterTarget

-(oneway void) deviceAtAngle:(double) angle;

@end



@interface ShipUIAccelerometerDelegate : NSObject <UIAccelerometerDelegate>{

	NSMutableArray *targets;
	
	int multiples;
	
	float angleOfRotation;
	float rotationDataX;
	float rotationDataY;
}

+(id)instance;
-(void)schedule:(id)target forAngleUpdateEvery:(int)seconds;

@end
