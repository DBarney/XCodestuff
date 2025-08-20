//
//  InteractionThing.m
//  Colony
//
//  Created by Daniel on 12/30/08.
//  Copyright 2008 BYU-I. All rights reserved.
//

#import "InteractionThing.h"


@implementation InteractionThing



-(id)initWithInteractionThing:(InteractionThingConstants ) aThing andAtLocation:(CGPoint ) aLocation{
	self = [super init];
	type = aThing;
	location = aLocation;
	
	return self;
}


-(CGPoint )getLocation{
	return location;
}
@end
