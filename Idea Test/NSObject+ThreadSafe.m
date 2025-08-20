/*
 *  NSObject+ThreadSafe.m
 *  Idea Test
 *
 *  Created by Daniel on 7/27/09.
 *  Copyright 2009 BYU-I. All rights reserved.
 *
 */

#import <objc/objc-class.h>
#import "PointerHolder.h"

#import "NSObject+ThreadSafe.h"

@interface NSObject (Private)

-(void) setClass:(Class) aClass;
-(void) setChangeable:(id) object;

@end


@implementation NSObject (NSObject_ThreadSafe)


#import "CMethods.h"


+(NSObject *) allocThreadSafe{
	NSAutoreleasePool *aPool = [[NSAutoreleasePool alloc] init];
	
	Class currentClass = setUpAClass([self class]);
	NSObject *newObject = class_createInstance(currentClass, 0);
	[newObject setClass:getDataClass([self class])];
	
	MESSAGE(@"generated new class %@",newObject);
	[aPool release];
	return newObject;
}



-(id) getThreadSafeReference{
	NSAutoreleasePool *aPool = [[NSAutoreleasePool alloc] init];
	
	Class currentClass = setUpAClass([self class]);
	
	NSObject *newObject = class_createInstance(currentClass, 0);
	[newObject setClass:getDataClass([self class])];
	[self retain];
	[newObject setChangeable:self];
	MESSAGE(@"generated new class %@",newObject);
	[aPool release];
	return newObject;
}


-(NSObject *) track{
	/*
	 not sure yet.
	 */
	return nil;
}

-(id)getAnotherThreadSafeReference{
	NEEDMESSAGE(@"called getAnotherThreadSafeRefernce on an object that has not been set up yet.");
	return nil;
}

-(void)update{
	NEEDMESSAGE(@"called update on an object that has not been set up yet.");
}

-(void) refreshFromStore{
	NEEDMESSAGE(@"called continue tracking on an about that has not been set up yet.");
}

@end