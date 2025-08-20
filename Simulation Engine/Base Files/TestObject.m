//
//  TestObject.m
//  Simulation
//
//  Created by Daniel Barney on 1/2/10.
//  Copyright 2010 __MyCompanyName__. All rights reserved.
//

#import "TestObject.h"
#import "SimEngine.h"

@interface DBEventProxy (Private)

-(void)doneCleaning;
-(void)doneJob;
-(void)newJob;
-(void)newClean;
-(void)newProducts;

@end


@implementation TestObject

-(id)init{
	if(self = [super init]){
		numberCleaned = 0;
		numberWorked = 0;
		watingQueue = 0;
		isWorking = NO;
	}
	return self;
}

-(void)newJob{
	if(isWorking){
		//we are going to add onto our work queue.
		watingQueue++;
	}else{
		isWorking = YES;
		//going to start the next job
		[[self ForceScheduleNextCall:5*60 + (arc4random() % 6)] doneJob];
	}
}

-(void)doneJob{
	isWorking = NO;
	if((--watingQueue) >= 0){
		//in the next second we start any other jobs that have been stored off.
		[[self ForceScheduleNextCall:0] newJob];
	}
	//this will stop the machine from generating events
	if ((++numberWorked%1000) == 999) {
		//we restart the cleaning timer.
		[[self ForceScheduleNextCall:0] newClean];
		if(numberWorked > 300000){
			[[SimEngine getSingleton] stop];
		}
	}
	
}

-(void)doneCleaning{
	isWorking = NO;
}

-(void)newClean{
	isWorking = YES;
	//if marked for cleaning we are going to start the cleaning job, it takes 1 hour, 60min * 60sec
	[[self ForceScheduleNextCall:360] doneCleaning];
}

-(void) printOut:(NSString*) string{
	MESSAGE(@"%@",string);
}

-(void)newProducts{
	for (int i =0; i < 100; i++) {
		[[self ForceScheduleNextCall:0] newJob];
	}
	[[self ForceScheduleNextCall:8*60*60] newProducts];
}

@end
