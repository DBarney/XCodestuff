//
//  SimEngine.h
//  Simulation
//
//  Created by Daniel on 12/12/09.
//  Copyright 2009 BYU-I. All rights reserved.
//

#import <Foundation/Foundation.h>

#import "EventProxy.h"
#import "SplitList.h"


/*
 this is the interface that defines what an event is it also provides a mechanism for cacheing Events to be used later.
 */

@interface NSObject (NSObject_EventProxy)

-(id)ScheduleStateCall:(int) date;
-(id)ScheduleExecutionCall:(int) date;

@end

/*
 definition so that delegate can access.
 */

#define ENGINE_STOPPED 0
#define ENGINE_STARTING 1
#define ENGINE_RUNNING 2
#define ENGINE_STOPPING 3

#define BEHAVIOR_SINGLE 0
#define BEHAVIOR_PARALLEL 1
#define BEHAVIOR_MIX 2

@interface SimEngine : NSObject {
	
	struct SplitList *futureEventList;
	
	int status;
	int simulationBehavior;
	
	int single;
	int multi;
	int incorrect;
	
	double averageCallsPerSlice;
	
	int NUM_PROCESSORS;
	int NUM_PROCESSORS_FOR_USE;
	int NUM_ARRAYS;
	int NUM_ARRAYS_FOR_SORTING;
	int CUTOFF;
	
@public
	int simulatedTime;
	int continuous;
	int calls;
	int slices;
	
	uint64_t multiTimeSpent;
	uint64_t singleTimeSpent;
	uint64_t timeGettingTimeSpent;
	uint64_t sortingTime;
	
}

+(SimEngine*)getSingleton;

@property (nonatomic) int simulatedTime;
@end


@interface SimEngine (Public_Methods)


+(SimEngine*)NewWithOptions:(NSDictionary *)options;
-(id)setUpWith:(NSDictionary *)data;

-(void)schedule:(EventProxy *) event;

-(void)start;
-(void)stop;
@end
