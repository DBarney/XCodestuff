//
//  NSMutableDictionary_THREAD_SAFE_OBJECT.m
//  Idea Test
//
//  Created by Daniel on 8/11/09.
//  Copyright 2009 BYU-I. All rights reserved.
//

#import "NSMutableDictionary_THREAD_SAFE_OBJECT.h"
#import <sys/queue.h>

@interface NSEnumerator_THREAD_SAFE : NSEnumerator
{
	
}

@end


@implementation NSEnumerator_THREAD_SAFE



-(id)init{
	self = [super init];
	
	return self;
}

- (id)nextObject{
	return nil;
}

- (NSArray *)allObjects{
	return nil;
}

@end



@implementation NSMutableDictionary_THREAD_SAFE_OBJECT

- (void)setObject:(id)anObject forKey:(id)aKey{
	
}

- (void)removeObjectForKey:(id)aKey{
	
}

- (NSUInteger)count{
	
}

- (NSArray *)allKeys{
	
}

- (NSArray *)allValues{
	
}

- (void)getObjects:(id *)objects andKeys:(id *)keys{
	
}

- (id)objectForKey:(id)aKey{
	
}

- (NSArray *)objectsForKeys:(NSArray *)keys notFoundMarker:(id)anObject{
	
}

- (NSEnumerator *)keyEnumerator{
	
}

- (NSEnumerator *)objectEnumerator{
	
}

@end
