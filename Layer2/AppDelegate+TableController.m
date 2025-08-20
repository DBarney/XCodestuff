//
//  AppDelegate+TableController.m
//  Layer2
//
//  Created by Daniel Barney on 5/11/11.
//  Copyright 2011 student. All rights reserved.
//

#import "AppDelegate+TableController.h"
#import "Node.h"

#import <Threadable/Threadable.h>


@implementation Layer2AppDelegate (TableController)

- (id)tableView:(NSTableView *)aTableView objectValueForTableColumn:(NSTableColumn *)aTableColumn row:(NSInteger)rowIndex{
	if([self table] == aTableView){
		return [[[[Node allNodes] allObjects] objectAtIndex:rowIndex] name];
	}else{
		if([[[aTableColumn headerCell]stringValue] isEqualToString:@"Usage Type"]){
			return [self comboBoxCell:nil objectValueForItemAtIndex:[[[[Node allNodes] allObjects] objectAtIndex:[[self table] selectedRow]] stepUsageRequirementAtIndex:rowIndex]];
		}else{
			return [[[[[Node allNodes] allObjects] objectAtIndex:[[self table] selectedRow]] nodeRequirementAtIndex:rowIndex] name];
		}
	}
}

- (void)tableView:(NSTableView *)aTableView setObjectValue:anObject forTableColumn:(NSTableColumn *)aTableColumn row:(NSInteger)rowIndex{
	if([self table] == aTableView){
		NSLog(@"tried to set the value");
		[[[[Node allNodes] allObjects] objectAtIndex:rowIndex] setName:anObject];
		[self selectRow:aTableView];
	}else{
		if([[[aTableColumn headerCell] stringValue] isEqualToString:@"Usage Type"]){
			NSLog(@"tried to set it to : %@",anObject);
			int result = StepUsage_UNDF;
			if([anObject isEqualToString:@"Destroy"]){
				result = StepUsage_DestroyOnUse;
			}else if([anObject isEqualToString:@"Release"]){
				result = StepUsage_ReleaseOnUse;
			}else if([anObject isEqualToString:@"Retain"]){
				result = StepUsage_RetainOnUse;
			}else if([anObject isEqualToString:@"Produce"]){
				result = StepUsage_ProduceOnCompletion;
			}
			
			Node* selectedNode = [[[Node allNodes] allObjects] objectAtIndex:[[self table] selectedRow]];
			typeAndNode tAndN;
			NSLog(@"%@",selectedNode);
			NSValue *stored = [selectedNode.steps objectAtIndex:rowIndex];
			NSLog(@"%@",stored);
			
			NSLog(@"%s",[stored objCType]);
			[stored getValue:&tAndN];
			NSLog(@"%@",tAndN.theNode);
			tAndN.theType = result;
			[selectedNode.steps replaceObjectAtIndex:rowIndex withObject:[NSValue value:&tAndN withObjCType:@encode(typeAndNode)]];
			[aTableView reloadData];
		}
	}
}


- (NSInteger)numberOfRowsInTableView:(NSTableView *)aTableView{
	if([self table] == aTableView){
		return [[Node allNodes] count];
	}else{
		int index = [[self table] selectedRow];
		index = index > 0 ?index : 0;
		NSArray *allObs = [[Node allNodes] allObjects];
		if ([allObs count] == 0) {
			return 0;
		}
		return [[[allObs objectAtIndex:index] requirements] count];
	}
}

-(IBAction)selectRow:(id)sender{
	NSLog(@"selecting row");
	
	Node* selectedNode = [[[Node allNodes] allObjects] objectAtIndex:[[self table] selectedRow]];
	
	[[self productionCost] setIntValue: [selectedNode productionCost]];
	
	[[self inturruptionCost] setIntValue: [selectedNode inturruptCost]];
	
	[[self displayName] setStringValue: [selectedNode name]];
	
	NSLog(@"trying : %@",[selectedNode canCreateScript]);
	NSLog(@"trying : %@",[selectedNode priorityScript]);
	NSLog(@"trying : %@",[selectedNode creationScript]);
	NSLog(@"trying : %@",[selectedNode destructionScript]);
	
	[[self theCanCreateScript] setString:[selectedNode canCreateScript]];
	[[self thePriorityScript] setString:[selectedNode priorityScript]];
	[[self createScript] setString:[selectedNode creationScript]];
	[[self destructScript] setString:[selectedNode destructionScript]];
	
	[[self requirements] reloadData];
}


-(IBAction)changeProductionTime:(id)sender{
	[[[[Node allNodes] allObjects] objectAtIndex:[[self table] selectedRow]] setProductionCost:[sender intValue]];
}
-(IBAction)changeInturruptTime:(id)sender{
	[[[[Node allNodes] allObjects] objectAtIndex:[[self table] selectedRow]] setInturruptCost:[sender intValue]];
}



-(IBAction)Go:(id)sender{
	
	[[Engine defaultForThread] start];
}

-(IBAction)Stop:(id)sender{
	[[Engine defaultForThread] stop];
}

- (id)comboBoxCell:(NSComboBoxCell *)aComboBoxCell objectValueForItemAtIndex:(NSInteger)index{
	NSString *value = nil;
	switch (index) {
		case 1:
			value = @"Destroy";
			break;
		case 2:
			value = @"Release";
			break;
		case 3:
			value = @"Retain";
			break;
		case 4:
			value = @"Produce";
			break;
		default:
		case 0:
			value = @"UNDEFINED";
			break;
	}
	return value;
}

- (NSInteger)numberOfItemsInComboBoxCell:(NSComboBoxCell *)aComboBoxCell{
	return 5;
}


-(IBAction)New:(id)sender{
	[[Node alloc] init];
	[[self table] reloadData];
}

-(IBAction)Delete:(id)sender{
	NSLog(@"trying to delete %@",[[[Node allNodes] allObjects] objectAtIndex:[[self table] selectedRow]]);
}

- (BOOL)tableView:(NSTableView *)tv writeRowsWithIndexes:(NSIndexSet *)rowIndexes toPasteboard:(NSPasteboard*)pboard
{
    // Copy the row numbers to the pasteboard.
    NSData *data = [NSKeyedArchiver archivedDataWithRootObject:rowIndexes];
    [pboard declareTypes:[NSArray arrayWithObject:@"Node Types"] owner:self];
    [pboard setData:data forType:@"Node Types"];
    return YES;
}

- (NSDragOperation)tableView:(NSTableView*)tv validateDrop:(id <NSDraggingInfo>)info proposedRow:(NSInteger)row proposedDropOperation:(NSTableViewDropOperation)op
{
    // Add code here to validate the drop
    NSLog(@"validate Drop %lu",op);
	
	if(op != 1) return NSDragOperationNone;
	
	if([info draggingSource] == [self table]){
		return NSDragOperationCopy;
	}else{
		return NSDragOperationNone;
	}
}

- (BOOL)tableView:(NSTableView *)aTableView acceptDrop:(id <NSDraggingInfo>)info
			  row:(NSInteger)row dropOperation:(NSTableViewDropOperation)operation
{
    NSPasteboard* pboard = [info draggingPasteboard];
    NSData* rowData = [pboard dataForType:@"Node Types"];
    NSIndexSet* rowIndexes = [NSKeyedUnarchiver unarchiveObjectWithData:rowData];
    NSInteger dragRow = [rowIndexes firstIndex];
	
	NSLog(@"trying to copy over");
	if([info draggingSource] == [self table]){
		NSLog(@"trying to copy over");
		
		Node* addTo = [[[Node allNodes] allObjects] objectAtIndex:[[self table] selectedRow]];
		Node* dragged = [[[Node allNodes] allObjects] objectAtIndex:dragRow];
		NSLog(@"adding %@ as  requirement of %@",dragged,addTo);
		[addTo addStep:StepUsage_UNDF forNode:dragged atIndex:row];
		NSLog(@"number of requirements : %lu",[[addTo requirements] count]);
		[aTableView reloadData];
		return YES;
	}
	return NO;
    // Move the specified row to its new location...
}

@end