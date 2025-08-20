//
//  StartField.h
//  Defence
//
//  Created by Daniel on 11/21/08.
//  Copyright 2008 BYU-I. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "EnemyShip.h"
#import "Planet.h"


@interface StarSystem : UIView <UIAccelerometerDelegate>{
	CGPoint starGroupFast[7];
	CGPoint starGroupSlow[7];
	
	NSMutableArray *anArray;
	
	Planet *aGroupOfPlanets[10];
	EnemyShip *shipsInSystem[20];
	
	double Time;
	
	int numberOfPlanets;
	int numberOfShips;
	
	int const WIDTH_OF_SYSTEM;
	int const HEIGHT_OF_SYSTEM;
	
	float xDelta;
	float yDelta;
	
	bool shouldUpdatePosition;
	
	
}

@property (nonatomic,retain) NSMutableArray *anArray;
+(CGPoint)getPlayerPosition;
-(void)updateDustMotionX:(int)changeInX andY:(int) changeInY;
-(void) bringPlanetScreenupFromPlanet:(Planet *) aPlanet;
@end
