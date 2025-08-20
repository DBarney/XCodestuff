//
//  ShipExampleAppDelegate.m
//  ShipExample
//
//  Created by Daniel on 8/12/09.
//  Copyright BYU-I 2009. All rights reserved.
//

#import "ShipExampleAppDelegate.h"
#import "GraphicsScreen.h"

@implementation ShipExampleAppDelegate

@synthesize window;


- (void)applicationDidFinishLaunching:(UIApplication *)application {    
	
	[[UIApplication sharedApplication] setStatusBarHidden:YES];
	window.frame = [[UIScreen mainScreen] applicationFrame];
    // Override point for customization after application launch
	[window addSubview:[[GraphicsScreen alloc] initWithFrame:window.frame]];
    [window makeKeyAndVisible];
	
}


- (void)dealloc {
    [window release];
    [super dealloc];
}


@end
