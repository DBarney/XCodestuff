//
//  Node.h
//  Layer2
//
//  Created by Daniel Barney on 5/4/11.
//  Copyright 2011 student. All rights reserved.
//

#import <Foundation/Foundation.h>


enum StepUsage {
	StepUsage_UNDF = 0,
	StepUsage_DestroyOnUse,
	StepUsage_ReleaseOnUse,
	StepUsage_RetainOnUse,
	StepUsage_ProduceOnCompletion
	};

enum InturruptResult{
	InturruptResult_Continue = 0,
	InturruptResult_StartOver
};

@interface Node : NSObject {
@private
	int ID_count;
	
	enum StepUsage *cache_requiredTypes;
	Node **cache_requiredNodes;
	int cache_count;
	int cache_productionTime;
	NSArray *cached_requirements;
	NSArray *cached_types;
}

@property (nonatomic, assign) NSMutableArray *steps;
@property (nonatomic, assign) NSString *name;

@property (nonatomic) int productionCost;
@property (nonatomic) int inturruptCost;
@property (nonatomic) float reworkPercentage;

@property (nonatomic) int priority;
@property (nonatomic) int numberNeeded;
@property (nonatomic) BOOL canCreate;
@property (nonatomic) enum InturruptResult behaviorOnInturrupt;

@property (nonatomic, retain) NSArray *children;
@property (nonatomic, retain) NSMutableSet *inProgress;
@property (nonatomic, retain) NSMutableSet *produced;
@property (nonatomic, retain) NSMutableSet *busy;

@property (nonatomic,readonly) int UNIQUEID;

@property (nonatomic, copy) NSString *creationScript;
@property (nonatomic, copy) NSString *destructionScript;
@property (nonatomic, copy) NSString *priorityScript;
@property (nonatomic, copy) NSString *canCreateScript;


@property (nonatomic, retain) NSExpression *creationExpression;
@property (nonatomic, retain) NSExpression *destructionExpression;
@property (nonatomic, retain) NSExpression *priorityExpression;
@property (nonatomic, retain) NSExpression *canCreateExpression;


+(Node*)newWithName:(NSString*)name;
+(NSMutableSet*)allNodes;

-(void)addStep:(enum StepUsage)type forNode:(Node*) aNode;
-(void)addStep:(enum StepUsage)type forNode:(Node*) aNode atIndex:(int)index;
-(void)finish;

-(BOOL)canStart;

-(int)totalLiving;
-(int)totalCreated;
-(int)newID;
-(NSArray*)requirements;
-(enum StepUsage)stepUsageRequirementAtIndex:(int)index;
-(Node*)nodeRequirementAtIndex:(int)index;
-(long)totalProductionTime;

@end


typedef struct typeAndNode {
	enum StepUsage theType;
	Node *theNode;
} typeAndNode;
