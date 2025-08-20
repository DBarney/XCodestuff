//
//  SimEngine.m
//  Simulation
//
//  Created by Daniel on 12/12/09.
//  Copyright 2009 BYU-I. All rights reserved.
//

#import "SimEngine.h"
#import "TestObject.h"




@interface SimEngine (Private)

-(void)sort:(EventProxy*) event Into:(NSMutableArray *) eventArray;
-(SimEngine*)init:(NSDictionary *)options;

@end

@interface EventProxy (Private)

+(void)pushUnusedObject:(id)usedValue;
+(id)popOffUnusedObject;

@end



@implementation NSObject (NSObject_Trampoline)


-(id)addTimeToNextCall:(int) date{
	//we can not schedule anything for before the current time.
	if(date < 0){
		return nil;
	}else if(date == 0){
		[[SimEngine getSingleton] incrementContinious];
		return self;
	}
	EventProxy *anEvent = [EventProxy popOffUnusedObject];
	if(anEvent == nil){
		[EventProxy allocate:100];
		anEvent = [[EventProxy alloc] retain];
	}
	SimEngine *single = [SimEngine getSingleton];
	int time = [single simulatedTime];
	time = time + date;
	anEvent.target = self;
	anEvent->callTime = time;
//	[anEvent setCallTime: [[SimEngine getSingleton] simulatedTime] + date];
	return anEvent;
}

@end





@implementation SimEngine 
@synthesize simulatedTime;

/*
static SimEngine *singleton;

+(void)initialize{
	if(singleton == nil){
		singleton = [[super allocWithZone:NULL] init:nil];
	}
}
*/

+(SimEngine*)getSingleton{
	static SimEngine *singleton = nil;
	if(singleton == nil){
		singleton = [[super allocWithZone:NULL] init:nil];
	}
	return singleton;
}

+ (id)allocWithZone:(NSZone *)zone
{
    return [self getSingleton];
}

- (id)copyWithZone:(NSZone *)zone
{
    return self;
}

- (id)retain
{
    return self;
}

- (NSUInteger)retainCount
{
    return NSUIntegerMax;  //denotes an object that cannot be released
}

- (void)release
{
    //do nothing
}

- (id)autorelease
{
    return self;
}

-(void)incrementContinious{
	continuous++;
}

-(SimEngine*)init:(NSDictionary *)options{
	if(self = [super init]){
		simulatedTime = 0;
		status = ENGINE_STOPPED;
		simulationBehavior = BEHAVIOR_PARALLEL;
		
		single = 0;
		multi = 0;
		continuous = 0;
		incorrect = 0;
	}
	return self;
}

-(void)schedule:(EventProxy *) event{
	if (futureEventHeader == nil || futureEventHeader->callTime >= event->callTime) {
		event->next = futureEventHeader;
		futureEventHeader = event;
	} else {
		EventProxy* current = futureEventHeader;
		while (current->next != nil && current->next->callTime < event->callTime) {
			current = current->next;
		}
		event->next = current->next; 
		current->next = event;
	}
}




-(void)start{
	if(status == ENGINE_STOPPED){
		status = ENGINE_STARTING;
		/*
		 this is where we start up everything that we need to.
		 */
		
		[NSThread detachNewThreadSelector:@selector(runLoop) toTarget:self withObject:nil];
		//[self runLoop];
		
	}
}

-(void)stop{
	if(status == ENGINE_RUNNING){
		/*
		 any thing that we need to stop and shut down we put in here.
		 */
		status = ENGINE_STOPPING;
	}
}

-(oneway void)runLoop{
	NSAutoreleasePool *aPool = [[NSAutoreleasePool alloc] init];
	NEEDMESSAGE(@"starting the loop");
	NSDate *simulatedStartDate = [self simulatedTime];
	[simulatedStartDate retain];
	
	void (^mainLoopBlock)(void);
	__block void (^setupUpBlock)(void);
	__block void (^executeBlock)(void);
	
	__block int total = 0;
	__block BOOL isWrong = NO;
	__block	EventProxy *previous;
	
	if(simulationBehavior == BEHAVIOR_PARALLEL){
		
#define NUM_PROCESSORS 4
		setupUpBlock = ^{
			NEEDMESSAGE(@"Parallel Behavior started");
		};//end of block
		
		executeBlock = 	^{
			int count =0;
			EventProxy *temp = futureEventHeader;
			for(;temp!= nil && count < NUM_PROCESSORS*2-1 && temp->callTime == simulatedTime; count++){
				temp = temp->next;
			}
			if(NO && count < NUM_PROCESSORS*2-1){
				while (futureEventHeader != nil && futureEventHeader->callTime == simulatedTime) {
					if (isWrong) {
						incorrect++;
					}
					single++;
					[futureEventHeader invoke];
					previous = futureEventHeader;
					
					//to make multi threaded we advance this a few times.
					futureEventHeader = futureEventHeader->next;
				}
			}else{
				
				dispatch_apply(NUM_PROCESSORS, dispatch_get_global_queue(0, 0), ^(size_t i){
					EventProxy *current = nil;
					while(YES){
						BOOL passed = NO;
						@synchronized(futureEventHeader){
							if(futureEventHeader != nil && futureEventHeader->callTime == simulatedTime){
								passed = YES;
								current = futureEventHeader;
								futureEventHeader = futureEventHeader->next;
							}
						}
						
						if(futureEventHeader == current){
							NSLog(@"some thing has gone wrong");
						}
						
						if(passed){
							multi++;
							[current invoke];
						}else{
							if(current != nil && (current->next == nil || current->next->callTime != simulatedTime)){
								previous = current;
							}
							break;
						}
					}
				});
				
				//now we need to set the future event thing so that we start out correctly.
			}
		};//end of block
		
	}else if(simulationBehavior == BEHAVIOR_SINGLE){
		
		setupUpBlock = ^{
			NEEDMESSAGE(@"Single Threaded Behavior started");
		};//end of block
		
		executeBlock = ^{
			while (futureEventHeader != nil && futureEventHeader->callTime == simulatedTime) {
				if (isWrong) {
					incorrect++;
				}
				single++;
				[futureEventHeader invoke];
				previous = futureEventHeader;
				
				//to make multi threaded we advance this a few times.
				futureEventHeader = futureEventHeader->next;
			}
			previous->next = nil;
		};//end of block
		
	}else if(simulationBehavior == BEHAVIOR_MIX){
		setupUpBlock = ^{
			NEEDMESSAGE(@"Mixed Behavior Started  -- NOT YET IMPLEMENTED--");
		};
		
		executeBlock = ^{
			//do nothing because I have not idea how to do this yet.
		};
		
	}
	mainLoopBlock = ^{
		setupUpBlock();
		status = ENGINE_RUNNING;
		while(futureEventHeader != nil && status != ENGINE_STOPPING){
			NSAutoreleasePool *loopPool = [[NSAutoreleasePool alloc] init];
			
			if(simulatedTime > futureEventHeader->callTime){
				isWrong = YES;
			}
			simulatedTime = futureEventHeader->callTime;
			
			//execution block
			EventProxy *start = futureEventHeader;
//			NSLog(@"future event list : %@",futureEventHeader);
			executeBlock();
			[EventProxy pushHead:start andTail:previous];
			[loopPool release];
			
		}
		
	};//end of block
	
	//now we start our simulation running by calling the blocks.
	
	NSDate *start = [NSDate date];
	mainLoopBlock();
	NSDate *end = [NSDate date];
	
	status = ENGINE_STOPPED;
	NEEDMESSAGE(@"\n\nstart Time : %@ \nend Time : %@\nsimulated Time : %@",start,end,[start dateByAddingTimeInterval:self.simulatedTime]);
	NSTimeInterval interval = simulatedTime;
	
	int seconds = interval;
	int minutes = seconds/60;
	seconds = seconds - minutes*60;
	int hours = minutes/60;
	minutes = minutes - hours *60;
	int days = hours/24;
	hours = hours - days*24;
	int years = days/356;
	days = days - years*356;
	
	
	NEEDMESSAGE(@"\n\nTotal Time Spent:\nyears:\t\t%i \ndays:\t\t%i\nhours:\t\t%i\nminutes:\t%i\nseconds:\t%i",years,days,hours,minutes,seconds);
	
	NEEDMESSAGE(@"\n\nSingle: %i  Multi: %i Continuous: %i Total: %i\nNumber Inserted Incorrectly: %i Percentage: %f\nTime Taken: %f seconds\nInvocations per Second %f"
				,single,multi,continuous,single+multi+continuous,incorrect,(1.0*incorrect)/(single+multi),([end timeIntervalSinceDate:start]),(single+multi)/([end timeIntervalSinceDate:start]));
	//now we clean up all the EventProxies we have made.
	EventProxy *proxy = [EventProxy popOffUnusedObject];
	if(proxy != nil){
		do {
			free(proxy);
		} while ((proxy = [EventProxy popOffUnusedObject]) != nil);
	}
	[aPool release];
	exit(0);
}


@end
