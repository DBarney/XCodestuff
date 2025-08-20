//
//  Ant.m
//  Colony
//
//  Created by Daniel on 12/29/08.
//  Copyright 2008 BYU-I. All rights reserved.
//

#import "Ant.h"


@implementation Ant

@synthesize delegate;

-(id)initAnt{
	currentAntBehavior = AntBehaviorExploring;
	foodLevel = 10.0;
	currentRun = 0;
	delegate = nil;
	return self;
}

-(void)doNextMove{
	if([delegate respondsToSelector:@selector(probeAreaInfrontOfAnt)]){
		ProbeResults *results = [delegate probeAreaInfrontOfAnt];
		
	}else{
		MESSAGE(@"not a valid delegate for the ant");
	}
}


@end
