//
//  GameScreen.h
//  Defence
//
//  Created by Daniel on 11/15/08.
//  Copyright 2008 BYU-I. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "EnemySpawner.h"

@interface GameScreen : UIView {

	EnemySpawner *spawner;
}

@property (nonatomic, retain) EnemySpawner *spawner;

@end
