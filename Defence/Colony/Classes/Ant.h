//
//  Ant.h
//  Colony
//
//  Created by Daniel on 12/29/08.
//  Copyright 2008 BYU-I. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "Pheromone.h"
#import "Constants.h"
#import "ProbeResults.h"
/*
 well this is going to be my first try at getting an AI to work and trying to get it to do somthing.
 */




@interface Ant : NSObject {
	AntBehavior currentAntBehavior;
	double foodLevel;
	
	int currentRun;
	
	id delegate;
}
@property (nonatomic,retain) id delegate;

-(id)initAnt;

-(void)doNextMove;

@end


@protocol AntDelegate

-(ProbeResults *)probeAreaInfrontOfAnt;

-(void)anAnt:(Ant *) anAnt hasStartedMovingInDirection:(Direction *) aDirection;
-(void)anAnthasStoppedMoving:(Ant *) anAnt ;

-(void)anAnt:(Ant *) anAnt hasStartedTuringInDirection:(TurningDirection *) aTurningDirection;
-(void)anAnthasStoppedTurning:(Ant *) anAnt ;

-(void)anAnt:(Ant *) anAnt hasPutDownAPheromone:(Pheromone *) aPheromone;

@end