//
//  NSExpressionNoOp.m
//  Layer2
//
//  Created by Daniel Barney on 5/13/11.
//  Copyright 2011 student. All rights reserved.
//

#import "NSExpressionNoOp.h"


@implementation NSExpressionNoOp

@synthesize LHS,RHS;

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
- (id)expressionValueWithObject:(id)object context:(NSMutableDictionary *)context{
	[[self LHS] expressionValueWithObject:object context:context];
	return [[self RHS] expressionValueWithObject:object context:context];	
}

-(id)initWithLHS:(NSExpression*)theLHS andRHS:(NSExpression*)theRHS{
	self = [self init];
	if(self){
		self.LHS = theLHS;
		self.RHS = theRHS;
	}
	return self;
}

-(NSString*) description{
	if(self.LHS == nil){
		return [NSString stringWithFormat:@"%@",self.RHS];
	}else{
		return [NSString stringWithFormat:@"%@;\n%@",self.LHS,self.RHS];
	}
}
@end
