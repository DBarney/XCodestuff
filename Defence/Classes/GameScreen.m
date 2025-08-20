//
//  GameScreen.m
//  Defence
//
//  Created by Daniel on 11/15/08.
//  Copyright 2008 BYU-I. All rights reserved.
//

#import "GameScreen.h"


@implementation GameScreen

@synthesize spawner;

- (id)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        // Initialization code
		
    }
    return self;
}

/*
- (void)touchesBegan:(NSSet *)touches withEvent:(UIEvent *)event{
	//MESSAGE(@"the screen was touched!");
	NSMutableArray *enemyGroup = [spawner getEnemies];
	NSEnumerator *enumerator = [touches objectEnumerator];
	UITouch *aTouch;
	while ((aTouch = [enumerator nextObject])) {
		for(int i=0;i<[enemyGroup count];i++){
			EnemyRandomDirection *enem = [enemyGroup objectAtIndex:i];
			if([enem containsPoint:[aTouch locationInView:self]]){
				return;
			}
		}
	}

}
*/
- (void)drawRect:(CGRect)rect {
    // Drawing code
}


- (void)dealloc {
    [super dealloc];
}


@end
