//
//  PointerHolder.m
//  Idea Test
//
//  Created by Daniel on 7/30/09.
//  Copyright 2009 BYU-I. All rights reserved.
//

#import "PointerHolder.h"
#import <sys/queue.h>


@implementation PointerHolder

+(id)alloc{
	self = [super alloc];
	MESSAGE(@"allocated");
	{
		/*
		 here we need to schedule a timer that will release any unneeded objects.
		 */
	}
	return self;
}


struct entry {
	id value;
	STAILQ_ENTRY(entry) next;
};

STAILQ_HEAD(stailhead, entry) head = STAILQ_HEAD_INITIALIZER(head);

+(void)initialize{
	MESSAGE(@"starting up!");
	STAILQ_INIT(&head);
}

+(void)pushUnusedObject:(id)usedValue{
	struct entry *temp = malloc(sizeof(struct entry));
	temp->value = usedValue;
	MESSAGE(@"pushed an object! %@", temp->value);
	/* Insert at the tail. */ 
	@synchronized(self){
		STAILQ_INSERT_TAIL(&head, temp, next);
	}
}

+(id)popOffUnusedObject{
	/* Might be able to make this code a bit more efficient cut a few lines out of the */ 
	@synchronized(self){
		struct entry *temp = STAILQ_FIRST(&head);
		if(temp != nil){
			STAILQ_REMOVE_HEAD(&head, next);
			id value = temp->value;
			temp->value = nil;
			free(temp);
			return value;
		}
	}
	MESSAGE(@"allocating new instance");
	return nil;
}


-(void)setBase:(NSObject *) newValue{
	NSObject * oldValue;
	@synchronized(self){
		oldValue = base;
		base = newValue;
	}
	MESSAGE(@"setting %@",newValue);
	[oldValue release];
}

-(NSObject *) base{
	MESSAGE(@"getting %@",base);
	return [base retain];
}


+(id)getPooledVariable{
	NSLog(@"i need to have this message replaced");
	return nil;
}


@end
