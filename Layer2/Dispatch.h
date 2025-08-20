//
//  Dispatch.h
//  Layer2
//
//  Created by Daniel Barney on 5/4/11.
//  Copyright 2011 student. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "ResourceState.h"


@interface Dispatch : NSObject {
@private
	
	NSMutableSet *globalGoals;
	
}

@property (nonatomic,retain) NSPredicate *findUsed;
@property (nonatomic,retain) NSPredicate *findWork;

@property (nonatomic,retain) NSPredicate *checkPriority;

-(void)addGoal:(Node*)goal numberNeeded:(int)needed;

@end
