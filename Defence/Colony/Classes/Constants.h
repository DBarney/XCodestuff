//
//  Constants.h
//  Colony
//
//  Created by Daniel on 12/29/08.
//  Copyright 2008 BYU-I. All rights reserved.
//

#import <Foundation/Foundation.h>

typedef enum {
	AntBehaviorExploring = 0
} AntBehavior;

typedef enum {
	DirectionForward = 0,
	DirectionBackward = 1
} Direction;

typedef enum {
	TurningDirectionClockwise = 0,
	TurningDirectionCounterClockwise = 1
} TurningDirection;

typedef enum {
	InteractionThingNothing = 0,
	InteractionThingFood = 1,
	InteractionThingRock = 2
	
} InteractionThingConstants;
