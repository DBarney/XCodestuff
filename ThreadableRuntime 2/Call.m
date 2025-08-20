//
//  Call.m
//  ThreadableRuntime
//
//  Created by Daniel Barney on 7/23/10.
//  Copyright 2010 student. All rights reserved.
//

#import "Call.h"
#import "EventProxy.h"
#import "Engine.h"


EventProxy * getCached(Event);

@implementation Call
@synthesize event;

-(id)init{
	if(self = [super init]){
		event = nil;
		hasBeenSet = NO;
	}
	return self;
}

-(id)target{
	if(hasBeenSet){
		return [event target];
	}else{
		return event;
	}
}

-(void)setTarget:(id)aTarget{
	if(hasBeenSet){
		[event setTarget:aTarget];
	}else {
		[aTarget retain];
		event = aTarget;
	}

}


-(void)schedule:(int) delay{
	if(hasBeenSet){
		struct SLNode* aNode = cachePop(&unused);
		Engine *current = [Engine defaultForThread];
		SLNodeSetData(aNode, event, eventCaheable, NULL,current->simulatedTime + delay);
		[current schedule:aNode];
	}else{
		NSLog(@"cannot schedule an event that has no message set.");
	}
}


-(NSObject *)setMessage{
	EventProxy *anEvent = getCached(eventCaheable);
	if(hasBeenSet){
		anEvent->target = [event target];	
	}else{
		anEvent->target = event;
		hasBeenSet = YES;
	}
	anEvent->someCall = self;
	return (NSObject *)anEvent;
}

@end
