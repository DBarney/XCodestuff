//
//  ObjectsLayer.h
//  ShipExample
//
//  Created by Daniel on 8/13/09.
//  Copyright 2009 BYU-I. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <QuartzCore/QuartzCore.h>
#import "PlayableShipLayer.h"


@interface ObjectsLayer : CALayer <XYUpdate>{
	
	CALayer *allPlanets;
	
	CABasicAnimation *move;
	
	NSMutableArray *planets;
	NSMutableArray *ships;
	NSMutableArray *bullets;
	
	CALayer *map;
}

-(void) addPlanet:(CALayer*) aPlanet;
-(void) addShip:(CALayer*) aPlanet;

-(void) resetSystem;

@end
