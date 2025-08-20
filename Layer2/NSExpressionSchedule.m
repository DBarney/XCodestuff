//
//  NSExpressionSchedule.m
//  Layer2
//
//  Created by Daniel Barney on 5/13/11.
//  Copyright 2011 student. All rights reserved.
//

#import "NSExpressionSchedule.h"
#import <Threadable/Threadable.h>


@implementation NSExpressionSchedule

@synthesize body,scheduledTime;

- (id)init
{
    self = [super init];
    if (self) {
        // Initialization code here.
    }
    
    return self;
}

-(id)initWithSchedule:(NSExpression*)schedule andBody:(NSExpression*) theBody{
	self = [self init];
	if(self){
		self.body = theBody;
		self.scheduledTime = schedule;
	}
	return self;
}

- (id)expressionValueWithObject:(id)object context:(NSMutableDictionary *)context{
	[[self.body scheduleEvent:[[self.scheduledTime expressionValueWithObject:object context:context] intValue]] expressionValueWithObject:object context:context];
	return nil;
}


-(NSString*) description{
	return [NSString stringWithFormat:@"in %@ execute %@",self.scheduledTime,self.body];
}

- (void)dealloc
{
    [super dealloc];
}

@end
