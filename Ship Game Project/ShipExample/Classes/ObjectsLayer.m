//
//  ObjectsLayer.m
//  ShipExample
//
//  Created by Daniel on 8/13/09.
//  Copyright 2009 BYU-I. All rights reserved.
//

#import "ObjectsLayer.h"

#define mapScale 20

@interface ObjectsLayer (Private)

-(void) updateWithXSpeed:(double) xSpeed andYSpeed:(double) ySpeed;

@end



@implementation ObjectsLayer

-(id) init{
	if(self = [super init]){
		
		move = [CABasicAnimation animationWithKeyPath:@"position"];
		move.duration = accelerometerUpdateInverval;
		move.removedOnCompletion = NO;
		move.fillMode = kCAFillModeBoth; 
		move.autoreverses = NO;
		[move retain];
		
		[self addAnimation:move forKey:@"shift"];
		planets = [[NSMutableArray alloc] init];
		
		allPlanets = [CALayer new];
		[allPlanets setContents:nil];
		allPlanets.position = self.position;
		allPlanets.frame = self.frame;
		[self addSublayer:allPlanets];
		
		ships = [[NSMutableArray alloc] init];
		
		
		PlayableShipLayer *theShip = [PlayableShipLayer instance];
		[theShip scheduleTargetForXYUpdate:self];
		
		
	}
	return self;
}

-(void) drawMapIntoContext:(CGContextRef ) theMapContext inRect:(CGRect )frame aroundPoint:(CGPoint)center{
	for(CALayer *planet in planets){
		CGContextAddArc(theMapContext, (planet.position.x - center.x)/mapScale + frame.size.width/2, (planet.position.y - center.y)/mapScale + frame.size.height/2, 5, 0, 2*M_PI, 1);
		CGContextStrokePath(theMapContext);
	}
}

-(void)drawShipsIntoContext:(CGContextRef ) theMapContext inRect:(CGRect )frame aroundPoint:(CGPoint)center{
	for(CALayer *ship in ships){
		CGContextAddArc(theMapContext, (ship.position.x - center.x)/mapScale + frame.size.width/2, (ship.position.y - center.y)/mapScale + frame.size.height/2, 2, 0, 2*M_PI, 1);
		CGContextStrokePath(theMapContext);
	}
}

-(void) addPlanet:(CALayer*) aPlanet{
	[planets addObject:aPlanet];
	[allPlanets addSublayer:aPlanet];
}

-(void) addShip:(CALayer*) aShip{
	[ships addObject:aShip];
	[allPlanets addSublayer:aShip];
	[aShip addAnimation:move forKey:@"Position"];
}

-(void) resetSystem{
	[ships removeAllObjects];
	[planets removeAllObjects];
	[allPlanets removeFromSuperlayer];
	[allPlanets release];
	allPlanets = [CALayer new];
	allPlanets.contents = nil;
	allPlanets.position = self.position;
	allPlanets.frame = self.frame;
	[self addSublayer: allPlanets];
}

-(oneway void) updateX:(double)x Y:(double)y{
	self.position = CGPointMake(self.position.x + x, self.position.y + y);
	[self addAnimation:move forKey:@"position"];
}

- (BOOL)containsPoint:(CGPoint)thePoint{
	for(CALayer *planet in planets){
		CALayer *planetPresentation = [planet presentationLayer];
		if([planetPresentation containsPoint:[planetPresentation convertPoint:thePoint fromLayer:self.superlayer]]){
			[planet planetTouched];
			return YES;
		}
	}
	return NO;
}

@end
