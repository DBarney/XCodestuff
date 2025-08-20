//
//  RotatingPlayer.m
//  Defence
//
//  Created by Daniel on 11/20/08.
//  Copyright 2008 BYU-I. All rights reserved.
//

#import "RotatingPlayer.h"


@implementation RotatingPlayer

double rotationDataX=0;
double rotationDataY=0;
double currentRotation =0;

- (id)initialize {
	NSString *filePathString = [[NSBundle mainBundle] pathForResource:@"SmallShipTrans" ofType:@"png"];
	UIImage *testImage = [[UIImage alloc] initWithContentsOfFile:filePathString];
	self = [super initWithImage:testImage];
    [self setFrame:CGRectMake(130, 220, testImage.size.width, testImage.size.height)];
	
    return self;
}

- (void)accelerometer:(UIAccelerometer *)accelerometer didAccelerate:(UIAcceleration *)acceleration{
	
	if(acceleration.z <-1.1){
		return;
	}
	rotationDataX = (rotationDataX + acceleration.x)/4;
	rotationDataY = (rotationDataY+ acceleration.y)/4;
	double angleOfRotationInRads=0;
	if(rotationDataX >0){
		rotationDataX *= -1;
		angleOfRotationInRads = 3.1415 - atan( (-rotationDataY/(rotationDataX)));
	}else{
		angleOfRotationInRads = atan( (-rotationDataY/(rotationDataX)));
	}
	//MESSAGE(@"orientation = x: %f  y: %f   makes the angle : %f",rotationDataX,rotationDataY,  angleOfRotationInRads);

	[UIView beginAnimations:nil context:NULL];
	[UIView setAnimationDuration:(1.0/30.0)];
	[UIView setAnimationTransition:UIViewAnimationTransitionNone forView:self cache:YES];
	
	[UIView setAnimationCurve:UIViewAnimationCurveLinear];
	self.transform = CGAffineTransformMakeRotation(angleOfRotationInRads+1.5);
	currentRotation = angleOfRotationInRads;
	[UIView commitAnimations];
}

- (void)drawRect:(CGRect)rect {
    // Drawing code
}


- (void)dealloc {
    [super dealloc];
}


@end
