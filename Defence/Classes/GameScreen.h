//
//  GameScreen.h
//  Defence
//
//  Created by Daniel on 11/15/08.
//  Copyright 2008 BYU-I. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "SetEverythingUp.h"

@interface GameScreen : UIView {

	SetEverythingUp *spawner;
}

@property (nonatomic, retain) SetEverythingUp *spawner;

@end
