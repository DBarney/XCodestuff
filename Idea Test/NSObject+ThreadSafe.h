/*
 *  NSObject+ThreadSafe.h
 *  Idea Test
 *
 *  Created by Daniel on 7/27/09.
 *  Copyright 2009 BYU-I. All rights reserved.
 *
 */

@interface NSObject (NSObject_ThreadSafe)

//this will allocate a new thread safe object.
+(NSObject *) allocThreadSafe;

//this will allocate a new thread safe object with the values inside of the object that the method was called on.
-(id) getThreadSafeReference;

//this will regsiter the object in the in memory database.
-(NSObject *) track;

//this will allow us to get another copy of the class that is thread safe.
-(id) getAnotherThreadSafeReference;

-(void) update;

-(void) refreshFromStore;

@end
