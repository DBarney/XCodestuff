//
//  NSExpressionLoop.m
//  Layer2
//
//  Created by Daniel Barney on 5/15/11.
//  Copyright 2011 student. All rights reserved.
//

#import "NSExpressionLoop.h"


@implementation NSExpressionLoop

@synthesize conditional,loop;

- (id)init
{
    self = [super init];
    if (self) {
        // Initialization code here.
    }
    
    return self;
}

- (void)dealloc
{
    [super dealloc];
}

-(id)initWithConditional:(NSExpression*)theConditional andLoop:(NSExpression*) theLoop{
	self = [self init];
	if(self){
		self.conditional = theConditional;
		self.loop = theLoop;
	}
	return nil;
}

- (id)expressionValueWithObject:(id)object context:(NSMutableDictionary *)context{
	id ret = nil;
	while ([[conditional expressionValueWithObject:object context:context] boolValue]) {
		ret = [loop expressionValueWithObject:object context:context];
	}
	return ret;
}

-(NSString*) description{
	return [NSString stringWithFormat:@"while(%@) execute %@;",self.conditional,self.loop];
}

@end
