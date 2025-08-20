//
//  SystemWithCoreDataAppDelegate.m
//  SystemWithCoreData
//
//  Created by Daniel on 8/17/09.
//  Copyright BYU-I 2009. All rights reserved.
//

#import "SystemWithCoreDataAppDelegate.h"
#import "GraphicsScreen.h"
#import "StartMenu.h"
#import "UniverseModel.h"

@implementation SystemWithCoreDataAppDelegate

@synthesize window;


#pragma mark -
#pragma mark Application lifecycle

- (void)applicationDidFinishLaunching:(UIApplication *)application {    
    
    // Override point for customization after app launch    
	
	[[UIApplication sharedApplication] setStatusBarHidden:YES];
	window.frame = [[UIScreen mainScreen] applicationFrame];
    // Override point for customization after application launch
	UIView *view =[[[StartMenu alloc] init] view];
	view.frame = window.frame;
//	[window addSubview:[[GraphicsScreen alloc] initWithFrame:window.frame]];
	[window addSubview:view];
	[window makeKeyAndVisible];
}

/**
 applicationWillTerminate: saves changes in the application's managed object context before the application terminates.
 */
- (void)applicationWillTerminate:(UIApplication *)application {
//	[[UniverseModel instance] saveChanges];
}


#pragma mark -
#pragma mark Memory management

- (void)dealloc {
    [[UniverseModel instance] release];
	[window release];
	[super dealloc];
}


@end

