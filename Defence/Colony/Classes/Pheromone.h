//
//  Pheromone.h
//  Colony
//
//  Created by Daniel on 12/29/08.
//  Copyright 2008 BYU-I. All rights reserved.
//

#import <Foundation/Foundation.h>

typedef enum {
	PheromoneTypeHome = 0,
	PheromoneTypeFood = 1,
	PheromoneTypeExplored = 2,
	PheromoneTypeOrder = 3
} PheromoneType;

@interface Pheromone : NSObject {

	int typeOfPheromone;
	double strengthOfPheromone;
}

-(PheromoneType) getTypeOfPheromone;
-(double) getStrengthOfPheromone;

@end
