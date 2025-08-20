//
//  Node.m
//  Layer2
//
//  Created by Daniel Barney on 5/4/11.
//  Copyright 2011 student. All rights reserved.
//

#import "Node.h"
#import "StatsPackage.h"

#import <Threadable/Threadable.h>

@interface Node (Private)
-(long)recursiveAdditionWithBegining:(Node*)start andPrevious:(Node **) previous count:(int)count;
@end

@implementation Node
@synthesize reworkPercentage,name,productionCost,inturruptCost,children,behaviorOnInturrupt,inProgress,priority,produced,busy,steps,numberNeeded,canCreate,UNIQUEID;

@synthesize canCreateScript,priorityScript,destructionScript,creationScript;
@synthesize canCreateExpression,priorityExpression,destructionExpression,creationExpression;

- (id)init
{
    self = [super init];
    if (self) {
        // Initialization code here.
		
		
		ID_count = 0;
		static int runningCounter = 0;
		UNIQUEID = __sync_fetch_and_add_4(&runningCounter, 1);
		
		self.name = [NSString stringWithFormat:@"%i Default",UNIQUEID];
		
		self.productionCost = 0;
		self.inturruptCost = 0;
		self.reworkPercentage = 0;
		
		self.priority = 0;
		self.numberNeeded = 0;
		self.canCreate = YES;
		self.behaviorOnInturrupt = InturruptResult_Continue;
		
		self.children = nil;
		
		self.inProgress = [[NSMutableSet alloc] init];
		self.produced = [[NSMutableSet alloc] init];
		self.busy = [[NSMutableSet alloc] init];
		
		self.steps = [[[NSMutableArray alloc] init] retain];
		cache_count = -1;
		cache_productionTime = -1;
		cache_requiredNodes = nil;
		cache_requiredTypes = nil;
		cached_requirements = nil;
		
		canCreateScript = @"";
		canCreateExpression = nil;
		priorityScript = @"";
		priorityExpression = nil;
		destructionScript = @"";
		destructionExpression = nil;
		creationScript = @"";
		creationExpression = nil;
		
    }
	[[StatsPackage stats] registerNode:self];
	[[Node allNodes] addObject:self];
	[[self scheduleEvent:1] finish];
    
    return self;
}

-(void)setName:(NSString*)aName{
	name = aName;
	[[StatsPackage stats] registerNodeName:self];
}

- (void)dealloc
{
    [super dealloc];
}
+(void)initialize{
	//set up all of our class variables
	[self allNodes];
}

+(NSMutableSet*)allNodes{
	static NSMutableSet *allNodes = nil;
	if(allNodes == nil){
		allNodes = [[NSMutableSet alloc] init];
	}
	return allNodes;
}

-(void)finish{
	if(cache_count != -1) return;
	cache_count = [self.steps count];
	
	cache_requiredNodes = malloc(sizeof(Node*)*cache_count);
	cache_requiredTypes = malloc(sizeof(enum StepUsage)*cache_count);
	
	typeAndNode storage;
	int i=0;
	for (NSValue *pair in self.steps) {
		[pair getValue:&storage];
		cache_requiredNodes[i] = storage.theNode;
		cache_requiredTypes[i] = storage.theType;
		i++;
	}
	
}

-(void)addStep:(enum StepUsage)type forNode:(Node*) aNode atIndex:(int)index{
	if(cache_count != -1 || index <0 || index > [self.steps count]) return;
	typeAndNode storage = {.theType=type, .theNode=aNode};
	[self.steps insertObject:[NSValue valueWithBytes:&storage objCType:@encode(typeAndNode)] atIndex:index];
}

-(void)addStep:(enum StepUsage)type forNode:(Node*) aNode{
	if(cache_count != -1) return;
	typeAndNode storage = {.theType=type, .theNode=aNode};
	[self.steps addObject:[NSValue valueWithBytes:&storage objCType:@encode(typeAndNode)]];
}

-(Node*)nodeRequirementAtIndex:(int)index{
	Node *ret = nil;
	if(cache_count == -1 && [self.steps count] > index && index > -1){
		NSValue *aVal =[self.steps objectAtIndex:index];
		typeAndNode temp;
		[aVal getValue:&temp];
		ret = temp.theNode;
	}else if(index < cache_count && cache_count > -1){
		ret = cache_requiredNodes[index];
	}
	return ret;
}

-(enum StepUsage)stepUsageRequirementAtIndex:(int)index{
	enum StepUsage ret = StepUsage_UNDF;
	if(cache_count == -1 && [self.steps count] > index && index > -1){
		NSValue *aVal =[self.steps objectAtIndex:index];
		typeAndNode temp;
		[aVal getValue:&temp];
		ret = temp.theType;
	}else if(index < cache_count && cache_count > -1){
		ret = cache_requiredTypes[index];
	}
	return ret;
}

-(long)totalProductionTime{
	if(cache_productionTime == -1){
		cache_productionTime = [self recursiveAdditionWithBegining:self andPrevious:&self count:1];
	}
	return cache_productionTime;
}

-(long)recursiveAdditionWithBegining:(Node*)start andPrevious:(Node **) previous count:(int)count{
	long runningTotal = 0;
	
	NSArray *reqs = [self requirements];
	int i=0;
	Node **Check = malloc(sizeof(Node*)*(count+1));
	memcpy(Check, previous, sizeof(Node*)*(count+1));
	Check[count] = self;
	for (Node *aReq in reqs) {
		for (int loc = 0; loc < count+1; loc++) {
			if ([Check[loc] isEqual:aReq]) {
				return 0;
			}
		}
		if([self stepUsageRequirementAtIndex:i++] == StepUsage_ProduceOnCompletion) continue;
		runningTotal += [aReq recursiveAdditionWithBegining:start andPrevious:Check count:count+1];
	}
	free(Check);
	return runningTotal*(1+self.reworkPercentage) + self.productionCost;
}

-(NSArray*)requirements{
	NSArray *ret;
	if(cache_count != -1){
		if(cached_requirements == nil) cached_requirements = [[NSArray arrayWithObjects:cache_requiredNodes count:cache_count] retain];
		ret = cached_requirements;
	}else{
		NSMutableArray *reqs = [[NSMutableArray alloc] init];
		typeAndNode storage;
		for (NSValue *pair in self.steps) {
			[pair getValue:&storage];
			[reqs addObject:storage.theNode];
		}
		ret = [NSArray arrayWithArray:reqs];
		[reqs release];
	}
	return ret;
}

-(NSArray*)types{
	NSArray *ret;
	if(cache_count != -1){
		if(cached_types == nil){
			NSMutableArray *temp = [[NSMutableArray alloc] init];
			for (int i = 0; i < cache_count; i++) {
				[temp addObject:[NSNumber numberWithInt:cache_requiredTypes[i]]];
			}
			cached_types = [NSArray arrayWithArray:temp];
			[temp release];
		}
		ret = cached_types;
	}else{
		NSMutableArray *reqs = [[NSMutableArray alloc] init];
		typeAndNode storage;
		for (NSValue *pair in self.steps) {
			[pair getValue:&storage];
			[reqs addObject:[NSNumber numberWithInt:storage.theType]];
		}
		ret = [NSArray arrayWithArray:reqs];
		[reqs release];
	}
	return ret;
}

-(BOOL)canStart{
	//if(!self.canCreate) return NO;
	
	NSArray *reqCahce = [self requirements];
	int howManny = [[[reqCahce lastObject] produced] count] - [[self inProgress] count];
	
	for (Node *req in reqCahce) {
		if(howManny <= 0) break;
		int test = [req.produced count];
		howManny = test < canCreate ? test : canCreate;
	}
	
	return howManny > 0;
}

+(Node*)newWithName:(NSString*)name{
	Node *thing = [[Node alloc] init];
	[thing setName:name];
	return thing;
}

-(int)totalLiving{
	return [self.inProgress count] + [self.produced count];
}

-(int)totalCreated{
	return ID_count;
}

-(int)newID{
	return __sync_fetch_and_add_4(&ID_count, 1);
}

-(NSString*)description{
	return [NSString stringWithFormat:@"%@ %i %i",[self name],[produced count],[inProgress count]];
}
- (void)encodeWithCoder:(NSCoder *)encoder{
	
	[encoder encodeObject:self.name forKey:@"Node Name"];
	[encoder encodeObject:self.children forKey:@"Node Children"];
	
	[encoder encodeObject:self.canCreateExpression forKey:@"Node Can Create Expression"];
	[encoder encodeObject:self.canCreateScript forKey:@"Node Can Create Script"];
	[encoder encodeObject:self.creationExpression forKey:@"Node Creation Expression"];
	[encoder encodeObject:self.creationScript forKey:@"Node Creations Script"];
	[encoder encodeObject:self.destructionExpression forKey:@"Node Destruction Expression"];
	[encoder encodeObject:self.destructionScript forKey:@"Node Desctruction Script"];
	[encoder encodeObject:self.priorityExpression forKey:@"Node Priority Expression"];
	[encoder encodeObject:self.priorityScript forKey:@"Node Priority Script"];
	
	[encoder encodeInt:[self.steps count] forKey:@"Node Require Count"];
	
	for(int i =0; i < [self.steps count]; i++){
		typeAndNode tAndN;
		NSValue *val = [self.steps objectAtIndex:i];
		[val getValue:&tAndN];
		[encoder encodeInt:tAndN.theType forKey:[NSString stringWithFormat:@"Node Require Type Step %i",i]];
		[encoder encodeObject:tAndN.theNode forKey:[NSString stringWithFormat:@"Node Require Node Step %i",i]];
	}
	
	[encoder encodeInt:self.UNIQUEID forKey:@"Node ID"];
	[encoder encodeInt:self.productionCost forKey:@"Node Production Cost"];
	[encoder encodeInt:self.inturruptCost forKey:@"Node Inturrupt Cost"];
	[encoder encodeInt:self.behaviorOnInturrupt forKey:@"Node Behavior On Inturrupt"];
	
}
- (id)initWithCoder:(NSCoder *)decoder{
	// constructor chaining.
	self = [self init];
	if(self){
		self.name = [decoder decodeObjectForKey:@"Node Name"];
		self.children = [decoder decodeObjectForKey:@"Node Children"];
		
		self.canCreateExpression = [decoder decodeObjectForKey:@"Node Can Create Expression"];
		self.canCreateScript = [decoder decodeObjectForKey:@"Node Can Create Script"];
		self.creationExpression = [decoder decodeObjectForKey:@"Node Creation Expression"];
		self.creationScript = [decoder decodeObjectForKey:@"Node Creations Script"];
		self.destructionExpression = [decoder decodeObjectForKey:@"Node Destruction Expression"];
		self.destructionScript = [decoder decodeObjectForKey:@"Node Desctruction Script"];
		self.priorityExpression = [decoder decodeObjectForKey:@"Node Priority Expression"];
		self.priorityScript = [decoder decodeObjectForKey:@"Node Priority Script"];
		
		
		int count = [decoder decodeIntForKey:@"Node Require Count"];
		
		for (int i = 0; i < count; i++) {
			typeAndNode tAndN = {.theNode=[decoder decodeObjectForKey:[NSString stringWithFormat:@"Node Require Node Step %i",i]], .theType=[decoder decodeIntForKey:[NSString stringWithFormat:@"Node Require Type Step %i",i]]};
			[self.steps addObject:[NSValue value:&tAndN withObjCType:@encode(typeAndNode)]];
		}
		
		UNIQUEID = [decoder decodeIntForKey:@"Node ID"];
		self.productionCost = [decoder decodeIntForKey:@"Node Production Cost"];
		self.inturruptCost = [decoder decodeIntForKey:@"Node Inturrupt Cost"];
		self.behaviorOnInturrupt = [decoder decodeIntForKey:@"Node Behavior On Inturrupt"];
	}
		 
	return self;
}

@end
