//
//  NSExpressionBlock.m
//  Layer2
//
//  Created by Daniel Barney on 5/16/11.
//  Copyright 2011 student. All rights reserved.
//

#import "NSExpressionBlock.h"


@implementation NSExpressionBlock

@synthesize body;

- (id)init
{
    self = [super init];
    if (self) {
        // Initialization code here.
    }
    
    return self;
}


-(id)initWithBody:(NSExpression*)theBody{
	self = [self init];
	
	if(self){
		self.body = theBody;
	}
	
	return self;
}


- (id)expressionValueWithObject:(id)object context:(NSMutableDictionary *)context{
	id previousBlockValues = [context objectForKey:@"_PRIVATE 0 Block Context"];
	NSMutableDictionary *blockValues = [NSMutableDictionary dictionaryWithObject:previousBlockValues forKey:@"_PRIVATE 0 Block Context"];
	[context setObject:blockValues forKey:@"_PRIVATE 0 Block Context"];
	id ret = [self.body expressionValueWithObject:object context:context];
	[context setObject:previousBlockValues forKey:@"_PRIVATE 0 Block Context"];
	return ret;
}

-(NSString*) description{
	return [self.body description];
}


- (void)dealloc
{
    [super dealloc];
}

@end
