//
//  Planet.m
//  Defence
//
//  Created by Daniel on 11/24/08.
//  Copyright 2008 BYU-I. All rights reserved.
//

#import "Planet.h"


@implementation Planet

@synthesize thePlanet;

- (id)initWithImage:(UIImage*) image AndAtPoint:(CGPoint) aPoint andOrbitTime:(int)orbitInHours{
	radius = sqrt(aPoint.x*aPoint.x + aPoint.y*aPoint.y);
	thePlanet = image;
	timeOffset = (arc4random() % 100000);
	NSLog(@"%f",timeOffset);
	OrbitTime = orbitInHours;
	[super init];
    return self;
}

-(void) showSpacePortScreen{
	
}

-(CGPoint)getLocationWIthTime:(int)hours{
	double xPostion = radius*cos((timeOffset + hours)/OrbitTime);
	double yPoition = radius*sin((timeOffset + hours)/OrbitTime);
	return CGPointMake(xPostion, yPoition);
}

- (void)dealloc {
    [super dealloc];
}


@end
