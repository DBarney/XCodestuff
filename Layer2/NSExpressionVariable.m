//
//  NSExpressionVariableCreation.m
//  Layer2
//
//  Created by Daniel Barney on 5/16/11.
//  Copyright 2011 student. All rights reserved.
//

#import "NSExpressionVariable.h"


@implementation NSExpressionVariable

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
	//we create a spot for the variable
	[[context objectForKey:@"_PRIVATE 0 Block Context"] setObject:[NSNull null] forKey:self.varName];
	return nil;
}

-(NSString*) description{
	return self.varName;
}

- (void)dealloc
{
    [super dealloc];
}

@end
