//
//  NSExpressionSetVariable.m
//  Layer2
//
//  Created by Daniel Barney on 5/15/11.
//  Copyright 2011 student. All rights reserved.
//

#import "NSExpressionSetVariable.h"


@implementation NSExpressionSetVariable

@synthesize variable,value;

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

-(id)initWithVariable:(NSExpression*)theVariable andValue:(NSExpression*)theValue{
	self = [self init];
	if(self){
		self.variable = theVariable;
		self.value = theValue;
	}
	return nil;
}

- (id)expressionValueWithObject:(id)object context:(NSMutableDictionary *)context{
	id ret = nil;

	return ret;
}

-(NSString*) description{
	return [NSString stringWithFormat:@"set %@ to %@",self.variable,self.value];
}

@end
