//
//  EnemySpawner.h
//  Defence
//
//  Created by Daniel on 11/13/08.
//  Copyright 2008 BYU-I. All rights reserved.
//
#import "RotatingPlayer.h"
#import "StarSystem.h"
#import <UIKit/UIKit.h>


@interface SetEverythingUp : NSObject <UIAccelerometerDelegate>{
	UIView *TheScreen;
	RotatingPlayer *aPlayer;
	StarSystem *aField;

}

@property (nonatomic,retain) StarSystem *aField;
@property (nonatomic,retain) UIView *TheScreen;
@property (nonatomic,retain) RotatingPlayer *aPlayer;

-(NSMutableArray*) getEnemies;
-(id) initWithTimeInterval:(int)interval onview:(UIView*)gameScreen;

@end
