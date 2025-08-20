//
//  GraphicsScreen.m
//  ShipExample
//
//  Created by Daniel on 8/12/09.
//  Copyright 2009 BYU-I. All rights reserved.
//

#import "GraphicsScreen.h"

#import "PlayableShipLayer.h"
#import "ObjectsLayer.h"
#import "ShipUIAccelerometerDelegate.h"
#import "MapLayer.h"
#import "PlanetLayer.h"
#import "JumpLayer.h"

#import <UIKit/UIKit.h>

@interface CALayer (Private)

-(void) deviceAtAnlge:(double) angle;
-(oneway void) updateWithXSpeed:(double) xSpeed andYSpeed:(double) ySpeed;
-(oneway void)setSpeedValue:(double) speed;
-(oneway void) updateStarPositions;
-(void) addPlanet:(CALayer*) aPlanet;

@end



@implementation GraphicsScreen

@synthesize theSystem;

-(void)setTheSystem:(System*) aSystem{
	MESSAGE(@"setting system");
	[systemLayer resetSystem];
	theSystem = aSystem;
	NSEnumerator *enumerator = [aSystem.Planets objectEnumerator];
	Planet *aPlanet;
	while (aPlanet = [enumerator nextObject]) {
		PlanetLayer *pLayer = [[PlanetLayer alloc] initWithPlanetData:aPlanet];
		[systemLayer addPlanet:pLayer];
	}
	[systemLayer addShip:theShip];
	
	if(jump == nil){
		jump = [JumpLayer new];
		jump.position = CGPointMake(10, 60);
		jump.frame = CGRectMake(10, 60, 300, 300);
		[self.layer addSublayer:jump];
	}
	
	[jump setNeedsDisplay];
	[systemLayer setNeedsDisplay];
}
-(void)setTheUniverse:(Universe *) aUniverse{
	[jump setTheUniverse:aUniverse];
}

-(id) initWithFrame:(CGRect) frame{
	if(self = [super initWithFrame:frame]){
		//[self setBackgroundColor:[UIColor blackColor]];
		UIImage *background = [UIImage imageNamed:@"StarfieldTest.png"];
		
		
		
		
		self.layer.contents = (id)[background CGImage];
		theShip = [[PlayableShipLayer instance]init];
				
		systemLayer = [ObjectsLayer new];
		systemLayer.frame = CGRectMake(160, 240, frame.size.width, frame.size.height);
		systemLayer.position = CGPointMake(160, 240);
		systemLayer.contents = nil;
		
		[self.layer addSublayer:systemLayer];
		
		theShip.position = CGPointMake(160, 240);
		
		MapLayer *map = [MapLayer new];
		[map setMapProvider: systemLayer];
		map.frame = CGRectMake(0, 0, 320, 480);
		[self.layer addSublayer:map];
		[map setNeedsDisplay];
		
	}
	
	return self;
}


-(void)touchesBegan:(NSSet *)touches withEvent:(UIEvent *)event {
	MESSAGE(@"touched");
	for (UITouch *touch in touches) {
		CGPoint point = [touch locationInView:[touch view]];
		point = [[touch view] convertPoint:point toView:nil];
		if(![jump containsPoint:point]){
			if(![theShip containsPoint:point]){
				[systemLayer containsPoint:point];
			}
		}
	}
}


@end