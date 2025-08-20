//
//  EnemySpawner.h
//  Defence
//
//  Created by Daniel on 11/13/08.
//  Copyright 2008 BYU-I. All rights reserved.
//

#import "EnemyOnPath.h"
#import "EnemyRandomDirection.h"
#import <UIKit/UIKit.h>


@interface EnemySpawner : NSObject {
	UIView *TheScreen;

}

@property (nonatomic,retain) UIView *TheScreen;

-(NSMutableArray*) getEnemies;
-(id) initWithTimeInterval:(int)interval onview:(UIView*)gameScreen;
+(EnemyOnPath*) generatePathEnemy;
+(EnemyRandomDirection*) generateRandomDirectionalEnemy;

@end
