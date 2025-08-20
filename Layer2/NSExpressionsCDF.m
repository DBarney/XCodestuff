//
//  NSExpressionsCDF.m
//  Layer2
//
//  Created by Daniel Barney on 5/15/11.
//  Copyright 2011 student. All rights reserved.
//

#import "NSExpressionsCDF.h"


@implementation NSExpressionsCDF

@synthesize chosenType,node;

- (id)init
{
    self = [super init];
    if (self) {
        // Initialization code here.
    }
    
    return self;
}

-(id)initWithType:(enum type) theType andName:(NSString*)name{
	self = [self init];
	if(self){
		self.node = name;
		self.chosenType = theType;
	}
	return nil;
}

- (id)expressionValueWithObject:(id)object context:(NSMutableDictionary *)context{
	id ret = nil;
	if(self.chosenType == CDF_Create){
		
	}else if(self.chosenType == CDF_Destroy){
		
	}else if(self.chosenType == CDF_Finish){
		
	}
	return ret;
}

-(NSString*) description{
	return [NSString stringWithFormat:@"set %@ to %@",self.variable,self.value];
}

- (void)dealloc
{
    [super dealloc];
}

@end
