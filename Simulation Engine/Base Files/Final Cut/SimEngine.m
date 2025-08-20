//
//  SimEngine.m
//  Simulation
//
//  Created by Daniel on 12/12/09.
//  Copyright 2009 BYU-I. All rights reserved.
//

#import "SimEngine.h"


#import <assert.h>
#import <CoreServices/CoreServices.h>
#import <mach/mach.h>
#import <mach/mach_time.h>
#import <unistd.h>


@interface SimEngine (Private)

-(void)sort:(EventProxy*) event Into:(NSMutableArray *) eventArray;
-(SimEngine*)init:(NSDictionary *)options;

@end


@interface NSObject (Private)

-(id)getProxy:(int) date;

@end



@implementation NSObject (NSObject_EventProxy)



-(id)ScheduleStateCall:(int) date{
	//this check allows us to send the message to the original object instead of a proxy that will be scheduled
	
	//the first bit on the integer is a flag to show that it a State or Execution event
	if(date == 0 && (([SimEngine getSingleton]->simulatedTime & 1) == 1)){
		//just a little bit of tracking that will be removed later on
		[SimEngine getSingleton]->continuous++;
		return self;
	}else{
		//we schedule this event as a State event
		return [self getProxy:(date<<0x1) + 1];
	}
	
}
-(id)ScheduleExecutionCall:(int) date{
	if(date == 0 && (([SimEngine getSingleton]->simulatedTime & 1) == 0)){
		[SimEngine getSingleton]->continuous++;
		return self;
	}else{
		//notice how there is no + 1 as there is for a state event, this causes all execution events to run before any state events
		return [self getProxy:(date<<0x1)];
	}
}

-(id)getProxy:(int) date{
	
	//we can not schedule anything for before the current time.
	if(date < 0){
		return nil;
	}
	//we get a cached EventProxy from a stack I have made.
	EventProxy *anEvent = [EventProxy popOffUnusedObject];
	//if there was nothing on the stack we generate a whole ton more of them. this can really be optimized a bit better than it has been.
	if(anEvent == nil){
		MESSAGE(@"allocating new one");
		[EventProxy allocate:100];
		anEvent = [[EventProxy alloc] retain];
	}
	
	//this is just a check that i put in while the engine is under development so that I can see what is going on.
	if(anEvent->hasBeenSet || anEvent->callTime > 0 || anEvent == nil){
		MESSAGE(@"something has been incorrectly discarded");
	}
	//I do not want the current time of the simulation engine to have the state flag attached to it, this should do it for now.
	anEvent->callTime = ([SimEngine getSingleton]->simulatedTime & 0xfffffffffffffffe) + date;
	//I set the target of the Event.
	anEvent.target = self;
	//the event proxy is returned so that it can intercept the message that will be sent to it.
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
		singleton = [[[super allocWithZone:NULL] init] setUpWith:nil];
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

-(SimEngine*)init{
	if(self = [super init]){
		simulatedTime = 0;
		status = ENGINE_STOPPED;
				
		multiTimeSpent = 0;
		singleTimeSpent = 0;
		timeGettingTimeSpent = 0;
		sortingTime = 0;
		
		single = 0;
		multi = 0;
		continuous = 0;
		incorrect = 0;
		
		calls = 0;
		slices = 0;
		averageCallsPerSlice = 0.0;
		
		
		NUM_PROCESSORS = -1;
	}
	return self;
}

-(id)setUpWith:(NSDictionary *)data{
	
	int DEFAULT_STATE = BEHAVIOR_PARALLEL;
	int DEFAULT_THREAD_COUNT = 4;
	int DEFAULT_ARRAY_COUNT_MINE = 12;
	
	if(data != nil && [data objectForKey:@"state"] != nil){
		DEFAULT_STATE = [[data objectForKey:@"state"] intValue];
		MESSAGE(@"setting DEFAULT_STATE %i",DEFAULT_STATE);
	}
	
	if(data != nil && [data objectForKey:@"threads"] != nil){
		DEFAULT_THREAD_COUNT = [[data objectForKey:@"threads"] intValue];
		MESSAGE(@"setting DEFAULT_THREAD_COUNT %i",DEFAULT_THREAD_COUNT);
		
	}
	
	if(data != nil && [data objectForKey:@"arrays"] != nil){
		DEFAULT_ARRAY_COUNT_MINE = [[data objectForKey:@"arrays"] intValue];
		MESSAGE(@"setting DEFAULT_ARRAY_COUNT %i",DEFAULT_ARRAY_COUNT_MINE);
	}
	
	simulationBehavior = DEFAULT_STATE;
	
	NUM_PROCESSORS = DEFAULT_THREAD_COUNT;
	NUM_PROCESSORS_FOR_USE = DEFAULT_THREAD_COUNT;
	CUTOFF = DEFAULT_THREAD_COUNT;
	NUM_ARRAYS = DEFAULT_ARRAY_COUNT_MINE;
	NUM_ARRAYS_FOR_SORTING = DEFAULT_ARRAY_COUNT_MINE;
	SLSetUp(&futureEventList,DEFAULT_ARRAY_COUNT_MINE);
	
	return self;
}

-(void)schedule:(EventProxy *) event{
	SLInsert(futureEventList, event);
}




-(void)start{
	if(status == ENGINE_STOPPED){
		
		if(NUM_PROCESSORS == -1){
			[self setUpWith:nil];
		}
		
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
	MESSAGE("starting the loop");
	NSDate *simulatedStartDate = [NSDate dateWithTimeIntervalSinceNow:[self simulatedTime]];
	[simulatedStartDate retain];
	
    static mach_timebase_info_data_t    sTimebaseInfo;
	
	
	void (^mainLoopBlock)(void);
	__block void (^setupUpBlock)(void);
	__block void (^getCurrentTime)(void);
	__block void (^executeBlock)(void);
	__block void (^finishUp)(void);
	
	__block int total = 0;
	__block BOOL isWrong = NO;
	
	dispatch_semaphore_t check_time_sem = dispatch_semaphore_create(0);
	
	if(simulationBehavior == BEHAVIOR_PARALLEL){
		
		dispatch_semaphore_t wait_sem = dispatch_semaphore_create(0);
		__block int numberOfThreads = 0;
		__block int decrementer = 0;
		setupUpBlock = ^{
			MESSAGE("Parallel Behavior started");
			for(int threadCount = 0; threadCount < NUM_PROCESSORS; threadCount++){
				dispatch_async(dispatch_get_global_queue(0, 0), ^{
					BOOL released = NO;
					
					while (YES) {
						dispatch_semaphore_wait(wait_sem, DISPATCH_TIME_FOREVER);
						released = NO;
						
						EventProxy *head = nil;
						EventProxy *tail = nil;
						int random = rand()%NUM_ARRAYS;
						int totalEvents = 0;
						for(int i = 0; i < NUM_ARRAYS; i++){
							
							totalEvents += SLAppendSomeEvents(futureEventList, &head, &tail, (random + i)%NUM_ARRAYS);
							
							/*
							 this is kind of interesting, number of threads might be the original number or it might not depending on 
							 how fast the simulation is getting through this part and finishing up with the next bit of code where
							 numberOfThreads is being decremented.
							 
							 later on in the code where number of threads is being decremented, I am incrementing the counter so that
							 numberOfThreads+decrementor != 0 will still work.
							 */
							
							if(numberOfThreads+decrementer != 0 && totalEvents >= ((averageCallsPerSlice - totalEvents)/(numberOfThreads+decrementer))){
								int tempCount = 0;
								@synchronized(@"decrementor"){
									decrementer--;
									tempCount = numberOfThreads+decrementer;
								}
								if(tempCount != 0){
									break;
								}
							}
						}
						
						
						/*
						 now we execute the group
						 */
						EventProxy *temp = head;
						while (temp != nil) {
							uint64_t tempTime = mach_absolute_time();
							[temp executeInvocation];
							multiTimeSpent = multiTimeSpent + mach_absolute_time() - tempTime;
							
							temp = temp->next;
						}
						if(head != nil){
							[EventProxy pushHead:head andTail:tail];
						}
						
						//and we stop this thread. and wait for all of the other threads to stop.
						
						@synchronized(@"data collecting"){
							multi += totalEvents;
							calls += totalEvents;
						}
						
						@synchronized(@"decrementor"){
							decrementer++;
							numberOfThreads--;
							//we reuse tempCount to keep track of the number of threads
							totalEvents = numberOfThreads;
						}
						
						released = (totalEvents == 0);
						if(totalEvents == 0){
							//we signal the main thread that all threads have completed.
							dispatch_semaphore_signal(check_time_sem);
						}
											
					}//end of while loop
					/*
					 if we get down here that means that the simulation is finished.
					 */
					MESSAGE(@"A thread has stopped");
				});//end of dispatch_async
			}//end of for loop for thread generation
		};//end of block
		
		
		getCurrentTime = ^{
			uint64_t temp = mach_absolute_time();
			simulatedTime =  SLGetCurrentTime(futureEventList);
			timeGettingTimeSpent = timeGettingTimeSpent + mach_absolute_time() - temp;
		};//end of block
		
		executeBlock = ^{
			//now we allow the other threads to start back up
			decrementer = 0;
			numberOfThreads = NUM_PROCESSORS_FOR_USE;
			
			for(int i =0; i < NUM_PROCESSORS_FOR_USE; i++){
				dispatch_semaphore_signal(wait_sem);
			}
			
			/*
			 now we need to do some math to find out how manny threads we need to awake.
			 */
			
			dispatch_semaphore_wait(check_time_sem, DISPATCH_TIME_FOREVER);
		};
		
		
		finishUp = ^{
		};
		
	}else if(simulationBehavior == BEHAVIOR_SINGLE){
		
		__block EventProxy *start;
		__block EventProxy *end;
		
		setupUpBlock = ^{
			MESSAGE("Single Threaded Behavior started");
		};//end of block
		
		getCurrentTime = ^{
			uint64_t tempTime = mach_absolute_time();
			simulatedTime =  SLGetCurrentTime(futureEventList);
			timeGettingTimeSpent = timeGettingTimeSpent + mach_absolute_time() - tempTime;
		};//end of block
		
		executeBlock = ^{
			
			/*
			uint64_t tempTime = mach_absolute_time();
			
			EventProxy *currentEvents = nil;
			EventProxy *end;
			for(int i = 0; i< NUM_ARRAYS; i++){
				futureEventList->canInsert[i] = YES;
					if(futureEventList->futureEvents[i] != nil){
					EventProxy *prev;
					EventProxy *temp = futureEventList->futureEvents[i];
					
					while (temp != nil && temp->callTime == simulatedTime) {
						prev = temp;
						temp = temp->next;
					}
					
					prev->next = currentEvents;
					if(currentEvents == nil){
						end = prev;
					}
					currentEvents = futureEventList->futureEvents[i];
					futureEventList->futureEvents[i] = temp;
				}
			}
			EventProxy *temp = currentEvents;
			while (temp != nil) {
				if (isWrong) {
					incorrect++;
				}
				single++;
				calls++;
				[temp executeInvocation];
				
				temp = temp->next;
			}
			
			[EventProxy pushHead:currentEvents andTail:end];
			singleTimeSpent = singleTimeSpent + mach_absolute_time() - tempTime;
			 
			 */
		};//end of block
		
		
		finishUp = ^{
			//do nothing
		};
		
	}else if(simulationBehavior == BEHAVIOR_MIX){
		setupUpBlock = ^{
			MESSAGE("Mixed Behavior Started  -- NOT YET IMPLEMENTED--");
		};
		
		getCurrentTime = ^{
			//have not set this up yet.
		};//end of block
		
		executeBlock = ^{
			//do nothing because I have not idea how to do this yet.
		};
		
		finishUp = ^{
			//do nothing
		};
		
	}
	mainLoopBlock = ^{
		setupUpBlock();
		status = ENGINE_RUNNING;
		while(status != ENGINE_STOPPING){
			NSAutoreleasePool *loopPool = [[NSAutoreleasePool alloc] init];
			//we do some maths to find out how manny were inserted
			slices++;
			/*			
			 //average
			 averageCallsPerSlice = (averageCallsPerSlice * (1.0*slices-1)/(slices) + calls * (1.0/slices));
			 /*/			
			//weighted average
			averageCallsPerSlice = (averageCallsPerSlice * 4/5 + calls * 1/5);
			//*/	
			
			calls = 0;
			getCurrentTime();
			
			executeBlock();
			
			
			[loopPool release];
			
		}
		
	};//end of block
	
	//now we start our simulation running by calling the blocks.
	
	NSDate *start = [NSDate date];
	mainLoopBlock();
	NSDate *end = [NSDate date];
	finishUp();
	
	status = ENGINE_STOPPED;
	MESSAGE(@"\n\nstart Time : %@ \nend Time : %@\nsimulated Time : %@",start,end,[start dateByAddingTimeInterval:(self.simulatedTime>>1)]);
	NSTimeInterval interval = simulatedTime>>1;
	
	int seconds = interval;
	int minutes = seconds/60;
	seconds = seconds - minutes*60;
	int hours = minutes/60;
	minutes = minutes - hours *60;
	int days = hours/24;
	hours = hours - days*24;
	int years = days/356;
	days = days - years*356;
	
	
	NEEDMESSAGE("%i\t%i\t%i\t%i\t%i",years,days,hours,minutes,seconds);
	
	NEEDMESSAGE("\t%i\t%i\t%i\t%i\t%i\t%f\t%f\t%f"
				,single,multi,continuous,single+multi+continuous,incorrect,(1.0*incorrect)/(single+multi),([end timeIntervalSinceDate:start]),(single+multi)/([end timeIntervalSinceDate:start]));
	
	
	if ( sTimebaseInfo.denom == 0 ) {
        (void) mach_timebase_info(&sTimebaseInfo);
    }
	
    // Do the maths.  We hope that the multiplication doesn't
    // overflow; the price you pay for working in fixed point.
	
	double singleTime = (1.0/1000000000)*singleTimeSpent * sTimebaseInfo.numer / sTimebaseInfo.denom;
	double multiTime = (1.0/1000000000)*multiTimeSpent * sTimebaseInfo.numer / sTimebaseInfo.denom;
	double timeTime = (1.0/1000000000)*timeGettingTimeSpent * sTimebaseInfo.numer / sTimebaseInfo.denom;
	double sortTime = (1.0/1000000000)*sortingTime * sTimebaseInfo.numer / sTimebaseInfo.denom;
	
//	
//	NEEDMESSAGE("Time Spent Single : %f",singleTime);
//	NEEDMESSAGE("Time Spent Multi : %f",multiTime);
//	NEEDMESSAGE("Time Spent getting time : %f",timeTime);
//	NEEDMESSAGE("Time Spent Sorting : %f",sortTime);
//	NEEDMESSAGE("Average insertions per slice : %f",averageCallsPerSlice);
	
	
	NEEDMESSAGE("\t%f",singleTime);
	NEEDMESSAGE("\t%f",multiTime);
	NEEDMESSAGE("\t%f",timeTime);
	NEEDMESSAGE("\t%f",sortTime);
	NEEDMESSAGE("\t%f",averageCallsPerSlice);
	
	
	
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
