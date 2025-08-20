//
//  Engine.m
//  ThreadableRuntime
//
//  Created by Daniel Barney on 7/23/10.
//  Copyright 2010 student. All rights reserved.
//

#import "EventProxy.h"
#import "Engine.h"

//for keeping track of time

#import <mach/mach.h>
#import <mach/mach_time.h>
#import <unistd.h>

@interface EventProxy (Private)
EventProxy * getCached(Event);
@end

@implementation NSObject (NSObject_engine)

-(NSObject *) delay:(int) delay condition:(NSNumber *) theCondition type:(Event)type{
	if(delay == 0){
		return self;
	}
	
	EventProxy *anEvent = getCached(type);
	Engine *current = [Engine defaultForThread];
	anEvent->callTime = current->simulatedTime + delay;
	
	//I set the target of the Event.
	anEvent->target = self;
	anEvent->count = theCondition;
	anEvent->type = type;
	
	//the event proxy is returned so that it can intercept the message that will be sent to it.
	return (NSObject*)anEvent;
	
}


-(NSObject*) loopEvery:(int) delay untilFalse:(NSNumber*) condition{
	return [self delay:delay condition:condition type:eventCondition];
}

-(NSObject*) loopEvery:(int) delay for:(int)count{
	//we subtract 1 from the number of times that it should execute so that we do not have to do this before a check.
	return [self delay:delay condition:[NSNumber numberWithInt:count-1] type:eventCount];
}

-(NSObject*) scheduleEvent:(int) delay{
	return [self delay:delay condition:NULL type:eventSingle];
}

-(NSObject*) cacheableCall:(Call**) theCall{
	Call *aCall = [[[Call alloc] init] retain];
	aCall.target = self;
	(*theCall) = aCall;
	return [aCall setMessage];
}

@end

@implementation Engine
@synthesize mode,state,weightedAverage,runResults,signalEveryCycle;

+(Engine *)defaultForThread{
	return [[[NSThread currentThread] threadDictionary] objectForKey:@"currentEngine"];
}

-(void)makeDefaultForCurrentThread{
	[[[NSThread currentThread] threadDictionary] setObject:self forKey:@"currentEngine"];
}

-(void)removeDefaultForCurrentThread{
	[[[NSThread currentThread] threadDictionary] removeObjectForKey:@"currentEngine"];
}

- (id)init{
    if (self = [super init] ) {
		//I need this so that the Event Proxies are loaded into memory correctly.
		[EventProxy alloc];
		listCount = 130;
		SLSetUp(&futureEventList,listCount);
		mode = Full;
		signalEveryCycle = NO;
		weightedAverage = NO;
		threads = [[NSProcessInfo processInfo] activeProcessorCount];
		realTimeTimer = NULL;
		interval = 0;
		self.runResults = [[NSMutableDictionary alloc] init];
		delegates = [[[NSMutableArray alloc] init] retain];
		
		willCall = [NSInvocation invocationWithMethodSignature:[self methodSignatureForSelector:@selector(Engine:willChangeToState:)]];
		[willCall setSelector:@selector(Engine:willChangeToState:)];
		[willCall setArgument:&self atIndex:2];
		[willCall retain];
		
		didCall = [NSInvocation invocationWithMethodSignature:[self methodSignatureForSelector:@selector(Engine:didChangeToState:)]];
		[didCall setSelector:@selector(Engine:didChangeToState:)];
		[didCall setArgument:&self atIndex:2];
		[didCall retain];
	}
	return self;
}

-(NSMutableDictionary*)runResults{
	return runResults;
}

-(void)useWeightedAverage:(BOOL) yesORno{
	weightedAverage = yesORno;
}

-(void)setThreadCount:(int) newCount{
	if(state == Standby){
		threads = newCount;
	}
}

-(void)setListCount:(int)newLC{
	if(state == Standby){
		listCount = newLC;
	}
}

-(void)setMode:(Mode) newMode{
	if(state == Standby){
		mode = newMode;
	}
}

-(void)setRealtimeInterval:(double)seconds{
	if(mode == Realtime){
		interval = seconds;
		if(realTimeTimer != NULL){
		   [realTimeTimer invalidate];
			realTimeTimer = [NSTimer	scheduledTimerWithTimeInterval:self->interval*(nextFutureTime - simulatedTime) 
															 target:self selector:@selector(timerStep:) userInfo:nil repeats:NO];
			state = RecheckTime;
		}
	}
}


-(void)addDelegate:(id<EngineDelegate>) aDelegate{
	if(![delegates containsObject:aDelegate]){
		[delegates addObject:aDelegate];
	}
}

-(void)removeDelegate:(id<EngineDelegate>) aDelegate{
	if([delegates containsObject:aDelegate]){
		[delegates removeObject:aDelegate];
	}
}

-(void)Engine:(Engine*)theEngine willChangeToState:(State) aState{}
-(void)Engine:(Engine*)theEngine didChangeToState:(State) aState{}

-(void)signal:(State) aState with:(SEL) selector and:(NSInvocation *) call{
	for(int i = 0; i < [delegates count]; i++){
		if ([[delegates objectAtIndex:i] respondsToSelector:selector]) {
			[call setTarget:[delegates objectAtIndex:i]];
			 [call invoke];
		}
	}
}

-(void)signalStateWillChange:(State) aState{
	[willCall setArgument:&aState atIndex:3];
	[self signal:aState with:@selector(Engine:willChangeToState:) and:willCall];
}

-(void)signalStateDidChange:(State) aState{
	[didCall setArgument:&aState atIndex:3];
	[self signal:aState with:@selector(Engine:didChangeToState:) and:didCall];
}

/*
 this is where i need to make sure that all of everything is removed and stopped for this engine
 */
-(void)dealloc{
	[super dealloc];
}

-(void)reset{
	if(state == Finished){
		/*
		 this is where i can put everything so that the engine can completely reset it self.
		 */
		state = Standby;
	}
}

-(void)start{
	if(state == Standby){
		state = Starting;
		engineThread = [[NSThread alloc] initWithTarget:self selector:@selector(MainLoop) object:nil];
		[engineThread start];
	}
}

-(void)startSteppingEvery:(NSTimeInterval) seconds{
	if(state == Standby && mode == Realtime){
		interval = seconds;
		[self start];
	}
}

-(void)stop{
	if(state == Running){
		state = Stopping;
		if(mode == Realtime){
			NSLog(@"making the state stopping");
		}
		//this will stop the engine if running in step mode
		if(mode == Step){
			dispatch_semaphore_signal(pause_sem);
		}
	}
}

-(void)pause{
	//need to enforce that the engine is running in a mode that supports pausing
	if((state == Running && mode == Full) || (mode == Realtime && realTimeTimer == NULL)){
		state = Pausing;
	}else if(mode == Realtime && realTimeTimer != NULL){
		state = Pausing;
		[realTimeTimer invalidate];
		realTimeTimer = NULL;
	}
}

-(void)resume{
	//if it is paused, then we should resume it.
	if(state == Paused){
		state = Resuming;
		dispatch_semaphore_signal(pause_sem);

	//it is in this state and mode because it was paused while it was waiting for the next Realtime slice.
	}else if(mode == Realtime && state == Pausing){
		NSLog(@"scheduling timer");
		//the schedules an event for that time into the future
		realTimeTimer = [NSTimer	scheduledTimerWithTimeInterval:self->interval*(nextFutureTime - simulatedTime) 
									target:self selector:@selector(timerStep:) userInfo:nil repeats:NO];
		state = RecheckTime;
	}
}
- (void)timerStep:(NSTimer*)theTimer{
	realTimeTimer = NULL;
	[self step];
}
-(void)step{
	//enforce that the enigne is running in Step mode
	if(mode == Step && state == Paused){
		state = Resuming;
		dispatch_semaphore_signal(step_sem);
	}else if (mode == Realtime) {
		NSLog(@"resuming");
		dispatch_semaphore_signal(step_sem);
	}
}

//these are two static variables that are used to share data between active and inactive threads

int numberOfThreads = 0;
static int decrementer = 0;

-(void)ThreadLoop{
	NSLog(@"new thread");
	[self makeDefaultForCurrentThread];
	NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
	while (state != Stopping) {
		NSAutoreleasePool *loopPool = [[NSAutoreleasePool alloc] init];
		dispatch_semaphore_wait(wait_sem, DISPATCH_TIME_FOREVER);
		int arrayCount = SLGetArrayCount(futureEventList);
		struct SLNode *head = nil;
		struct SLNode *tail = nil;
		//we want to start at a random position in the array of lits
		int random = rand() % arrayCount;
		int totalEvents = 0;
		for(int i = 0; i < arrayCount; i++){
			
			totalEvents += SLAppendSomeEvents(futureEventList, &head, &tail, (random + i) % arrayCount);
			
			/*
			 this is kind of interesting, number of threads might be the original number or it might not depending on 
			 how fast the simulation is getting through this part and finishing up with the next bit of code where
			 numberOfThreads is being decremented.
			 
			 solution:
			 later on in the code where number of threads is being decremented, I am incrementing the counter so that
			 numberOfThreads+decrementor != 0 will still work.
			 */
			
			if(numberOfThreads+decrementer != 0 && totalEvents >= ((averageCallsPerSlice - totalEvents)/(numberOfThreads+decrementer))){
				@synchronized(@"decrementor"){
					decrementer--;
					//this will allow threads that gather their amount of events to exit early without having to check all of the 
					//lists of events.
					if(numberOfThreads+decrementer != 0){
						break;
					}
				}
			}
		}
		
		
		/*
		 now we execute the group
		 */
		struct SLNode *temp = head;
		while (temp != nil) {
			invokeAndAdvance(futureEventList,&temp);
		}
		if(head != nil){
			pushHeadAndTail(&unused,head,tail);
		}
		
		//and we stop this thread. and wait for all of the other threads to stop.
		
		@synchronized(@"decrementor"){
			decrementer++;
			numberOfThreads--;
			//we add in how manny events we have executed into the count for this slice.
			calls += totalEvents;
			//we reuse tempCount to keep track of the number of threads
			totalEvents = numberOfThreads;
		}
		if(totalEvents == 0){
			//we signal the main thread that all threads have completed.
			dispatch_semaphore_signal(check_time_sem);
		}
		[loopPool release];
		
	}//end of while loop
	
	[pool release];
}

-(void)MainLoop{
	NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
	[self makeDefaultForCurrentThread];
	NSDate *startDate = [NSDate date];
	
	check_time_sem = dispatch_semaphore_create(0);
	wait_sem = dispatch_semaphore_create(0);
	pause_sem = dispatch_semaphore_create(0);
	step_sem = dispatch_semaphore_create(0);
	
	for(int i =0; i<threads;i++){
		[NSThread detachNewThreadSelector:@selector(ThreadLoop) toTarget:self withObject:NULL];
	}
	[self signalStateWillChange:Running];
	state = Running;
	[self signalStateDidChange:Running];
	long long total = 0;
    static mach_timebase_info_data_t sTimebaseInfo;
	uint64_t start = mach_absolute_time();
	
	while(state != Stopping){
		NSAutoreleasePool *loopPool = [[NSAutoreleasePool alloc] init];
		//we do some maths to find out how manny were inserted
		totalSlices++;
		//*			
		
		if(weightedAverage){
			averageCallsPerSlice = (averageCallsPerSlice * 4/5 + calls * 1/5);
		}else{
			averageCallsPerSlice = (averageCallsPerSlice * (1.0*totalSlices-1)/(totalSlices) + calls * (1.0/totalSlices));
		}
		 /*/			
		averageCallsPerSlice = (averageCallsPerSlice * 4/5 + calls * 1/5);
		//*/	
		
		total += calls;
		calls = 0;
		int tempTime = 0;
		
		if(mode == Realtime){
			//this is the next time that needs to be worked on
			long long newTime = SLFindNewTime(futureEventList);
			//a value of -1 means that no events are on the future event list
			if(newTime == -1){
				tempTime = -1;
				NSLog(@"no time found");
			}else{
				//the schedules an event for that time into the future
				
				NSRunLoop* runLoop = [NSRunLoop currentRunLoop];
				realTimeTimer = [NSTimer	scheduledTimerWithTimeInterval:self->interval*(newTime - simulatedTime) 
											target:self selector:@selector(timerStep:) userInfo:nil repeats:NO];
				
				[runLoop runMode:NSDefaultRunLoopMode beforeDate:[realTimeTimer fireDate]];
				//set the next simulated time
				nextFutureTime = newTime;
				
				//now we wait for that time
				if(state != Pausing){
					[self signalStateWillChange:Waiting];
					state = Waiting;
					[self signalStateDidChange:Waiting];
				}
				dispatch_semaphore_wait(step_sem, DISPATCH_TIME_FOREVER);
				if(state == RecheckTime){
					tempTime = SLFindNewTime(futureEventList);
				}else{
					tempTime = nextFutureTime;
				}
				NSLog(@"whatever");
				[self signalStateWillChange:state];
				if(state == Stopping){
					NSLog(@"trying to stop");
					continue;
				}
				[self signalStateWillChange:Running];
				state = Running;
				[self signalStateDidChange:Running];
			}
		}else{
			tempTime =  SLFindNewTime(futureEventList);
		}
		
		/*
		 now we need to do some math to find out how manny threads we need to awake.
		 */
		
		if(tempTime != -1){
			simulatedTime = tempTime;
			//we reset the counters so that the threads behave correctly
			decrementer = 0;
			numberOfThreads = threads;
			for(int i =0; i < threads; i++){
				dispatch_semaphore_signal(wait_sem);
			}
		}
		
		
		
		//now we wait for the threads to all finish
		dispatch_semaphore_wait(check_time_sem, DISPATCH_TIME_FOREVER);
		
		
		//these checks have been added in to support pausing the engine and stepping the engine one slice at a time
		if(state == Pausing){
			[self signalStateWillChange:Waiting];
			state = Waiting;
			[self signalStateDidChange:Waiting];
			state = Paused;
			dispatch_semaphore_wait(pause_sem, DISPATCH_TIME_FOREVER);
			state = Running;
		}else if (mode == Full && calls == 0) {
			[self signalStateWillChange:NoEvents];
			state = NoEvents;
			[self signalStateDidChange:NoEvents];
			dispatch_semaphore_wait(pause_sem, DISPATCH_TIME_FOREVER);
			[self signalStateWillChange:Running];
			state = Running;
			[self signalStateDidChange:Running];
		}
		if(signalEveryCycle){
			for(int i = 0; i < [delegates count]; i++){
				if ([[delegates objectAtIndex:i] respondsToSelector:@selector(EngineLooped:)]) {
					[[delegates objectAtIndex:i] EngineLooped:self];
				}
			}
		}
		[loopPool release];
		
	}
	[self signalStateWillChange:Stopped];
	state = Stopped;
	[self signalStateDidChange:Stopped];
	
	uint64_t end = mach_absolute_time() - start;
	
	if ( sTimebaseInfo.denom == 0 ) {
        (void) mach_timebase_info(&sTimebaseInfo);
    }
	
	double time = (1.0/1000000000)*end * sTimebaseInfo.numer / sTimebaseInfo.denom;
	NSDate *endDate = [NSDate date];
	
	[runResults setObject:startDate forKey:@"Start Time"];
	[runResults setObject:endDate forKey:@"End Time"];
	[runResults setObject:[NSNumber numberWithDouble:time] forKey:@"Time Running"];
	[runResults setObject:[NSNumber numberWithDouble:total] forKey:@"Total Invocations"];
	
	for(int i =0; i < threads; i++){
		dispatch_semaphore_signal(wait_sem);
	}
	
	[self signalStateWillChange:Finished];
	state = Finished;
	[self signalStateDidChange:Finished];
	
	[pool release];
}

-(void)BLOCK_INSERT:(NSValue *) theValue{
	struct SLNode* event = NULL;
	[theValue getValue:&event];
	if(event != NULL && simulatedTime <= getTime(event)){
		BLOKING_SLInsert(futureEventList, event);
	}
}

-(void)schedule:(struct SLNode *) event{
	/*
	 we need to schedule the events in different ways when the engine is in different states for different modes.
	 in some states the arrays are not able to be inserted into and we need to make sure the engine does not wake up as we 
	 are inserting unsafely and could possibly destroy the simulation if we tried to let the eingine run as we inserted.
	 
	 this should stop that fron happening.
	 
	 */
	if (mode == Full && state == NoEvents) {
		NSValue *theValue = [NSValue value:&event withObjCType:@encode(struct SLNode *)];
		[self performSelector:@selector(BLOCK_INSERT:) onThread:engineThread withObject:theValue waitUntilDone:YES];
		
		//now there are
		state = Starting;
		dispatch_semaphore_signal(pause_sem);
	}else if (mode == Realtime && (state == RecheckTime || state == Waiting)) {
		NSValue *theValue = [NSValue value:&event withObjCType:@encode(struct SLNode *)];
		[self performSelector:@selector(BLOCK_INSERT:) onThread:engineThread withObject:theValue waitUntilDone:YES];
		
		//this will only happen when the engine is paused so there should be no performance hit.
		long long oldTime = 0;
		//we do not know if this is going to be accessed from multiple threads or not. so we need to do this
		@synchronized(self){
			//we do not need to do anything if the event is past the already scheduled NSTimer
			if(getTime(event) >= nextFutureTime){
				return;
			}
			//we need to cache to old value of the next time
			oldTime = nextFutureTime;
			nextFutureTime = getTime(event);
			
			state = RecheckTime;
			NSDate *newFireTime = [NSDate dateWithTimeInterval:interval*(oldTime - simulatedTime) sinceDate:[realTimeTimer fireDate]];
			if([realTimeTimer isValid]){
				[realTimeTimer invalidate];
			}
			
			realTimeTimer = [[NSTimer alloc] initWithFireDate:newFireTime interval:0 target:self selector:@selector(timerStep:) userInfo:nil repeats:NO];
			[[NSRunLoop currentRunLoop] addTimer:realTimeTimer forMode:NSRunLoopCommonModes];
				
		}
	}else{
		/*
		 this is the standard way to insert events.
		 */
		SLInsert(futureEventList, event);
	}
}

@end
