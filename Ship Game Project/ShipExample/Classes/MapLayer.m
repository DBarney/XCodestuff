//
//  MapLayer.m
//  ShipExample
//
//  Created by Daniel on 8/15/09.
//  Copyright 2009 BYU-I. All rights reserved.
//

#import "MapLayer.h"
#import "PlayableShipLayer.h"


@implementation MapLayer

@synthesize mapProvider;

-(id)init{
	if(self = [super init]){
		[NSTimer scheduledTimerWithTimeInterval:.5 target:self selector:@selector(setNeedsDisplay) userInfo:nil repeats:YES];
	}
	return self;
}

- (void)drawInContext:(CGContextRef)theContext{
	PlayableShipLayer *theShip = [PlayableShipLayer instance];
	CGContextSetRGBStrokeColor(theContext, .5, .5, .5, 1.0);
	[mapProvider drawMapIntoContext:theContext inRect:self.frame aroundPoint:theShip.position];
	CGContextSetRGBStrokeColor(theContext, 0.0, 0.0, 1.0, 1.0);
	[mapProvider drawShipsIntoContext:theContext inRect:self.frame aroundPoint:theShip.position];
}
@end
