//
//  EventProxy.h
//  ThreadableRuntime
//
//  Created by Daniel Barney on 7/23/10.
//  Copyright 2010 student. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "SplitList.h"

@class Call;

@interface EventProxy : NSProxy {
	NSInvocation *anEvent;
@public
	id target;
	BOOL hasBeenSet;
	long long callTime;
	long long increment;
	Event type;
	NSNumber* count;
	Call *someCall;
}

@end
