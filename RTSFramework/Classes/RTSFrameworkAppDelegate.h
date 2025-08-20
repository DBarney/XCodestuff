//
//  RTSFrameworkAppDelegate.h
//  RTSFramework
//
//  Created by Daniel Barney on 2/8/11.
//  Copyright 2011 student. All rights reserved.
//

#import <UIKit/UIKit.h>

@class RTSFrameworkViewController;

@interface RTSFrameworkAppDelegate : NSObject <UIApplicationDelegate> {
    UIWindow *window;
    RTSFrameworkViewController *viewController;
}

@property (nonatomic, retain) IBOutlet UIWindow *window;
@property (nonatomic, retain) IBOutlet RTSFrameworkViewController *viewController;

@end

