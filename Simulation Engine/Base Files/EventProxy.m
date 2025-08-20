//
//  EventProxy.m
//  Simulation
//
//  Created by Daniel Barney on 1/25/10.
//  Copyright 2010 __MyCompanyName__. All rights reserved.
//

#import "EventProxy.h"

@class SimEngine;


@implementation EventProxy

@synthesize anEvent,target;

static EventProxy *unusedStack;
static NSMutableDictionary * signatures;

+(void)initialize{
	signatures = [[NSMutableDictionary alloc] initWithCapacity:50];
	unusedStack = [[EventProxy alloc] retain];
	[self allocate:1000000];
}

+(void)allocate:(int) number{
	for(int i =0; i < number; i++){
		[self pushUnusedObject:[[EventProxy alloc] retain]];
	}
}

+(void)pushUnusedObject:(EventProxy *) usedValue{
	@synchronized(self){
		usedValue->next = unusedStack;
		unusedStack = usedValue;
	}
}

+(void)pushHead:(EventProxy *) head andTail:(EventProxy *)tail{
	@synchronized(self){
		tail->next = unusedStack;
		unusedStack = head;
	}
}

+(id)popOffUnusedObject{
	EventProxy *anEvent;
	@synchronized(self){
		if(unusedStack == nil){
			anEvent = nil;
		}else{
			anEvent= unusedStack;
			unusedStack = unusedStack->next;
		}
	}
	return anEvent;
}

//something is not being released. :P
//this message is passed when the event should be executed.
-(BOOL) executeInvocation{
	//anEvent is an NSInvocation
	if (anEvent != nil) {
		[anEvent setTarget:target];
		[anEvent invoke];
		//[anEvent setTarget:nil];
		//target = nil;
		//just a negative number that I am using to show that the Event has been executed.
		callTime = -1234567890;
		[self->anEvent release];
		//self->anEvent = nil;
		hasBeenSet = NO;
		return YES;
	}else{
		return NO;
		NSLog(@"it was nil so not invoked");
	}
}

- (void)forwardInvocation:(NSInvocation *)anInvocation
{
	//with out a flag being set the NSInvocation would hold whatever was the last message that was sent.
	//that was an interesting bug to chase down.
	if(!hasBeenSet){
		self->anEvent = anInvocation;
		hasBeenSet = YES;
		//now that we have all of the information that we need the event is inserted into the future event list.
		[[SimEngine getSingleton] schedule:self];
	}else{
		NSLog(@"I have already been set");
	}
}

- (BOOL)respondsToSelector:(SEL)aSelector{
	//target was set before the EventProxy was returned from my custom NSObject category
	if(target != nil){
		return [[target class] respondsToSelector:aSelector];
	}else{
		NSLog(@"not responding");
	}
    return NO;
}

-(NSMethodSignature*)methodSignatureForSelector:(SEL)sel{
	
	//this way is too slow.
	/*
	 NSString *key = NSStringFromSelector(sel);
	 NSMethodSignature *theSig = [signatures objectForKey:key];
	 if(theSig == nil){
		 if(target != NULL){
			 theSig = [[target class] instanceMethodSignatureForSelector:sel];
			 [signatures setObject:theSig forKey:key];
		 }
	 }
	 return theSig;
	 */
	
	
	if(target != nil){
		return [[target class] instanceMethodSignatureForSelector:sel];
	}
	//it will die if nil is returned.
	NSLog(@"message not supported by the simulation engine %@",sel);
	return nil;
}

-(void) retainArguments{
	
}
-(NSString*)description{
	return [NSString stringWithFormat:@"<%@ time: %i target: %@ SEL: %@ Next: %@>",[super description],callTime,self.target,[self.anEvent selector]==0 ?@"--not yet set--" : NSStringFromSelector([self.anEvent selector]),next != nil ? @"valid" : @"(nil)"];
}

-(void)release{
	NSLog(@"release");
}

-(void)dealloc{
	NSLog(@"dealloc");
}

@end
