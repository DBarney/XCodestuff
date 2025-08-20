//
//  EnemyShip.h
//  Defence
//
//  Created by Daniel on 11/24/08.
//  Copyright 2008 BYU-I. All rights reserved.
//

#import <UIKit/UIKit.h>


@interface EnemyShip : NSObject {

	CGPoint position;
	CGPoint endPosition;
	float deltaX;
	float deltaY;
	float speed;
	float acceleration;
	float turningRate;
	float angleOfRotation;
	
	bool hasArrived;
	
	UIImage *theShip;
	
}

@property (nonatomic,retain) UIImage *theShip;

- (id)initWithImage:(UIImage*) image AndAtPoint:(CGPoint) aPoint;
-(CGPoint)getLocation;
-(void) updateShipPosition;

@end
