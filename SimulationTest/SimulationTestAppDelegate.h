//
//  SimulationTestAppDelegate.h
//  SimulationTest
//
//  Created by Daniel Barney on 7/27/10.
//  Copyright 2010 student. All rights reserved.
//

#import <Cocoa/Cocoa.h>
#import <Threadable/Threadable.h>

@interface SimulationTestAppDelegate : NSObject <NSApplicationDelegate,EngineDelegate> {
    NSWindow *window;
	IBOutlet NSTextField *results;
	NSString *startStop;
	Call* running;
}

@property (assign) IBOutlet NSWindow *window;

-(IBAction)start:(id)sender;
-(IBAction)pauseContinur:(id)sender;


@end
