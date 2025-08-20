//
//  ResourceState.h
//  Layer2
//
//  Created by Daniel Barney on 5/4/11.
//  Copyright 2011 student. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "Node.h"


@interface ResourceState : NSObject {
@private
	int ID;
}

@property (nonatomic) BOOL finished;
@property (nonatomic, retain) NSMutableSet *filledRequirements;
@property (nonatomic, retain) NSMutableDictionary *status;
@property (assign, nonatomic) NSString *name;
@property (retain, nonatomic) NSString *state;
@property (assign, nonatomic) Node *currentState;
@property (assign, nonatomic) ResourceState *memberOf;
@property (nonatomic,readonly) int UNIQUEID;

-(void)release:(ResourceState*) resource;
-(BOOL)canFill:(ResourceState*)requirement;
-(void)fillRequirement:(ResourceState*)requirement;

+(ResourceState*)newFromState:(Node*)state andName:(NSString*)name;
+(ResourceState*)newFromState:(Node*)state;

-(void)checkFinish;
-(void)finish;
-(void)destroy;

-(int)priority;
-(int)reqirementsLeftTillDone;

-(id)executeCreationScript;
-(id)executeDestructionScript;
-(id)executeCanCreateScript;
-(id)executePriorityScript;

@end
