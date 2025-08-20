//
//  Board.m
//  Colony
//
//  Created by Daniel on 12/29/08.
//  Copyright 2008 BYU-I. All rights reserved.
//

#import "Board.h"
#import "InteractionThing.h"


@implementation Board


- (id)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        // Initialization code
		ants = [[NSMutableArray alloc] initWithCapacity:0];
		Ant *anAnt = [[Ant alloc] initAnt];
		[ants addObject:anAnt];
		MESSAGE(@"initializing.");
		interactionThingLocations = [[NSMutableArray alloc] initWithCapacity:0];
		[interactionThingLocations addObject:[[InteractionThing alloc] initWithInteractionThing:InteractionThingFood andAtLocation:CGPointMake(50, 50)]];
		[NSTimer scheduledTimerWithTimeInterval:1.0 target:self selector:@selector(updateAntPositions) userInfo:nil repeats:YES];
    }
    return self;
}

-(void)updateAntPositions{
	MESSAGE(@"updating ant positions");
	for(int i = 0; i< [ants count]; i++){
		Ant *anAnt = [ants objectAtIndex:i];
		[anAnt doNextMove];
	}
	[self setNeedsDisplay];
}

- (void)drawRect:(CGRect)rect {
    // Drawing code
	MESSAGE(@"drawing");
	CGContextRef context = UIGraphicsGetCurrentContext();
	
	CGContextSetRGBStrokeColor(context, 1.0, 1.0, 1.0, 1.0);
	CGContextSetRGBFillColor(context, 1.0, 1.0, 1.0, 1.0);
	CGContextSetLineWidth(context, 5.0);	
	CGRect aRect;
	for(InteractionThing *aThing in [interactionThingLocations objectEnumerator]){
		MESSAGE(@"found an interesting thing");
		aRect.origin = [aThing getLocation];
		aRect.size = CGSizeMake(10, 10);
		CGContextAddRect(context, aRect);
		CGContextStrokePath(context);
	}
}


#pragma mark Ant DelegateMethods.

-(ProbeResults *)probeAreaInfrontOfAnt{

	return nil;
}

-(void)anAnt:(Ant *) hasStartedMovingInDirection:(Direction *) aDirection{
	
}

-(void)anAnthasStoppedMoving:(Ant *) anAnt{
	
}

-(void)anAnt:(Ant *) anAnt hasStartedTuringInDirection:(TurningDirection *) aTurningDirection{
	
}

-(void)anAnthasStoppedTurning:(Ant *) anAnt {
	
}

-(void)anAnt:(Ant *) anAnt hasPutDownAPheromone:(Pheromone *) aPheromone{
	
}



@end
