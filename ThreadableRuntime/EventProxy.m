//
//  EventProxy.m
//  ThreadableRuntime
//
//  Created by Daniel Barney on 7/23/10.
//  Copyright 2010 student. All rights reserved.
//

#import "EventProxy.h"
#import "Engine.h"
#import "SplitList.h"

#import <objc/runtime.h>

@implementation EventProxy

//a Proxy is associated with every thread. no linked lists are needed
EventProxy* getCached(Event type){
	EventProxy *proxy = [[[NSThread currentThread] threadDictionary] objectForKey:@"EventProxy"];
	if(proxy == NULL){
		proxy = [[EventProxy alloc] retain];
		[[[NSThread currentThread] threadDictionary] setObject:proxy forKey:@"EventProxy"];
	}
	proxy ->type = type;
	return proxy;
}

- (void)forwardInvocation:(NSInvocation *)anInvocation{
	//now we schedule the event.
	[anInvocation setTarget:target];
	[anInvocation retain];
	if(type != eventCaheable){
		struct SLNode* aNode = cachePop(&unused);
		SLNodeSetData(aNode, anInvocation, type, count,callTime);
		Engine *current = [Engine defaultForThread];
		[current schedule:aNode];
	}else{
		[someCall setEvent:anInvocation];
	}
}

-(NSMethodSignature*)methodSignatureForSelector:(SEL)sel{
	if(target != nil){
		if([target respondsToSelector:@selector(instanceMethodForSelector:)]){
			return [NSMethodSignature signatureWithObjCTypes:method_getTypeEncoding(class_getClassMethod(target,sel))];
		}else{
			return [[target class] instanceMethodSignatureForSelector:sel];
		}
	}
	//it will die if nil is returned.
	NSLog(@"message not supported by the simulation engine %@",sel);
	return nil;
}
@end
