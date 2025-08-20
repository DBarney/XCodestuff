//
//  Layer2AppDelegate.m
//  Layer2
//
//  Created by Daniel Barney on 8/16/10.
//  Copyright 2010 student. All rights reserved.
//

#import "Layer2AppDelegate.h"
#import "Dispatch.h"

#import <Threadable/Threadable.h>

@implementation Layer2AppDelegate

@synthesize window;
@synthesize table,productionCost,inturruptionCost,requirements,displayName;
@synthesize theCanCreateScript,thePriorityScript,destructScript,createScript;

- (void)applicationDidFinishLaunching:(NSNotification *)aNotification {
	
	[[self requirements] registerForDraggedTypes:[NSArray arrayWithObject:@"Node Types"]];
	
	// Insert code here to initialize your application 
	Dispatch *newDispatch = [[Dispatch alloc] init];
	Engine *testEngine = [[Engine alloc] init];
	[testEngine makeDefaultForCurrentThread];
	[testEngine addDelegate:newDispatch];
	[testEngine setSignalEveryCycle:YES];
	
	NSLog(@"setting up nodes");
	
	Node *Resource = [Node newWithName:@"Resource"];
	[Resource setCanCreate:NO];
	
	Node *Resource_Tree = [Node newWithName:@"Tree"];
	[Resource_Tree setCanCreate:NO];
	Node *Resource_Rock = [Node newWithName:@"Rock"];
	[Resource_Rock setCanCreate:NO];
	
	[Resource setChildren:[NSArray arrayWithObjects:Resource_Tree,Resource_Rock, nil]];
	
	Node *Construction = [Node newWithName:@"Resource"];
	[Construction setCanCreate:NO];
	
	Node *Item_Log = [Node newWithName:@"Log"];
	Node *Item_Stone = [Node newWithName:@"Stone"];
	Node *Item_Door = [Node newWithName:@"Door"];
	
	[Construction setChildren:[NSArray arrayWithObjects:Item_Log,Item_Stone, nil]];
	
	Node *Weapon = [Node newWithName:@"Weapon"];
	[Weapon setCanCreate:NO];
	Node *Item_Axe = [Node newWithName:@"Axe"];
	[Item_Axe setCanCreate:NO];
	Node *Item_Pick = [Node newWithName:@"Pick"];
	[Item_Pick setCanCreate:NO];
	Node *Item_Biscut = [Node newWithName:@"Biscut"];
	[Item_Biscut setCanCreate:NO];
	Node *Item_Beer = [Node newWithName:@"Beer"];
	[Item_Beer setCanCreate:NO];
	
	[Weapon setChildren:[NSArray arrayWithObjects:Item_Axe, Item_Pick, nil]];
	
	Node *Child = [Node newWithName:@"Dwarf Child"];
	Node *Dwarf_Bum = [Node newWithName:@"Dwarf_Bum"];
	Node *Dwarf = [Node newWithName:@"Dwarf"];
	[Dwarf setCanCreate:NO];
	
	Node *Eat = [Node newWithName:@"Eat Food"];
	[Eat addStep:StepUsage_ReleaseOnUse forNode:Dwarf];
	[Eat addStep:StepUsage_DestroyOnUse forNode:Item_Biscut];
	[Eat setProductionCost:30];
	
	Node *Drink = [Node newWithName:@"Drink Beer"];
	[Drink addStep:StepUsage_ReleaseOnUse forNode:Dwarf];
	[Drink addStep:StepUsage_DestroyOnUse forNode:Item_Beer];
	[Drink setProductionCost:35];
	
	[Dwarf_Bum addStep:StepUsage_DestroyOnUse forNode:Child];
	[Dwarf_Bum setProductionCost:500];
	
	
	
	Node *Relation_Marriage = [Node newWithName:@"Relationship Marriage"];
	[Relation_Marriage addStep:StepUsage_RetainOnUse forNode:Dwarf];
	[Relation_Marriage addStep:StepUsage_RetainOnUse forNode:Dwarf];
	[Relation_Marriage setProductionCost:600];
	
	[Child addStep:StepUsage_ReleaseOnUse forNode:Relation_Marriage];
	[Child setProductionCost:300];
	
	
	Node *Dwarf_Social = [Node newWithName:@"Dwarf Socializer"];
	[Dwarf_Social addStep:StepUsage_RetainOnUse forNode:Dwarf_Bum];
	
	Node *Dwarf_Hauler = [Node newWithName:@"Dwarf Hauler"];
	[Dwarf_Hauler addStep:StepUsage_RetainOnUse forNode:Dwarf_Bum];
	[Dwarf_Hauler setProductionCost:10];
	[Dwarf_Hauler setInturruptCost:10];
	
	Node *Dwarf_Woodcutter = [Node newWithName:@"Dwarf Woodcutter"];
	[Dwarf_Woodcutter addStep:StepUsage_RetainOnUse forNode:Dwarf_Bum];
	[Dwarf_Woodcutter addStep:StepUsage_RetainOnUse forNode:Item_Axe];
	[Dwarf_Woodcutter setProductionCost:50];
	[Dwarf_Woodcutter setInturruptCost:10];
	
	Node *Dwarf_Carpenter = [Node newWithName:@"Dwarf Carpenter"];
	[Dwarf_Carpenter addStep:StepUsage_RetainOnUse forNode:Dwarf_Bum];
	[Dwarf_Carpenter setProductionCost:30];
	[Dwarf_Carpenter setInturruptCost:10];
	
	Node *Dwarf_Miner = [Node newWithName:@"Dwarf Miner"];
	[Dwarf_Miner addStep:StepUsage_RetainOnUse forNode:Dwarf_Bum];
	[Dwarf_Miner addStep:StepUsage_RetainOnUse forNode:Item_Pick];
	[Dwarf_Miner setProductionCost:50];
	[Dwarf_Miner setInturruptCost:10];
	
	[Dwarf setChildren:[NSArray arrayWithObjects:Dwarf_Hauler,Dwarf_Woodcutter,Dwarf_Social,Dwarf_Bum, nil]];
	
	
	Node *Haul_Log = [Node newWithName:@"Haul Log"];
	[Haul_Log addStep:StepUsage_ReleaseOnUse forNode:Dwarf_Hauler];
	[Haul_Log addStep:StepUsage_RetainOnUse forNode:Item_Log];
	[Haul_Log setProductionCost:10];
	
	Node *Haul_Stone = [Node newWithName:@"Haul Stone"];
	[Haul_Stone addStep:StepUsage_ReleaseOnUse forNode:Dwarf_Hauler];
	[Haul_Stone addStep:StepUsage_RetainOnUse forNode:Item_Stone];
	[Haul_Stone setProductionCost:10];
	
	Node *Haul_Construction = [Node newWithName:@"Haul Construction"];
	[Haul_Construction addStep:StepUsage_ReleaseOnUse forNode:Dwarf_Hauler];
	[Haul_Construction addStep:StepUsage_RetainOnUse forNode:Construction];
	[Haul_Construction setProductionCost:10];
	
	[Item_Stone addStep:StepUsage_ReleaseOnUse forNode:Dwarf_Miner];
	[Item_Stone addStep:StepUsage_DestroyOnUse forNode:Resource_Rock];
	[Item_Stone setProductionCost:60];
	
	[Item_Log addStep:StepUsage_ReleaseOnUse forNode:Dwarf_Woodcutter];
	[Item_Log addStep:StepUsage_DestroyOnUse forNode:Resource_Tree];
	[Item_Log setProductionCost:40];
	
	
	Node *Building_CarpentryShop = [Node newWithName:@"Building Carpentry Shop"];
	[Building_CarpentryShop addStep:StepUsage_RetainOnUse forNode:Haul_Log];
	[Building_CarpentryShop addStep:StepUsage_RetainOnUse forNode:Haul_Log];
	[Building_CarpentryShop addStep:StepUsage_RetainOnUse forNode:Haul_Log];
	[Building_CarpentryShop setProductionCost:300];
	
	Node *Item_WoodDoor = [Node newWithName:@"Door Production"];
	[Item_WoodDoor addStep:StepUsage_ReleaseOnUse forNode:Building_CarpentryShop];
	[Item_WoodDoor addStep:StepUsage_DestroyOnUse forNode:Haul_Log];
	[Item_WoodDoor addStep:StepUsage_ReleaseOnUse forNode:Dwarf_Carpenter];
	[Item_WoodDoor setProductionCost:100];
	
	[Item_Door setChildren:[NSArray arrayWithObjects:Item_WoodDoor, nil]];
	
	/*
	
	Node* grass = [Node newWithName:@"Grass"];
	Node* sheep = [Node newWithName:@"Sheep"];
	Node* eatGrass = [Node newWithName:@"Eat Grass"];
	Node *deadSheep = [Node newWithName:@"Dead Sheep"];
	
	[grass addStep:StepUsage_ReleaseOnUse forNode:grass];
	[grass setProductionCost:10];
	
	
	[sheep addStep:StepUsage_ReleaseOnUse forNode:sheep];
	[sheep addStep:StepUsage_ReleaseOnUse forNode:sheep];
	[sheep addStep:StepUsage_ProduceOnCompletion forNode:deadSheep];
	[sheep setProductionCost:60];
	
	[deadSheep addStep:StepUsage_DestroyOnUse forNode:sheep];
	[deadSheep setProductionCost:200];
	
	[eatGrass addStep:StepUsage_DestroyOnUse forNode:grass];
	[eatGrass addStep:StepUsage_ReleaseOnUse forNode:sheep];
	[eatGrass setProductionCost:5];
	[eatGrass setPriority:1];
	
	 */
	
	/*
	NSLog(@"Found %@",[Nodes filteredSetUsingPredicate:[NSPredicate predicateWithFormat:@"ANY SELF.children.name beginswith[c] 'd'"]]);
	NSLog(@"Found %@",[Nodes filteredSetUsingPredicate:[NSPredicate predicateWithFormat:@"SELF.produced.@count == 1"]]);
	NSLog(@"Found %@",[Nodes filteredSetUsingPredicate:[NSPredicate predicateWithFormat:@"SELF.totalProductionTime == 0"]]);
	
	
	NSLog(@"Found %@",[Nodes filteredSetUsingPredicate:[NSPredicate predicateWithFormat:@"SELF.totalLiving-1 == 0"]]);
	*/
	
	/*
	 test one, we have a resource that has been created that is laking a needed resource, we want the dispatch to know to assign that resource to fill the laking part.
	 */
	
	ResourceState *Urist_McUrist = [ResourceState newFromState:Dwarf_Bum andName:@"Urist McUrist"];
	[Urist_McUrist finish];
	ResourceState *Job_Haul = [ResourceState newFromState:Haul_Log];
	ResourceState *Config_Haul = [ResourceState newFromState:Dwarf_Hauler];
	ResourceState *Log = [ResourceState newFromState:Item_Log];
	
	[Log finish];
	
	//kind of priming the pump so that it continues.
	[[self scheduleEvent:1] testing:@"starting up tests"];
	[[self scheduleEvent:1] testing:@"testing matching jobs with available resources"];
	
	
	
	ResourceState *Job_Mine = [ResourceState newFromState:Dwarf_Miner];
	ResourceState *Weapon_Pick = [ResourceState newFromState:Item_Pick];
	[[self scheduleEvent:100] testing:@"testing changing the priority levels on items"];
	[[Dwarf_Miner scheduleEvent:100] setPriority:1];
	[[Dwarf_Miner scheduleEvent:200] setPriority:0];
	[[self scheduleEvent:200] testing:@"testing changing back and reactivating a resource that has has a part taken from it"];
	[[Dwarf_Hauler scheduleEvent:200] setPriority:1];
	
	[[self scheduleEvent:300] testing:@"testing goal completion where all nodes are present"];
	[[newDispatch scheduleEvent:300] addGoal:Item_Log numberNeeded:50];
	
	for (int i = 0; i < 10; i++) {
		[[ResourceState scheduleEvent:300] newFromState:Resource_Tree];
		[[ResourceState scheduleEvent:300] newFromState:Item_Log];
	}
	[[ResourceState scheduleEvent:300] newFromState:Dwarf_Woodcutter];
	[[ResourceState scheduleEvent:300] newFromState:Item_Axe];	
	
	
	
	[[self scheduleEvent:10000] testing:@"testing goal completion where some nodes nodes are not present"];
	for (int i = 0; i < 10; i++) {
		[[ResourceState scheduleEvent:10000] newFromState:Resource_Tree];
	}
	
	[[self scheduleEvent:20000] testing:@"testing goal completion where resources are tied up lower down in the requirement stack"];
	[[newDispatch scheduleEvent:20000] addGoal:Item_WoodDoor numberNeeded:200];
	for (int i = 0; i < 200; i++) {
		[[ResourceState scheduleEvent:20000] newFromState:Resource_Tree];
	}
	[[self scheduleEvent:9999999999] testing:@"end of the simulation"];
	/*
	
	for(int i =0; i< 50; i++){
		[[ResourceState newFromState:grass] finish];
	}
	
	for(int i = 0; i<5; i++){
		[[ResourceState newFromState:sheep] finish];
	}
	
	[[self scheduleEvent:1] testing:@"priming the pump"];
	
	
	[[testEngine scheduleEvent:25] stop];
	 
	 */
	//and start it running
//	[testEngine start];
	
	[table reloadData];
	[table setFocusedColumn:1];
	
	
	
}

-(void)testing:(NSString*)message{
	NSLog(@"message: %@",message);
}

@end
