//
//  SimulationTestAppDelegate.m
//  SimulationTest
//
//  Created by Daniel Barney on 7/27/10.
//  Copyright 2010 student. All rights reserved.
//

#import "SimulationTestAppDelegate.h"

@implementation SimulationTestAppDelegate

@synthesize window;
- (void)applicationDidFinishLaunching:(NSNotification *)aNotification {
	
	// Insert code here to initialize your application
	Engine *firstEngine = [[Engine alloc] init];
	[firstEngine addDelegate:self];
	[firstEngine makeDefaultForCurrentThread];
	[[self cacheableCall:&running] repeat];
	for(int count = 0; count < 10; count++){	
		for(int i = 0; i <200; i++){
			[running schedule:count];
		}
	}
	[[results scheduleEvent:1] setStringValue:@"running"];
	[[results scheduleEvent:60*60*24/10] setStringValue:@"stopped"];
	[[firstEngine scheduleEvent:60*60*24/10] stop];
	[firstEngine start];
	[firstEngine setSignalEveryCycle:YES];
}


-(void)EngineLooped:(Engine*)theEngine{
	NSLog(@"cycle");
}

-(void)Engine:(Engine*)theEngine willChangeToState:(State) aState{
	if(aState == Finished){
		NSLog(@"Total Time Running: %@ Total Invocations: %@",[[theEngine runResults] objectForKey:@"Time Running"]
			  ,[[theEngine runResults] objectForKey:@"Total Invocations"]);
	}
}

/*
-(void)Engine:(Engine*)theEngine didChangeToState:(State) aState{
	NSLog(@"did change state");
}
*/
-(IBAction)start:(id)sender{
	[[Engine defaultForThread] start];
}

-(IBAction)pauseContinur:(id)sender{
	if([[Engine defaultForThread] state] != Running ){
		NSLog(@"resuming");
		[sender setTitle:@"Pause"];
		[results setStringValue:@"running"];
		[[Engine defaultForThread] resume];
	}else{
		NSLog(@"pausing");
		[sender setTitle:@"Resume"];
		[results setStringValue:@"Paused"];
		[[Engine defaultForThread] pause];
	}
}

-(void)repeat{
	[running schedule:10];
}

@end
