//
//  ColonyAppDelegate.h
//  Colony
//
//  Created by Daniel on 12/29/08.
//  Copyright BYU-I 2008. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "Board.h"

@interface ColonyAppDelegate : NSObject <UIApplicationDelegate> {
    UIWindow *window;
	Board *aBoard;
}

@property (nonatomic, retain) IBOutlet UIWindow *window;

@end

