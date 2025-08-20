//
//  Enemy.h
//  Defence
//
//  Created by Daniel on 11/13/08.
//  Copyright 2008 BYU-I. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "PathOfEnemies.h"


@interface EnemyOnPath : UIImageView {

}

-(id)initAtPoint:(CGPoint) point WithPath:(PathOfEnemies*)thePath;
@end 
