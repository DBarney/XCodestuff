//
//  ResourceState.m
//  Layer2
//
//  Created by Daniel Barney on 5/4/11.
//  Copyright 2011 student. All rights reserved.
//

#import "ResourceState.h"
#import "StatsPackage.h"


@interface ResourceState (Private)
-(void)checkFinish;
@end

@implementation ResourceState

@synthesize name,state,currentState,status,UNIQUEID,filledRequirements,finished,memberOf;

- (id)init
{
    self = [super init];
    if (self) {
        // Initialization code here.
		self.status = [[NSMutableDictionary alloc] init];
		static int runningCounter=0;
		self.filledRequirements = [[NSMutableSet alloc] init];
		finished = NO;
		memberOf = nil;
		UNIQUEID = __sync_fetch_and_add_4(&runningCounter, 1);
		[[StatsPackage stats] registerNewResource:self];
    }
    
    return self;
}

- (void)dealloc
{
    [super dealloc];
}

-(void)finish{
	if(!__sync_bool_compare_and_swap(&finished,NO,YES)){
		return;
	}
	[self.currentState.inProgress removeObject:self];
	[self.currentState.produced addObject:self];
	for (NSValue *val in [self.currentState steps]) {
		typeAndNode temp;
		[val getValue:&temp];
		if(temp.theType == StepUsage_ReleaseOnUse || temp.theType == StepUsage_DestroyOnUse || temp.theType == StepUsage_ProduceOnCompletion){
			ResourceState *found = nil;
			for (ResourceState *res in self.filledRequirements) {
				if([res.currentState isEqualTo:temp.theNode]){
					found = res;
					break;
				}
			}
			if(found != nil){
				[self release:found];
				if(temp.theType == StepUsage_DestroyOnUse){
					[found destroy];
				}
			}else if(temp.theType == StepUsage_ProduceOnCompletion){
				[ResourceState newFromState:temp.theNode];
			}else{
				NSLog(@"missing resource");
			}
		}
	}
	[[StatsPackage stats] resourceIsDone:self];
	finished = YES;
}

-(void)destroy{
	[self.currentState.inProgress removeObject:self];
	[self.currentState.produced removeObject:self];
	[[StatsPackage stats] resourceWasDestroyed:self];
}

-(void)release:(ResourceState*) resource{
	if([self.filledRequirements containsObject:resource]){
		[self.filledRequirements removeObject:resource];
		[resource.currentState.produced addObject:resource];
		[resource.currentState.busy removeObject:resource];
		[resource setMemberOf:nil];
		[[StatsPackage stats] resourceIsDone:resource];
	}
}

-(void)setFinished:(BOOL)fin{
	finished = fin;
	if (fin && [self memberOf] != nil) {
		[[self memberOf] checkFinish];
	}else if([self memberOf] != nil){
		[[self memberOf] setFinished:NO];
	}
}

-(void)fillRequirement:(ResourceState*)requirement{
	/*
	 1. see if the requirement is a needed requirement
	 2. see if there is a spot available that needs filling
	 3. add it in, and remove it from the produced NSSet on its Node
	 4. add it into the busy NSSet on its Node.
	 */
	
	if([self canFill:requirement]){
		[[StatsPackage stats] resource:requirement hasBecomeBusyWith:[self currentState]];
		[filledRequirements addObject:requirement];
		[[requirement.currentState produced] removeObject:requirement];
		[[requirement.currentState busy] addObject:requirement];
		[requirement setMemberOf:self];
	}
}

-(BOOL)canFill:(ResourceState*)requirement{
	BOOL ret = NO;
	if([self finished]) return NO;
	NSPredicate *filterBy = [NSPredicate predicateWithFormat:@"SELF == %@",requirement.currentState];
	NSArray *temp = [self.currentState requirements];
	NSArray *needsToBeFilled = [[self.currentState requirements] filteredArrayUsingPredicate:filterBy];
	int fillCount = [needsToBeFilled count];
	if(fillCount > 0){
		NSPredicate *requFilterBy = [NSPredicate predicateWithFormat:@"SELF.currentState == %@",requirement.currentState];
		NSSet *canBeFilled = [self.filledRequirements filteredSetUsingPredicate:requFilterBy];
		int canBeFillCount = [canBeFilled count];
		if(canBeFillCount < fillCount){
			ret = YES;
		}
	}
	return ret;
}


-(void)checkFinish{
	if([filledRequirements count] == [[self.currentState requirements] count]){
		[self finish];
	}
}

-(int)priority{
	if(self.memberOf != nil){
		return [self.memberOf priority];
	}
//	int pri = self.currentState.numberNeeded <= [self.currentState.produced count] ? 0 : self.currentState.priority;
	return self.currentState.priority;
}

+(ResourceState*)newFromState:(Node*)state andName:(NSString*)name{
	ResourceState *thing = [[ResourceState alloc] init];
	[thing setName:name];
	[thing setCurrentState:state];
	thing->ID = [state newID];
	[[state inProgress] addObject:thing];
	[[StatsPackage stats] resourceIsInProgress:thing];
	[thing checkFinish];
	NSLog(@"Reuslt of creation: %@",[thing executeCreationScript]);
	return thing;
}

+(ResourceState*)newFromState:(Node*)state{
	return [self newFromState:state andName:[state name]];
}



-(id)executeScript:(NSExpression*)code{
	return [code expressionValueWithObject:self context:nil];
}

-(id)executeCreationScript{
	return [self executeScript:self.currentState.creationExpression];
}
-(id)executeDestructionScript{
	return [self executeScript:self.currentState.destructionExpression];
}
-(id)executeCanCreateScript{
	return [self executeScript:self.currentState.canCreateExpression];
}
-(id)executePriorityScript{
	return [self executeScript:self.currentState.priorityExpression];
}


-(NSString*) description{
	return [NSString stringWithFormat:@"%@ %i %i",self.name,ID,UNIQUEID];
}

@end
