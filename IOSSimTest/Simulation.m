//
//  Simulation.m
//  IOSSimTest
//
//  Created by Daniel Barney on 8/3/10.
//  Copyright 2010 student. All rights reserved.
//

#import "Simulation.h"
#import "Threadable.h"

@implementation Simulation

+(void)go{
	[[Simulation alloc] init];
}

-(id)init{
	if(self = [super init]){
		
	}
	Engine *firstEngine = [[Engine alloc] init];
	[firstEngine retain];
	[firstEngine addDelegate:self];
	[firstEngine makeDefaultForCurrentThread];
	
	
	[[self cacheableCall:&running] repeat];
	[running retain];
	for(int count = 0; count < 10; count++){	
		for(int i = 0; i <200; i++){
			[running schedule:count];
		}
	}
	[[firstEngine scheduleEvent:60*60*24/10] stop];
	[firstEngine start];
	
	return self;
}


-(void)repeat{
	[running schedule:10];
}

-(void)Engine:(Engine*)theEngine willChangeToState:(State) aState{}

-(void)Engine:(Engine*)theEngine didChangeToState:(State) aState{
	if(aState == Finished){
		NSLog(@"Total Time Running: %@ Total Invocations: %@",[[theEngine runResults] objectForKey:@"Time Running"]
			  ,[[theEngine runResults] objectForKey:@"Total Invocations"]);
	}
	
}

	
	
@end
