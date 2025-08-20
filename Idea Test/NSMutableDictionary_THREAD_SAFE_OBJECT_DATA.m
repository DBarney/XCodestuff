//
//  NSMutableDictionary_THREAD_SAFE_OBJECT_DATA.m
//  Idea Test
//
//  Created by Daniel on 8/11/09.
//  Copyright 2009 BYU-I. All rights reserved.
//

#import "NSMutableDictionary_THREAD_SAFE_OBJECT_DATA.h"
#import <sys/queue.h>


@implementation NSMutableDictionary_THREAD_SAFE_OBJECT_DATA

struct entry {
	NSMutableDictionary_THREAD_SAFE_OBJECT_DATA *value;
	STAILQ_ENTRY(entry) next;
};

STAILQ_HEAD(stailList, entry) list = STAILQ_HEAD_INITIALIZER(list);

+(void)initialize{
	MESSAGE(@"starting up!");
	STAILQ_INIT(&list);
}

+(void)storeOldDictionary:(NSMutableDictionary_THREAD_SAFE_OBJECT_DATA *)oldDictionary{
	struct entry *temp = malloc(sizeof(struct entry));
	temp->value = oldDictionary;
	MESSAGE(@"pushed an object! %@", temp->value);
	/* Insert at the tail. */ 
	@synchronized(self){
		STAILQ_INSERT_TAIL(&list, temp, next);
	}
}

+(id)getDictionary{
	/* Deletion from the head. */ 
	@synchronized(self){
		struct entry *temp = STAILQ_FIRST(&list);
		if(temp != nil){
			STAILQ_REMOVE_HEAD(&list, next);
			id value = temp->value;
			temp->value = nil;
			free(temp);
			return value;
		}
	}
	return nil;
}

+(id)alloc{
	id newValue = [self getDictionary];
	if(newValue == nil){
		newValue = [super alloc];
	}
	return newValue;
}

-(void)dealloc{
	[NSMutableDictionary_THREAD_SAFE_OBJECT_DATA storeOldDictionary:self];
}

@end
