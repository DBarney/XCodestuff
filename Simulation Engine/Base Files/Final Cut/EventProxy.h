//
//  EventProxy.h
//  Simulation
//
//  Created by Daniel Barney on 1/25/10.
//  Copyright 2010 __MyCompanyName__. All rights reserved.
//

#import <Cocoa/Cocoa.h>




@interface EventProxy : NSProxy
{
	NSInvocation *anEvent;
	id target;
@public
	BOOL hasBeenSet;
	EventProxy *next;
	int callTime;
}

-(BOOL)executeInvocation;
+(void)allocate:(int) number;
+(void)pushUnusedObject:(id)usedValue;
+(id)popOffUnusedObject;
+(void)pushHead:(EventProxy *) head andTail:(EventProxy *)tail;

@property (nonatomic,retain) id target;
@property (nonatomic,retain) NSInvocation *anEvent;

@end