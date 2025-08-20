//
//  NSExpressionSetVariableValue.m
//  Layer2
//
//  Created by Daniel Barney on 5/16/11.
//  Copyright 2011 student. All rights reserved.
//

#import "NSExpressionSetVariableValue.h"


@implementation NSExpressionSetVariableValue

@synthesize varName,value;

- (id)init
{
    self = [super init];
    if (self) {
        // Initialization code here.
    }
    
    return self;
}

-(id)initWithName:(NSExpression*) name andValue:(NSExpression*)theValue{
	self = [self init];
	if(self){
		self.varName = name;
		self.value = theValue;
	}
	return self;
}


- (id)expressionValueWithObject:(id)object context:(NSMutableDictionary *)context{
	id name = [self.varName expressionValueWithObject:object context:context];
	id aValue = [self.value expressionValueWithObject:object context:context];
	
	if([[context objectForKey:@"_PRIVATE 0 Block Context"] containsValueForKey:name]){
		[context setValue:aValue forKeyPath:name];
	}else{
		/*
		 I need to define the behavior if the variable is not defined
		 */
	}
	return aValue;
}

-(NSString*) description{
	return [NSString stringWithFormat:@"set %@ to %@",self.varName,self.value];
}

- (void)dealloc
{
    [super dealloc];
}

@end
