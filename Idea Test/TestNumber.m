//
//  TestNumber.m
//  Idea Test
//
//  Created by Daniel on 7/25/09.
//  Copyright 2009 BYU-I. All rights reserved.
//

#import "TestNumber.h"


@implementation TestNumber

@synthesize one,two,three,four,five,six,seven,eight,nine,ten,eleven,twelve,thirteen;


-(id)init{
	self = [super init];
	
	return self;
}


-(void)dealloc{
	[super dealloc];
}

-(void)hello{
	NSLog(@"current value %@",[self one]);
}

@end
