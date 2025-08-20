//
//  CoverFloewAppDelegate.h
//  CoverFloew
//
//  Created by Daniel Barney on 2/7/11.
//  Copyright 2011 student. All rights reserved.
//

#import <UIKit/UIKit.h>

@class CoverFloewViewController;

@interface CoverFloewAppDelegate : NSObject <UIApplicationDelegate> {
    UIWindow *window;
    CoverFloewViewController *viewController;
}

@property (nonatomic, retain) IBOutlet UIWindow *window;
@property (nonatomic, retain) IBOutlet CoverFloewViewController *viewController;

@end

