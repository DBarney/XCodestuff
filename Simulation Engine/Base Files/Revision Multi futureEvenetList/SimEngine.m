//
//  SimEngine.m
//  Simulation
//
//  Created by Daniel on 12/12/09.
//  Copyright 2009 BYU-I. All rights reserved.
//

#import "SimEngine.h"
#import "TestObject.h"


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
	if(date == 0 && (([SimEngine getSingleton].simulatedTime & 1) == 1)){
		//just a little bit of tracking that will be removed later on
		[[SimEngine getSingleton] incrementContinious];
		return self;
	}else{
		//we schedule this event as a State event
		return [self getProxy:(date<<0x1) + 1];
	}
	
}
-(id)ScheduleExecutionCall:(int) date{
	if(date == 0 && (([SimEngine getSingleton].simulatedTime & 1) == 0)){
		[[SimEngine getSingleton] incrementContinious];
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
		//NSLog(@"allocating new one");
		[EventProxy allocate:100];
		anEvent = [[EventProxy alloc] retain];
	}
	
	//this is just a check that i put in while the engine is under development so that I can see what is going on.
	if(anEvent->hasBeenSet || anEvent->callTime >0 || anEvent == nil){
		NSLog(@"something has been incorrectly discarded");
	}
	//I do not want the current time of the simulation engine to have the state flag attached to it, this should do it for now.
	anEvent->callTime = ([[SimEngine getSingleton] simulatedTime] & 0xfffffffffffffffe) + date;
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
		
		NUM_PROCESSORS = 4;
		CUTOFF = 4;
		NUM_ARRAYS = 16;
		NUM_ARRAYS_FOR_SORTING = 16;
		
		futureEventHeader = malloc(sizeof(EventProxy*)*NUM_ARRAYS);
		isBusy = malloc(sizeof(BOOL)*NUM_ARRAYS);
		count = malloc(sizeof(int)*NUM_ARRAYS);
		for(int i =0; i < NUM_ARRAYS; i++){
			futureEventHeader[i] = nil;
			NSLog(@"is nil %i",futureEventHeader[i] == nil);
			isBusy[i] = NO;
			count[i] = 0;
		}
		
		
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
	}
	return self;
}

-(void)schedule:(EventProxy *) event{
	
	uint64_t temp = mach_absolute_time();
	int position = rand()%NUM_ARRAYS_FOR_SORTING;
	
	@synchronized(@"find unused list"){
		while (YES) {
			if(!isBusy[position]){
				isBusy[position] = YES;
				break;
			}
			position = (position + 1) % NUM_ARRAYS_FOR_SORTING;
		}
		
	}
	
	if (futureEventHeader[position] == nil || futureEventHeader[position]->callTime > event->callTime) {
		event->next = futureEventHeader[position];
		futureEventHeader[position] = event;
	} else {
		EventProxy* current = futureEventHeader[position];
		EventProxy* prev = nil;
		while (current->next != nil &&  event->callTime > current->next->callTime) {
			prev = current;
			current = current->next;
		}
		event->next = current->next; 
		current->next = event;
	}
	isBusy[position] = NO;
	
	sortingTime = sortingTime + mach_absolute_time() - temp;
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
	NSDate *simulatedStartDate = [NSDate dateWithTimeIntervalSinceNow:[self simulatedTime]];
	[simulatedStartDate retain];
	
    static mach_timebase_info_data_t    sTimebaseInfo;
	
	
	void (^mainLoopBlock)(void);
	__block void (^setupUpBlock)(void);
	__block void (^getCurrentTime)(void);
	__block void (^executeBlock)(void);
	
	__block int total = 0;
	__block BOOL isWrong = NO;
	
	if(simulationBehavior == BEHAVIOR_PARALLEL){
		
		
		setupUpBlock = ^{
			NEEDMESSAGE(@"Parallel Behavior started");
		};//end of block
		
		__block EventProxy *singleList = nil;
		__block EventProxy *endSingleList = nil;
		dispatch_group_t my_group = dispatch_group_create();	
		dispatch_semaphore_t wait_sem = dispatch_semaphore_create(0);
		
		getCurrentTime = ^{
			uint64_t temp = mach_absolute_time();
			int tempTime = 2147483647;//largest integer? probly not..
			for(int i = 0; i <NUM_ARRAYS; i++){
				if(futureEventHeader[i] != nil && tempTime > futureEventHeader[i]->callTime){
					tempTime = futureEventHeader[i]->callTime;
				}
				//we reset the counter.
				count[i] = 0;
			}
			isWrong = NO;
			if(tempTime < simulatedTime){
				isWrong = YES;
				NSLog(@"something is wrong %i %i",tempTime,simulatedTime);
			}
			simulatedTime = tempTime;
			timeGettingTimeSpent = timeGettingTimeSpent + mach_absolute_time() - temp;
		};//end of block
		
		
		executeBlock = 	^{
			
			singleList = nil;
			int secondaryStackCount = 0;
			__block int threadCount = 0;
			//i should even go and count how manny were added in at this time to find out if i should generate or just call them.
			for(int i = 0; i <NUM_ARRAYS; i++){
				if(futureEventHeader[i] != nil && futureEventHeader[i]->callTime == simulatedTime){
					EventProxy *temp = futureEventHeader[i]->next;
					EventProxy *prev = futureEventHeader[i];
					count[i]++;
					
					//count how manny events we need to execute
					while (temp != nil && temp->callTime == simulatedTime) {
						count[i]++;
						prev = temp;
						temp = temp->next;
					}
					
					BOOL needNewBlock = NO;
					EventProxy *groupToConsume = nil;
					EventProxy *endGroupToConsume = nil;
					
					//see if we need to generate a new block yet
					if(count[i] >= 1.1*((averageCallsPerSlice - count[i])/(NUM_PROCESSORS - threadCount))){
						needNewBlock = YES;
						groupToConsume = futureEventHeader[i];
						endGroupToConsume = prev;
						//we tack on any accumulated events;
						prev->next = singleList;
						singleList = nil;
						
						
					}else{
						secondaryStackCount += count[i];
						prev->next = singleList;
						
						if(singleList == nil){
							endSingleList = prev;
						}
						
						singleList = futureEventHeader[i];
						
						if(secondaryStackCount >= 1.1*((averageCallsPerSlice - secondaryStackCount)/(NUM_PROCESSORS - threadCount))){
							needNewBlock = YES;
							groupToConsume = singleList;
							endGroupToConsume = endSingleList;
							singleList = nil;
							secondaryStackCount = 0;
						}
					}
					futureEventHeader[i] = temp;
					
					if(needNewBlock){
						threadCount++;
						//we only want these to start when we are finished with pulling all the current events out
						//so we use dispatch_group_notify
						dispatch_group_async(my_group, dispatch_get_global_queue(0, 0), ^{
							dispatch_semaphore_wait(wait_sem, DISPATCH_TIME_FOREVER);
							uint64_t tempTime = mach_absolute_time();
							EventProxy *temp = groupToConsume;
							while (temp != nil) {
								if (isWrong) {
									incorrect++;
								}
								multi++;
								calls++;
								[temp invoke];
								
								temp = temp->next;
							}
							[EventProxy pushHead:groupToConsume andTail:endGroupToConsume];
							multiTimeSpent = multiTimeSpent + mach_absolute_time() - tempTime;
						});
					}
					
				}//end of checking if statement
			}//end of for loop
			
			//we relase the hold we have on the group and start everything running
			while (threadCount-- > 0) {
				dispatch_semaphore_signal(wait_sem);
			}
			
			//now we do one more check to make sure we do not have any more events hanging around.
			if(singleList != nil){
				uint64_t tempTime = mach_absolute_time();
				
				EventProxy *temp = singleList;
				while (temp != nil) {
					if (isWrong) {
						incorrect++;
					}
					single++;
					calls++;
					[temp invoke];
					
					temp = temp->next;
				}
				[EventProxy pushHead:singleList andTail:endSingleList];
				
				singleTimeSpent = singleTimeSpent + mach_absolute_time() - tempTime;
				
			}
			dispatch_group_wait(my_group, DISPATCH_TIME_FOREVER);
		};//end of block
		
	}else if(simulationBehavior == BEHAVIOR_SINGLE){
		
		__block EventProxy *start;
		__block EventProxy *end;
		
		setupUpBlock = ^{
			NEEDMESSAGE(@"Single Threaded Behavior started");
		};//end of block
		
		getCurrentTime = ^{
			uint64_t tempTime = mach_absolute_time();
			simulatedTime = futureEventHeader[0]->callTime;
			timeGettingTimeSpent = timeGettingTimeSpent + mach_absolute_time() - tempTime;
		};//end of block
		
		executeBlock = ^{
			uint64_t tempTime = mach_absolute_time();
			
			EventProxy *currentEvents = nil;
			EventProxy *end;
			for(int i = 0; i< NUM_ARRAYS; i++){
				EventProxy *prev;
				EventProxy *temp;
				start = futureEventHeader[i];
				temp = start;
				while (temp != nil && temp->callTime == simulatedTime) {
					prev = temp;
					temp = temp->next;
				}
				
				prev->next = currentEvents;
				if(currentEvents == nil){
					end = prev;
				}
				currentEvents = futureEventHeader[i];
				futureEventHeader[i] = temp;
			}
			
			while (currentEvents != nil) {
				if (isWrong) {
					incorrect++;
				}
				single++;
				calls++;
				[currentEvents invoke];
				
				currentEvents = currentEvents->next;
			}
			
			[EventProxy pushHead:currentEvents andTail:end];
			singleTimeSpent = singleTimeSpent + mach_absolute_time() - tempTime;
		};//end of block
		
	}else if(simulationBehavior == BEHAVIOR_MIX){
		setupUpBlock = ^{
			NEEDMESSAGE(@"Mixed Behavior Started  -- NOT YET IMPLEMENTED--");
		};
		
		getCurrentTime = ^{
			//have not set this up yet.
		};//end of block
		
		executeBlock = ^{
			//do nothing because I have not idea how to do this yet.
		};
		
	}
	mainLoopBlock = ^{
		setupUpBlock();
		status = ENGINE_RUNNING;
		while(status != ENGINE_STOPPING){
			NSAutoreleasePool *loopPool = [[NSAutoreleasePool alloc] init];
			getCurrentTime();
//			NSLog(@"%i",simulatedTime);
			executeBlock();
			slices++;
			
			//average
//			averageCallsPerSlice = (averageCallsPerSlice * (1.0*slices-1)/(slices) + calls * (1.0/slices));
			
			//weighted average
			averageCallsPerSlice = (averageCallsPerSlice * 4/5 + calls * 1/5);
			
			calls = 0;
			[loopPool release];
			
		}
		
	};//end of block
	
	//now we start our simulation running by calling the blocks.
	
	NSDate *start = [NSDate date];
	mainLoopBlock();
	NSDate *end = [NSDate date];
	
	status = ENGINE_STOPPED;
	NEEDMESSAGE(@"\n\nstart Time : %@ \nend Time : %@\nsimulated Time : %@",start,end,[start dateByAddingTimeInterval:(self.simulatedTime>>1)]);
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
	
	
	NEEDMESSAGE(@"\n\nTotal Time Spent:\nyears:\t\t%i \ndays:\t\t%i\nhours:\t\t%i\nminutes:\t%i\nseconds:\t%i",years,days,hours,minutes,seconds);
	
	NEEDMESSAGE(@"\n\nSingle: %i  Multi: %i Continuous: %i Total: %i\nNumber Inserted Incorrectly: %i Percentage: %f\nTime Taken: %f seconds\nInvocations per Second %f"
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
	
	
	NSLog(@"Time Spent Single : %f",singleTime);
	NSLog(@"Time Spent Multi : %f",multiTime);
	NSLog(@"Time Spent getting time : %f",timeTime);
	NSLog(@"Time Spent Sorting : %f",sortTime);
	NSLog(@"Average Calls per slice : %f",averageCallsPerSlice);
	
	
	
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
