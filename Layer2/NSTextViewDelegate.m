//
//  NSTextViewDelegate.m
//  Layer2
//
//  Created by Daniel Barney on 5/12/11.
//  Copyright 2011 student. All rights reserved.
//

#import "NSTextViewDelegate.h"
#import "ResourceState.h"
#import "ExtendedSyntax.h"


@implementation Layer2AppDelegate (NSTextViewDelegate)


- (void)textDidEndEditing:(NSNotification *)aNotification{
	
	Node* selectedNode = [[[Node allNodes] allObjects] objectAtIndex:[[self table] selectedRow]];
	if([aNotification object] == [self createScript]){
		NSLog(@"create %@",[[self createScript] string]);
		selectedNode.creationScript = [[self createScript] string];
		selectedNode.creationExpression = [NSExpression parse:selectedNode.creationScript];
		NSLog(@"%@",selectedNode.creationExpression);
		
	}else if([aNotification object] == [self destructScript]){
		NSLog(@"destruct %@",[[self destructScript] string]);
		selectedNode.destructionScript = [[self destructScript] string];
		selectedNode.destructionExpression = [NSExpression parse:selectedNode.creationScript];
		
	}else if([aNotification object] == [self thePriorityScript]){
		NSLog(@"priority");
		selectedNode.priorityScript = [[self thePriorityScript] string];
		selectedNode.priorityExpression = [NSExpression parse:selectedNode.creationScript];
		
	}else if([aNotification object] == [self theCanCreateScript]){
		NSLog(@"can create");
		selectedNode.canCreateScript = [[self theCanCreateScript] string];
		selectedNode.canCreateExpression = [NSExpression parse:selectedNode.creationScript];
		
	}else{
		NSLog(@"didn't match any of these: %@ %@ %@ %@",[self createScript],[self destructScript],[self thePriorityScript],[self theCanCreateScript]);
	}
}

@end
