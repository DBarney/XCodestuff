//
//  InteractionThing.h
//  Colony
//
//  Created by Daniel on 12/30/08.
//  Copyright 2008 BYU-I. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "Constants.h"


@interface InteractionThing : NSObject {

	InteractionThingConstants type;
	CGPoint location;
}

-(id)initWithInteractionThing:(InteractionThingConstants ) aThing andAtLocation:(CGPoint ) aLocation;
-(CGPoint )getLocation;
@end
