//
//  NSExpressionsControlIf.m
//  Layer2
//
//  Created by Daniel Barney on 5/14/11.
//  Copyright 2011 student. All rights reserved.
//

#import "NSExpressionsControlIf.h"


@implementation NSExpressionsControlIf

@synthesize comparator,trueBody,falseBody;

- (id)init
{
    self = [super init];
    if (self) {
        // Initialization code here.
    }
    
    return self;
}

-(id)initWithComparator:(NSExpression*)theComparator trueBody:(NSExpression*)theTrueBody andFalseBody:(NSExpression*)theFalseBody{
	self = [self init];
	if(self){
		self.comparator = theComparator;
		self.trueBody = theTrueBody;
		self.falseBody = theFalseBody;
	}
	return self;
}


- (id)expressionValueWithObject:(id)object context:(NSMutableDictionary *)context{
	id ret = nil;
	if([[self.comparator expressionValueWithObject:object context:context] boolValue]){
		ret = [self.trueBody expressionValueWithObject:object context:context];
	}else{
		ret = [self.falseBody expressionValueWithObject:object context:context];
	}
	return ret;
}

- (void)dealloc
{
    [super dealloc];
}

-(NSString*) description{
	return [NSString stringWithFormat:@"\nif(%@) then\n%@;\nelse\n%@;\n",self.comparator,self.trueBody,self.falseBody];
}
@end
