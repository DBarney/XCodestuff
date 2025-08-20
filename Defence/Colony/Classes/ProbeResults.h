//
//  ProbeResults.h
//  Colony
//
//  Created by Daniel on 12/29/08.
//  Copyright 2008 BYU-I. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "Pheromone.h"
#import "Constants.h"
#import "InteractionThing.h"

@interface ProbeResults : NSObject {

	Pheromone allSmells[4];
	InteractionThing *whatIsInTheArea;
	
}

-(id)initWithPheromones:(Pheromone []) someSmells andWithInteractionThing:(InteractionThing *) aThingToInteractWith;

-(InteractionThing *) getInteractionThing;
-(Pheromone [])getPheromones;

@end
