//
//  MenuItems.m
//  Layer2
//
//  Created by Daniel Barney on 5/13/11.
//  Copyright 2011 student. All rights reserved.
//

#import "MenuItems.h"
#import "Node.h"


@implementation Layer2AppDelegate (MenuItems)



-(IBAction)new:(id)sender{
	[[Node allNodes] removeAllObjects];
	[[self table] reloadData];
	[[self requirements] reloadData];
}
-(IBAction)saveAs:(id)sender{
	NSSavePanel *panel = [NSSavePanel savePanel];
	[panel setRequiredFileType:@"simulation"];
	if([panel runModal] == NSFileHandlingPanelOKButton){
		NSURL *url = [panel URL];
		
		NSError *err;
		[[NSFileManager defaultManager] removeItemAtURL:url error:&err];
		
		if([NSKeyedArchiver archiveRootObject:[Node allNodes] toFile:[url path]]){
			NSLog(@"written");
		}
		
	}
}
-(IBAction)save:(id)sender{
	
}
-(IBAction)open:(id)sender{
	
	NSOpenPanel *panel = [NSOpenPanel openPanel];
	
	[panel setRequiredFileType:@"simulation"];
	if([panel runModal] == NSFileHandlingPanelOKButton){
		[[Node allNodes] removeAllObjects];
		
		[NSKeyedUnarchiver unarchiveObjectWithFile:[[panel URL] path]];
		
		[[self table] reloadData];
		[[self requirements] reloadData];
	}
	
}
-(IBAction)revertToSaved:(id)sender{
	
}

@end
