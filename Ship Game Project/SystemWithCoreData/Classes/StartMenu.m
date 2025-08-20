//
//  StartMenu.m
//  SystemWithCoreData
//
//  Created by Daniel on 8/17/09.
//  Copyright 2009 BYU-I. All rights reserved.
//

#import "StartMenu.h"
#import "GraphicsScreen.h"
#import "Planet.h"
#import "PlanetLayer.h"

#import "UniverseModel.h"



@implementation StartMenu

/*
 // The designated initializer.  Override if you create the controller programmatically and want to perform customization that is not appropriate for viewDidLoad.
- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil {
    if (self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil]) {
        // Custom initialization
    }
    return self;
}
*/

/*
// Implement viewDidLoad to do additional setup after loading the view, typically from a nib.
- (void)viewDidLoad {
    [super viewDidLoad];
}
*/

/*
// Override to allow orientations other than the default portrait orientation.
- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation {
    // Return YES for supported orientations
    return (interfaceOrientation == UIInterfaceOrientationPortrait);
}
*/

-(IBAction)startGame:(id)sender{
	GraphicsScreen *screen = [[GraphicsScreen alloc] initWithFrame:self.view.frame];
	
	System *theSystem = [[UniverseModel instance] getSystemForID:[NSNumber numberWithInt:1]];
	MESSAGE(@"results %@",theSystem);
	[screen setTheSystem:theSystem];
	[screen setTheUniverse:[[UniverseModel instance] getCompleteMapForUniverseId:[NSNumber numberWithInt:1]]];
	self.view = screen;
}

- (void)didReceiveMemoryWarning {
	// Releases the view if it doesn't have a superview.
    [super didReceiveMemoryWarning];
	
	// Release any cached data, images, etc that aren't in use.
}

- (void)viewDidUnload {
	// Release any retained subviews of the main view.
	// e.g. self.myOutlet = nil;
}


- (void)dealloc {
    [super dealloc];
}


@end
