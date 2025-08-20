//
//  SimulationAppDelegate.m
//  Simulation
//
//  Created by Daniel on 12/12/09.
//  Copyright BYU-I 2009. All rights reserved.
//

#import "SimulationAppDelegate.h"
#import "SimulationViewController.h"
#import "SimEngine.h"
#import "TestObject.h"

@interface EventProxy (Private)

-(void) newJob;
-(void) newClean;
-(void) newProducts;

@end


@implementation SimulationAppDelegate

@synthesize window;
@synthesize viewController;


- (void)applicationDidFinishLaunching:(UIApplication *)application { 
	TestObject *anObject = [[TestObject alloc] init];
	NSLog(@"starting");
	[SimEngine getSingleton].simulatedTime = [NSDate date];
	for (int i =0; i<100; i++) {
		[[anObject addTimeToNextCall:6*i*60] newJob];
	}
	[[anObject addTimeToNextCall:0] newProducts];
	NSLog(@"done");
	[[SimEngine getSingleton] start];
	
		
	[anObject release];
}


- (void)dealloc {
    [viewController release];
    [window release];
    [super dealloc];
}


@end
