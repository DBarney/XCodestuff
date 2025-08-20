//
//  GenericNode.m
//  Simulation
//
//  Created by Daniel Barney on 1/20/10.
//  Copyright 2010 __MyCompanyName__. All rights reserved.
//

#import <objc/objc-class.h>

#import "GenericFactory.h"
#import "SimEngine.h"


@interface DBEventProxy (Private)

-(void)newGeneration:(Generator *) aGenerator;
-(void)addToStepQueue:(StepQueue *)aQueue;
-(void)notifyAccumulator:(Accumulator *)anAccumulator;
-(void)resetAccumulator:(Accumulator *) anAccumulator;
-(void)sort:(Sorter *)aSorter;
-(void)resetSorter:(Sorter*) aSorter;
-(void)addToSorter:(Sorter*) aSorter;

@end

@interface GenericFactory (Dictionary_Building)

-(void)generateFactoryFromDictionary:(NSDictionary *) factoryData;

@end


@implementation GenericFactory

-(void)generateFactoryFromDictionary:(NSDictionary *) factoryData{
	static NSMutableDictionary *stringsForBuilding = nil;
	static NSMutableDictionary *classNames = nil;
	if(stringsForBuilding == nil){
		classNames = [[NSMutableDictionary alloc] init];
		stringsForBuilding = [[NSMutableDictionary alloc] init];
		//base objects
		[classNames setObject:@"StepQueue" forKey:@"Queue"];
		[classNames setObject:@"Sorter" forKey:@"Sorter"];
		[classNames setObject:@"Accumulator" forKey:@"Accumulator"];
		[classNames setObject:@"Generator" forKey:@"Generator"];
		[classNames setObject:@"Requirement" forKey:@"Requirement"];
		//properties that can be set
		
		[stringsForBuilding setObject:@"numberNeeded" forKey:@"Number Needed"];
		[stringsForBuilding setObject:@"timeTaken" forKey:@"Time Taken"];
		[stringsForBuilding setObject:@"numberGenerated" forKey:@"Number Generated"];
		[stringsForBuilding setObject:@"aSorter" forKey:@"Send To Be Sorted"];
		[stringsForBuilding setObject:@"nextQueues" forKey:@"Next Queues"];
		[stringsForBuilding setObject:@"requirements" forKey:@"Requirements"];
		[stringsForBuilding setObject:@"queue" forKey:@"Pull From"];
		[stringsForBuilding setObject:@"numberNeeded" forKey:@"Number"];
		[stringsForBuilding setObject:@"accumulator" forKey:@"Send To Accumulate"];
		[stringsForBuilding setObject:@"timeTaken" forKey:@"Finish Condition"];
		[stringsForBuilding setObject:@"isEndPoint" forKey:@"Is The End"];
		
		
		[stringsForBuilding setObject:queues forKey:@"Queue"];
		[stringsForBuilding setObject:sorters forKey:@"Sorter"];
		[stringsForBuilding setObject:accumulators forKey:@"Accumulator"];
		[stringsForBuilding setObject:generators forKey:@"Generator"];
	}
	for (NSString *name in [factoryData allKeys]) {
		NSDictionary *objectRepresentation = [factoryData objectForKey:name];
		NSString *kind = [classNames objectForKey:[objectRepresentation objectForKey:@"Kind"]];
		if(kind != nil){
			Class aClass = NSClassFromString(kind);
			id object = [[class_createInstance(aClass,0) init] retain];
			NSDictionary *data = [objectRepresentation objectForKey:@"Data"];
			for(NSString *key in [data allKeys]){
				if([key compare:@"Requirements"] == NSOrderedSame){
					NSMutableArray *reqs = [[NSMutableArray alloc] init];
					NSArray *ReqsData = [data objectForKey:key];
					for(NSDictionary *aData in ReqsData){
						Requirement *newReq = [[[Requirement alloc] init] retain];
						for(NSString *reqKey in [aData allKeys]){
							[newReq setValue:[aData objectForKey:reqKey] forKey:[stringsForBuilding objectForKey:reqKey]];
						}
						[reqs addObject:newReq];
					}
					[object setValue:reqs forKey:[stringsForBuilding objectForKey:key]];
				}else{
					[object setValue:[data objectForKey:key] forKey:[stringsForBuilding objectForKey:key]];
				}
			}
			
			[[stringsForBuilding objectForKey:[objectRepresentation objectForKey:@"Kind"]] setObject:object forKey:name];
		}else{
			MESSAGE(@"was not generated correctly");
			return;
		}
	}
	
	/*
	 now we need to set up all of the relationships that are defined.
	 */
	
	for(NSString *aKey in [generators allKeys]){
		Generator *aGen = [generators objectForKey:aKey];
		aGen.aSorter = [sorters objectForKey:aGen.aSorter];
		//we are also going to generate the events here.
	}
	
	for(NSString *aKey in [sorters allKeys]){
		Sorter  *aSorter = [sorters objectForKey:aKey];;
		NSMutableArray *Queues = [[NSMutableArray alloc] init];
		for(StepQueue *aQueue in aSorter.nextQueues){
			[Queues addObject:[queues objectForKey:aQueue]];
		}
		aSorter.nextQueues = Queues;
	}
	
	for(NSString *aKey in [queues allKeys]){
		StepQueue *aQueue = [queues objectForKey:aKey];
		aQueue.accumulator = [accumulators objectForKey:aQueue.accumulator];
	}
	
	for(NSString *aKey in [accumulators allKeys]){
		Accumulator  *anAccumulator = [accumulators objectForKey:aKey];
		anAccumulator.aSorter = [sorters objectForKey:anAccumulator.aSorter];
		for(Requirement *aReq in anAccumulator.requirements){
			aReq.queue = [queues objectForKey:aReq.queue];
		}
	}
	
	for(Generator *aGenerator in [generators allValues]){
		[[self ScheduleExecutionCall:aGenerator.timeTaken] newGeneration:aGenerator];
	}
	
	
	
}
-(id)initWithOptions:(NSDictionary *) options{
	if(self = [super init]){
		queues = [[NSMutableDictionary alloc] init];
		sorters = [[NSMutableDictionary alloc] init];
		accumulators = [[NSMutableDictionary alloc] init];
		generators = [[NSMutableDictionary alloc] init];
		/*
		 now we generate the objects that we are going to use.
		 */
		
		if([options objectForKey:@"Factory Structure"] != nil){
			[self generateFactoryFromDictionary:[options objectForKey:@"Factory Structure"]];
		}
	}
	return self;
}


-(void)newGeneration:(Generator *) aGenerator{
	for(int i =0; i < aGenerator.numberGenerated; i++){
		[[self ScheduleStateCall:1] addToSorter:aGenerator.aSorter];
	}
	
	[[self ScheduleExecutionCall:aGenerator.timeTaken] newGeneration:aGenerator];
}

-(void)addToStepQueue:(StepQueue*) aQueue{
	aQueue.queue = aQueue.queue +1;
	MESSAGE(@"queueing item");
	if (!aQueue.isEndPoint) {
		[[self ScheduleExecutionCall:0] notifyAccumulator:aQueue.accumulator];
	}else{
		MESSAGE(@"current finish condition: %i %i",aQueue.queue,aQueue.timeTaken);
		if (aQueue.queue >= aQueue.timeTaken) {
			[[SimEngine getSingleton] stop];
			MESSAGE(@"VICTORY");
		}
	}
}

-(void)notifyAccumulator:(Accumulator*) anAccumulator{
	if(!anAccumulator.isBusy){
		MESSAGE(@"accumulator is not busy");
		BOOL passed = YES;
		Requirement *aReq;
		for(int i = 0; (i < [anAccumulator.requirements count])&&(!anAccumulator.isBusy); i++){
			aReq = [anAccumulator.requirements objectAtIndex:i];
			if(aReq.queue.queue < aReq.numberNeeded){
				passed = NO;
				break;
			}
		}
		
		//might have to add in a semifore to make sure that two threads do not get into here are the same time.
		if(passed && !anAccumulator.isBusy){
			anAccumulator.isBusy = YES;
			Requirement *aReq;
			for(int i = 0; i < [anAccumulator.requirements count]; i++){
				aReq = [anAccumulator.requirements objectAtIndex:i];
				aReq.queue.queue -= aReq.numberNeeded;
				//if(aReq.queue.queue < 0){
//					NSLog(@"we took way too manny with our accumulator");
//					for(;i>-1; i--){
//						aReq = [anAccumulator.requirements objectAtIndex:i];
//						aReq.queue.queue += aReq.numberNeeded;
//					}
//					break;
//				}
			}
			[[self ScheduleStateCall:anAccumulator.timeTaken] addToSorter:anAccumulator.aSorter];
			[[self ScheduleStateCall:anAccumulator.timeTaken] resetAccumulator:anAccumulator];
		}
	}
}

-(void)resetAccumulator:(Accumulator *) anAccumulator{
	MESSAGE(@"resetting accumulator");
	anAccumulator.isBusy = NO;
	[[self ScheduleExecutionCall:0] notifyAccumulator:anAccumulator];
}

-(void)addToSorter:(Sorter*) aSorter{
	aSorter.queue++;
	[[self ScheduleExecutionCall:0] sort:aSorter];
}

-(void)sort:(Sorter*) aSorter{
	if(!aSorter.isBusy && aSorter.queue > 0){
		aSorter.isBusy = YES;
		aSorter.queue--;
		MESSAGE(@"sorter is not busy %i",aSorter.queue);
		StepQueue *queueToUse = [aSorter.nextQueues objectAtIndex:0];
		StepQueue *aQueue;
		for(int i = 0; i < [aSorter.nextQueues count]; i++){
			aQueue = [aSorter.nextQueues objectAtIndex:i];
			queueToUse = queueToUse.queue < aQueue.queue ? queueToUse:aQueue;
		}
//		if(aSorter.queue < 0){
//			NSLog(@"we sorted out way too manny things");
//		}
		[[self ScheduleStateCall:aSorter.timeTaken + queueToUse.timeTaken] addToStepQueue:queueToUse];
		[[self ScheduleStateCall:aSorter.timeTaken] resetSorter:aSorter];
	}

}

-(void)resetSorter:(Sorter*) aSorter{
	MESSAGE(@"resetting sorter");
	aSorter.isBusy = NO;
	[[self ScheduleExecutionCall:1] sort:aSorter];
}

-(void)dealloc{
	[queues release];
	[sorters release];
	[accumulators release];
	[super dealloc];
}

@end
