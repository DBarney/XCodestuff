//
//  Threadable.h
//  Threadable
//
//  Created by Daniel Barney on 7/27/10.
//  Copyright 2010 student. All rights reserved.
//


#import "SplitList.h"



typedef enum{
	Standby = 0,
	Starting,
	Running,
	Waiting,
	RecheckTime,
	NoEvents,
	Pausing,
	Paused,
	Resuming,
	Stopping,
	Stopped,
	Finished
}State;

typedef enum {
	Step = 0,
	Full,
	Realtime
}Mode;

@class Engine;

@protocol EngineDelegate

-(void)Engine:(Engine*)theEngine willChangeToState:(State) aState;
-(void)Engine:(Engine*)theEngine didChangeToState:(State) aState;
-(void)EngineLooped:(Engine*)theEngine;

@end



@interface Engine : NSObject {
@private
	int threads;
	long calls;
	struct SplitList *futureEventList;
	int listCount;
	
	NSMutableArray *delegates;
	NSInvocation* willCall;
	NSInvocation* didCall;
	
	NSTimer *realTimeTimer;
	NSTimeInterval interval;
	NSThread *engineThread;
	long long nextFutureTime;
	
	//these are the functions used in the engine
	void (^setupUpBlock)(void);
	void (^getCurrentTime)(void);
	void (^executeBlock)(void);
	void (^finishUp)(void);
	
	dispatch_semaphore_t check_time_sem;
	dispatch_semaphore_t wait_sem;
	dispatch_semaphore_t pause_sem;
	dispatch_semaphore_t step_sem;
	
	
@public
	long long simulatedTime;
	long long totalSlices;
	double averageCallsPerSlice;
}

@property (nonatomic) BOOL signalEveryCycle;
@property (nonatomic,readonly) Mode mode;
@property (nonatomic,readonly) State state;
@property (nonatomic,readonly) BOOL weightedAverage;
@property (nonatomic,retain) NSMutableDictionary *runResults;

-(NSMutableDictionary*)runResults;
+(Engine *)defaultForThread;
-(void)makeDefaultForCurrentThread;
-(void)removeDefaultForCurrentThread;

-(void)addDelegate:(id<EngineDelegate>) aDelegate;
-(void)removeDelegate:(id<EngineDelegate>) aDelegate;

-(void)schedule:(struct SLNode *) event;

-(void)start;
-(void)startSteppingEvery:(NSTimeInterval) seconds;
-(void)stop;
-(void)pause;
-(void)resume;
-(void)step;

-(void)useWeightedAverage:(BOOL) yesORno;

-(void)setMode:(Mode) newMode;
-(void)setListCount:(int)newLC;
-(void)setThreadCount:(int) newCount;
-(void)setRealtimeInterval:(double)seconds;

@end


@interface Call : NSObject {
	BOOL hasBeenSet;
}
@property (nonatomic, retain) NSInvocation* event;
@property (nonatomic, assign) id target;

-(void)schedule:(int) delay;
-(NSObject *)setMessage;

@end


@interface NSObject (NSObject_engine)

-(NSObject*) loopEvery:(int) delay untilFalse:(NSNumber*) condition;
-(NSObject*) loopEvery:(int) delay for:(int)count;
-(NSObject*) scheduleEvent:(int) delay;
-(NSObject*) cacheableCall:(Call**) theCall;

@end