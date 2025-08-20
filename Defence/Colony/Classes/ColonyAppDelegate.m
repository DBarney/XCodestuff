//
//  ColonyAppDelegate.m
//  Colony
//
//  Created by Daniel on 12/29/08.
//  Copyright BYU-I 2008. All rights reserved.
//

#import "ColonyAppDelegate.h"

@implementation ColonyAppDelegate

@synthesize window;


- (void)applicationDidFinishLaunching:(UIApplication *)application {    

    // Override point for customization after application launch
	
	aBoard =[[Board alloc] initWithFrame:window.frame];
	
	[aBoard setBackgroundColor:[UIColor greenColor]];
	
	[window addSubview:aBoard];
	
    [window makeKeyAndVisible];
}


- (void)dealloc {
    [window release];
    [super dealloc];
}


@end
