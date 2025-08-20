//
//  PathOfEnemies.h
//  Defence
//
//  Created by Daniel on 11/13/08.
//  Copyright 2008 BYU-I. All rights reserved.
//

#import <UIKit/UIKit.h>


@interface PathOfEnemies : NSObject {
	NSMutableArray *listOfPoints;
	int pathPosition;
}

@property (nonatomic, retain) NSMutableArray *listOfPoints;
-(bool)hasNextPoint;
-(CGPoint)getNextPoint;
+(PathOfEnemies*)GenerateTestData;

@end
