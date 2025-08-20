//
//  ClockSimulationAppDelegate.h
//  ClockSimulation
//
//  Created by Daniel Barney on 8/5/10.
//  Copyright student 2010. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "Threadable.h"

@interface ClockSimulationAppDelegate : NSObject <UIApplicationDelegate,EngineDelegate> {
	Engine *mainEngine;
    UIWindow *window;
	IBOutlet UIImageView *arrow;
	IBOutlet UILabel *time;
	
	IBOutlet UIButton *one;
	IBOutlet UIButton *two;
	
	int seconds;
	double scaleBy;
	
}

@property (nonatomic, retain) IBOutlet UIWindow *window;
-(IBAction)buttonONE:(id)sender;
-(IBAction)buttonTWO:(id)sender;
-(void)rotate:(NSTimer *)timer;

-(IBAction)sliderUpdated:(id)sender;

@end

