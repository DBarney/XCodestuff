//
//  DefenceAppDelegate.h
//  Defence
//
//  Created by Daniel on 11/10/08.
//  Copyright BYU-I 2008. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "GameScreen.h"

@interface DefenceAppDelegate : NSObject <UIApplicationDelegate> {
    UIWindow *window;
	UIImageView *fade;
	UIImageView *rotate;
	UIImageView *scale;
	UIImageView *translate;
}

@property (nonatomic, retain) IBOutlet UIWindow *window;
@property (nonatomic, retain) UIImageView *view;
@property (nonatomic, retain) UIImageView *rotate;
@property (nonatomic, retain) UIImageView *scale;
@property (nonatomic, retain) UIImageView *translate;

@end

