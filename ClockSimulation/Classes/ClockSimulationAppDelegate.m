//
//  ClockSimulationAppDelegate.m
//  ClockSimulation
//
//  Created by Daniel Barney on 8/5/10.
//  Copyright student 2010. All rights reserved.
//

#import "ClockSimulationAppDelegate.h"

@implementation ClockSimulationAppDelegate

@synthesize window;


#pragma mark -
#pragma mark Application lifecycle
#define ANGLE M_PI/30
#define perSecond 1

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {    
    
    // Override point for customization after application launch.
	
	mainEngine =[[Engine alloc] init];
	[mainEngine retain];
	[mainEngine setMode:Realtime];
	[mainEngine makeDefaultForCurrentThread];
	[mainEngine addDelegate:self];
	
	seconds = 0;
	
    [window makeKeyAndVisible];
	[arrow setFrame:CGRectMake(160 - arrow.frame.size.width/2, 240 - arrow.frame.size.height/2, arrow.frame.size.width, arrow.frame.size.height)];
	CGAffineTransform scale = CGAffineTransformMakeScale(.7, .7);
	[arrow setTransform:CGAffineTransformRotate(scale, M_PI+M_PI/2)];
	[[self scheduleEvent:perSecond] rotate:nil];
	
	scaleBy = 1.0;
	return YES;
}

-(IBAction)sliderUpdated:(id)sender{
	UISlider *theSlider = sender;
	scaleBy = [theSlider value];
	[[Engine defaultForThread] setRealtimeInterval:[theSlider value]];
}

-(void)rotate:(NSTimer *)timer{
	[self performSelectorOnMainThread:@selector(whatever) withObject:nil waitUntilDone:YES];
	
	//this should be inside of the simulation;
	[[self scheduleEvent:perSecond] rotate:nil];
}

-(void)whatever{
	seconds++;
	[time setText:[NSString stringWithFormat:@"%i:%i:%i",seconds/3600,seconds/60,seconds%60]];
	[arrow setTransform:CGAffineTransformRotate([arrow transform], ANGLE/perSecond)];
}

-(void)Engine:(Engine*)theEngine didChangeToState:(State) aState{
	switch (aState) {
		case Running:
			NSLog(@"running");
			break;
		case Paused:
			NSLog(@"paused");
			break;
		case NoEvents:
			NSLog(@"No More Events");
			break;
		case Stopped:
			NSLog(@"Stopped");
			break;
		case Waiting:
			NSLog(@"waiting");
			break;

		default:
			NSLog(@"other");
			break;
	}
}
-(void)reset{
	seconds = 0;
}

-(IBAction)buttonONE:(id)sender{
	Engine *current = [Engine defaultForThread];
	if([current state] == Running){
		//[[self scheduleEvent:perSecond] reset];
	}else if ([current state] == Standby) {
		[one setTitle:@"Reset" forState:UIControlStateNormal];
		[mainEngine startSteppingEvery:scaleBy];
		[two setEnabled:YES];
	}
}

-(IBAction)buttonTWO:(id)sender{
	Engine *current = [Engine defaultForThread];
	if([current state] == Running){
		[two setTitle:@"Resume" forState:UIControlStateNormal];
		[mainEngine pause];
	}else if ([current state] == Pausing || [current state] == Paused) {
		[two setTitle:@"Pause" forState:UIControlStateNormal];
		[mainEngine resume];
	}
	[self Engine:NULL didChangeToState:[current state]];
}

- (void)applicationWillResignActive:(UIApplication *)application {
    /*
     Sent when the application is about to move from active to inactive state. This can occur for certain types of temporary interruptions (such as an incoming phone call or SMS message) or when the user quits the application and it begins the transition to the background state.
     Use this method to pause ongoing tasks, disable timers, and throttle down OpenGL ES frame rates. Games should use this method to pause the game.
     */
}


- (void)applicationDidEnterBackground:(UIApplication *)application {
    /*
     Use this method to release shared resources, save user data, invalidate timers, and store enough application state information to restore your application to its current state in case it is terminated later. 
     If your application supports background execution, called instead of applicationWillTerminate: when the user quits.
     */
}


- (void)applicationWillEnterForeground:(UIApplication *)application {
    /*
     Called as part of  transition from the background to the inactive state: here you can undo many of the changes made on entering the background.
     */
}


- (void)applicationDidBecomeActive:(UIApplication *)application {
    /*
     Restart any tasks that were paused (or not yet started) while the application was inactive. If the application was previously in the background, optionally refresh the user interface.
     */
}


- (void)applicationWillTerminate:(UIApplication *)application {
    /*
     Called when the application is about to terminate.
     See also applicationDidEnterBackground:.
     */
}


#pragma mark -
#pragma mark Memory management

- (void)applicationDidReceiveMemoryWarning:(UIApplication *)application {
    /*
     Free up as much memory as possible by purging cached data objects that can be recreated (or reloaded from disk) later.
     */
}


- (void)dealloc {
    [window release];
    [super dealloc];
}


@end
