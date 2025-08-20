//
//  SimEngine.h
//  Simulation
//
//  Created by Daniel on 12/12/09.
//  Copyright 2009 BYU-I. All rights reserved.
//

#import <Foundation/Foundation.h>

#import "EventProxy.h"




/*
 this is the interface that defines what an event is it also provides a mechanism for cacheing Events to be used later.
 */

@interface NSObject (NSObject_Trampoline)

-(EventProxy*)addTimeToNextCall:(int) time;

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
	EventProxy *futureEventHeader;
	
	int simulatedTime;
	int status;
	int simulationBehavior;
	
	int single;
	int multi;
	int continuous;
	int incorrect;
	
}

-(void)incrementContinious;
+(SimEngine*)getSingleton;

@property (nonatomic) int simulatedTime;
@end


@interface SimEngine (Public_Methods)


+(SimEngine*)NewWithOptions:(NSDictionary *)options;

-(void)schedule:(EventProxy *) event;

-(void)start;
-(void)stop;
@end
