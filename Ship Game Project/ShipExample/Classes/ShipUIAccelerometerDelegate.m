//
//  ShipUIAccelerometerDelegate.m
//  ShipExample
//
//  Created by Daniel on 8/14/09.
//  Copyright 2009 BYU-I. All rights reserved.
//

#import "ShipUIAccelerometerDelegate.h"


@implementation ShipUIAccelerometerDelegate

+(id)instance{
	static ShipUIAccelerometerDelegate *delegate = nil;
	@synchronized(self){
		if(delegate == nil){
			delegate = [[ShipUIAccelerometerDelegate alloc] init];
			[delegate retain];
		}
	}
	return delegate;
}

-(id) init{
	if(self = [super init]){
		targets = [[NSMutableArray alloc] init];
		
		[[UIAccelerometer sharedAccelerometer] setUpdateInterval:accelerometerUpdateInverval];
		[[UIAccelerometer sharedAccelerometer] setDelegate:self];
	}
	return self;
}

-(void)schedule:(id)target forAngleUpdateEvery:(int)seconds{
	[targets addObject:target];
}

- (void)accelerometer:(UIAccelerometer *)accelerometer didAccelerate:(UIAcceleration *)acceleration{
	rotationDataX = (rotationDataX + acceleration.x)/10;
	rotationDataY = (rotationDataY+ acceleration.y)/10;
	double angleOfRotationInRads=0;
	
	if(rotationDataX >0){
		angleOfRotationInRads = 3.1415 - atan( (rotationDataY/(rotationDataX)));
	}else{
		angleOfRotationInRads = atan( (-rotationDataY/(rotationDataX)));
	}
	
	/*
	 now we update the ship
	 */
	double difference = angleOfRotationInRads - angleOfRotation;
	if(difference >5){
		multiples--;
		angleOfRotation = angleOfRotation + difference/2;
	}else if(difference < -5){
		multiples++;
		angleOfRotation = angleOfRotation + difference/2;
	}
	
	angleOfRotation = angleOfRotation + difference/2;
	
	{
		double angle = angleOfRotation +1.5 +(multiples*2*M_PI);
		for(id<AcceleromterTarget> target in targets){
			[target deviceAtAngle:angle];
		}
	}
}

@end
