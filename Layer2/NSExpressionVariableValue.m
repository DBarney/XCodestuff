//
//  NSExpressionVariableValue.m
//  Layer2
//
//  Created by Daniel Barney on 5/16/11.
//  Copyright 2011 student. All rights reserved.
//

#import "NSExpressionVariableValue.h"


@implementation NSExpressionVariableValue

@synthesize varName;

- (id)init
{
    self = [super init];
    if (self) {
        // Initialization code here.
    }
    
    return self;
}


-(id)initWithName:(NSString*)name{
	self = [self init];
	if(self){
		self.varName = name;
	}
	return self;
}

- (id)expressionValueWithObject:(id)object context:(NSMutableDictionary *)context{
	
	id blockVars = [context objectForKey:@"_PRIVATE 0 Block Context"];
	while (blockVars != nil  && ![blockVars containsValueForKey:self.varName]){
		blockVars = [blockVars objectForKey:@"_PRIVATE 0 Block Context"];
	}
	
	return [blockVars objectForKey:self.varName];
}

-(NSString*) description{
	return self.varName;
}


- (void)dealloc
{
    [super dealloc];
}

@end
