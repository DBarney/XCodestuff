//
//  Board.h
//  Colony
//
//  Created by Daniel on 12/29/08.
//  Copyright 2008 BYU-I. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "Pheromone.h"
#import "Constants.h"
#import "Ant.h"


@interface Board : UIView<AntDelegate> {
	Pheromone pheromonesLayedDown[64][96][4];
	NSMutableArray *interactionThingLocations;
	NSMutableArray *ants;
}

@end
