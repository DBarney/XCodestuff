//
//  Dispatch.m
//  Layer2
//
//  Created by Daniel Barney on 5/4/11.
//  Copyright 2011 student. All rights reserved.
//

#import "Dispatch.h"
#import "StatsPackage.h"

#import <Threadable/Threadable.h>

@interface Dispatch (Private)
-(void)recursiveEcexuteBlock:(BOOL (^)(NSMutableDictionary* data,int depth,Node* aNode,enum StepUsage type))block withData:(NSMutableDictionary*)data onNode:(Node*) theNode;
-(void)executeBlock:(BOOL (^)(NSMutableDictionary* data,int depth,Node* aNode,enum StepUsage type))block withData:(NSMutableDictionary*)data onNode:(Node*) theNode atDepth:(int)count andPrevious:(Node**) previous andType:(enum StepUsage)type;
@end


@implementation Dispatch
@synthesize checkPriority,findUsed,findWork;

- (id)init
{
    self = [super init];
    if (self) {
        // Initialization code here.
		
		self.findWork = [NSPredicate predicateWithFormat:@"SELF.inProgress.@count > 0"];
		self.findUsed = [NSPredicate predicateWithFormat:@"SELF.produced.@count > 0"];
		self.checkPriority = [NSPredicate predicateWithFormat:@"SELF.priority > $BUSY.priority"];
		
		globalGoals = [[NSMutableSet alloc] init];
    }
    
    return self;
}

- (void)dealloc
{
    [super dealloc];
}


-(void)Engine:(Engine*)theEngine willChangeToState:(State) aState{
	
}
-(void)Engine:(Engine*)theEngine didChangeToState:(State) aState{
	if(aState == Stopped){
		NSLog(@"Engine Stopped");
		[[StatsPackage stats] finish];
	}
}

-(void)addGoal:(Node*)goal numberNeeded:(int)needed{
	
	[globalGoals addObject:goal];
	NSLog(@"adding in new goal");
	NSMutableSet *create = [[NSMutableSet alloc] init];
	[self recursiveEcexuteBlock:^(NSMutableDictionary* data,int depth,Node* aNode,enum StepUsage type){
		
		if((type == StepUsage_ReleaseOnUse || type == StepUsage_ProduceOnCompletion) && [[aNode produced] count] + [[aNode inProgress] count] > 0){
			NSLog(@"%@ does not need to be made",aNode);
			return NO;
		}else if(type == StepUsage_ReleaseOnUse || type == StepUsage_ProduceOnCompletion){
			NSLog(@"release on produce");
			[aNode setNumberNeeded:1];
		}else{
			[aNode setNumberNeeded:[aNode numberNeeded] + needed];
		}
		
		int count = [aNode numberNeeded] - ([[aNode inProgress] count] + [[aNode produced] count] );
//		if([aNode numberNeeded] > [[aNode inProgress] count] + [[aNode produced] count]){
//			[create addObject:aNode];
//		}

		while (count-- > 0 ) {
			[ResourceState  newFromState:aNode];
		}
		
		NSLog(@"need to create %i %@'s",[aNode numberNeeded],aNode);
		return YES;
	}withData:nil onNode:goal];
	
	
//	for(Node *aNode in create){
//		[ResourceState newFromState:aNode];
//	}

}

-(void)recursiveEcexuteBlock:(BOOL (^)(NSMutableDictionary* data,int depth,Node* aNode,enum StepUsage type))block withData:(NSMutableDictionary*)data onNode:(Node*) theNode{
	if(data == nil){
		data = [[NSMutableDictionary alloc] init];
		[data setObject:[NSNumber numberWithInt:0] forKey:@"depth"];
	}
	
	[self executeBlock:block withData:data onNode:theNode atDepth:0 andPrevious:nil andType:0];
	
}

-(void)executeBlock:(BOOL (^)(NSMutableDictionary* data,int depth,Node* aNode,enum StepUsage type))block withData:(NSMutableDictionary*)data onNode:(Node*) theNode atDepth:(int)count andPrevious:(Node**) previous andType:(enum StepUsage)type{
	
	if(!block(data,count,theNode,type)) return;
	
	NSArray *reqs = [theNode requirements];
	int i=0;
	Node **Check = malloc(sizeof(Node*)*(count+1));
	if(count != 0){
		memcpy(Check, previous, sizeof(Node*)*(count+1));
	}
	Check[count] = theNode;
	for (Node *aReq in reqs) {
		for (int loc = 0; loc < count+1; loc++) {
			if ([Check[loc] isEqual:aReq]) {
				return;
			}
		}
		enum StepUsage temp = [theNode stepUsageRequirementAtIndex:i++];
		if(temp == StepUsage_ProduceOnCompletion) continue;
		[self executeBlock:block withData:data onNode:aReq atDepth:count+1 andPrevious:Check andType:temp];
	}
	free(Check);
}

-(void)generatePriorities{
//	NSMutableSet *create = [[NSMutableSet alloc] init];
	if ([globalGoals count] > 0) {
		
		for (Node *aNode in [Node allNodes]) {
			[aNode setPriority:0];
		}
		for (Node *aGoal in globalGoals) {
			
			[self recursiveEcexuteBlock:^(NSMutableDictionary* data,int depth,Node* aNode,enum StepUsage type){
				
				[aNode setPriority:[aNode priority]+depth];
				//we stop being recursive when this node is full
				return (BOOL)!([aNode numberNeeded] < [[aNode produced] count] + [[aNode busy] count]);
				
				//this should have all of the nodes in a goal be created that can be created
				
				//NSLog(@"%@ has priority %i",aNode,[aNode priority]);
				return YES;
			}withData:nil onNode:aGoal];
		}
	}
}

-(void)reassignWork:(NSSet *) workToDo{
	@try {
	
	for (Node* work in workToDo) {
		NSSet *allWorkItems = work.inProgress;
		for (ResourceState *work_item in allWorkItems) {
			for (Node *req in [work requirements]) {
				
				
				ResourceState *busy_item = [req.busy anyObject];
				
				if(busy_item == nil || ![checkPriority evaluateWithObject:work_item substitutionVariables:[NSDictionary dictionaryWithObject:busy_item forKey:@"BUSY"]]) {
					break;
				}
				
				NSLog(@"%@ has priority %i and %@ has priority %i",work_item,[work_item priority],busy_item,[busy_item priority]);
				if([busy_item priority] == 0){
					[busy_item priority];
				}
				
				while (busy_item.memberOf != work_item && [work_item canFill:busy_item]) {
					ResourceState *parent = [busy_item memberOf];
					[parent release:busy_item];
					
					
					[parent setFinished:NO];
					[parent.currentState.produced removeObject:parent];
					[parent.currentState.busy removeObject:parent];
					
					[parent.currentState.inProgress addObject:parent];
					
					[busy_item.currentState.produced removeObject:busy_item];
					[work_item fillRequirement:busy_item];
					[[work_item scheduleEvent:work.productionCost + req.inturruptCost] checkFinish];
//					NSLog(@"%@ will be repurposed for use in %@ after %i",busy_item,work_item,work.productionCost + req.inturruptCost);
					busy_item = [req.inProgress anyObject];
				}
			}
		}
		
	}
		
	}
	@catch (NSException *exception) {
		static int mutationCount =0;
		mutationCount++;
		NSLog(@"mutated %i",mutationCount);
	}
}

-(void)assignWork:(NSSet *) workToDo withUsed:(NSSet *) canBeUsed{
	for (Node* work in workToDo) {
		NSSet *allTheThings = work.inProgress;
		for (ResourceState *work_item in allTheThings) {
			for (Node* use in canBeUsed) {
				ResourceState *use_item = [use.produced anyObject];
				while ([work_item canFill:use_item]) {
					[work_item fillRequirement:use_item];
					[[work_item scheduleEvent:work.productionCost] checkFinish];
//					NSLog(@"%@ will be put to use in %@ after %i cycles",use_item,work_item,work.productionCost);
					use_item = [use.produced anyObject];
				}
			}
		}
	}
}

-(void)EngineLooped:(Engine*)theEngine{
//	NSLog(@"scheduling started");
	
	[self generatePriorities];
	
	//create all the work that we can
	for (Node *aNode in [Node allNodes]) {
//		NSLog(@"can create %@",aNode);
		while([aNode canStart]){
			[ResourceState newFromState:aNode];
			NSLog(@"creating %@",aNode);
		}
	}
	
	NSSet *workToDo = [[Node allNodes] filteredSetUsingPredicate:findWork];
	[self reassignWork:workToDo];
	NSSet *canBeUsed = [[Node allNodes] filteredSetUsingPredicate:findUsed];
	NSLog(@"work : %@",workToDo);
	NSLog(@"use : %@",canBeUsed);
	[self assignWork:workToDo withUsed:canBeUsed];
	
	[[StatsPackage stats] cycleDone];
}

@end
