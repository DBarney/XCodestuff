//
//  StructCategories.m
//  Simulation
//
//  Created by Daniel Barney on 1/20/10.
//  Copyright 2010 __MyCompanyName__. All rights reserved.
//

#import "StructCategories.h"

@implementation Generator

@synthesize aSorter,timeTaken,numberGenerated;

-(id)init{
	if(self = [super init]){
		timeTaken = 0;
		numberGenerated =0;
		aSorter = nil;
	}
	return self;
}

-(void)release{
	NSLog(@"release");
}

-(void)dealloc{
	NSLog(@"dealloc");
}

@end

@implementation StepQueue

@synthesize accumulator,isEndPoint,timeTaken,queue;

-(id)init{
	if(self = [super init]){
		accumulator = nil;
		isEndPoint = NO;
		timeTaken = 0;
		queue = 0;
	}
	return self;
}

-(NSString*) description{
	return [NSString stringWithFormat:@"<Accumulator : %@ Is The End : %i Time Taken : %i>",accumulator,isEndPoint,timeTaken];
}

-(void)release{
	NSLog(@"release");
}

-(void)dealloc{
	NSLog(@"dealloc");
}

@end

@implementation Sorter

@synthesize timeTaken,nextQueues,queue,isBusy;

-(id)init{
	if(self = [super init]){
		timeTaken = 0;
		nextQueues = nil;
		isBusy = NO;
	}
	return self;
}

-(NSString*) description{
	return [NSString stringWithFormat:@"<Time Taken : %i NextQueues : %@ Queue : %i Is Busy %i>",timeTaken,nextQueues,queue,isBusy];
}

-(void)release{
	NSLog(@"release");
}

-(void)dealloc{
	NSLog(@"dealloc");
}

@end

@implementation Accumulator

@synthesize timeTaken,aSorter,requirements,isBusy;

-(id)init{
	if(self = [super init]){
		timeTaken = 0;
		aSorter = nil;
		requirements = nil;
		isBusy = NO;
		theLock = [[NSLock alloc] init];
	}
	return self;
}

-(BOOL)tryLock{
	return [theLock tryLock];
}

-(void)unlock{
	[theLock unlock];
}

-(NSString*) description{
	return [NSString stringWithFormat:@"<Time Taken : %i Sorter : %@ Requrements : %@ Is Busy : %i>",timeTaken,aSorter,requirements,isBusy];
}

-(void)release{
	NSLog(@"release");
}

-(void)dealloc{
	NSLog(@"dealloc");
}

@end

@implementation Requirement

@synthesize numberNeeded,queue;

-(id)init{
	if(self = [super init]){
		numberNeeded = 0;
		queue = 0;
	}
	return self;
}

-(NSString*) description{
	return [NSString stringWithFormat:@"<Need %i From Queue : >",numberNeeded];
}

-(void)release{
	NSLog(@"release");
}

-(void)dealloc{
	NSLog(@"dealloc");
}

@end