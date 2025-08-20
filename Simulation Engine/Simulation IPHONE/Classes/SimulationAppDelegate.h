//
//  SimulationAppDelegate.h
//  Simulation
//
//  Created by Daniel on 12/12/09.
//  Copyright BYU-I 2009. All rights reserved.
//

#import <UIKit/UIKit.h>

@class SimulationViewController;

@interface SimulationAppDelegate : NSObject <UIApplicationDelegate> {
    UIWindow *window;
    SimulationViewController *viewController;
}

@property (nonatomic, retain) IBOutlet UIWindow *window;
@property (nonatomic, retain) IBOutlet SimulationViewController *viewController;

@end

