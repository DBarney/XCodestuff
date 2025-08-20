//
//  PlanetLayer.m
//  ShipExample
//
//  Created by Daniel on 8/15/09.
//  Copyright 2009 BYU-I. All rights reserved.
//

#import "PlanetLayer.h"


@implementation PlanetLayer

int numberOfPlanets;

+(void) initialize{
	numberOfPlanets = 0;
}
-(id)initWithPlanetData:(Planet*)planet{
	if(self = [super init]){
		planetData = planet;
		[planetData retain];
		
		UIImage *image = [UIImage imageNamed:planet.planetImage];
		self.contents = (id) [image CGImage];
		self.frame = CGRectMake(0, 0, [image size].width, [image size].height);
		self.position = CGPointMake([planet.locationX doubleValue], [planet.locationY doubleValue]);
		
	}
	return self;
}
-(void) planetTouched{
	MESSAGE(@"planet '%@' was touched",planetData.planetDesc);
}

@end
