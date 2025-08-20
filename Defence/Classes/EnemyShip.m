//
//  EnemyShip.m
//  Defence
//
//  Created by Daniel on 11/24/08.
//  Copyright 2008 BYU-I. All rights reserved.
//

#import "EnemyShip.h"
#import "StarSystem.h"


@implementation EnemyShip

@synthesize theShip;

- (id)initWithImage:(UIImage*) image AndAtPoint:(CGPoint) aPoint{
	self = [super init];
	theShip = image;
	position = CGPointMake(0.0,0.0);
	speed = 10;
	hasArrived = NO;
	return self;
	angleOfRotation=0;
}
-(CGPoint)getLocation{
	if(abs([StarSystem getPlayerPosition].x - position.x) < 10 && abs([StarSystem getPlayerPosition].y - position.y) < 10){
		//this is where to put the code for when it has arrived to where it is going.
	}else{
		[self updateShipPosition];	
	}
	return position;
}

-(void)setANewWaypoint{
	
}

-(void) updateShipPosition{
	
	double xSide = ([StarSystem getPlayerPosition].x - position.x);
	double ySide = ([StarSystem getPlayerPosition].y - position.y);
	double angle=0;
	if(xSide >0){
		xSide *= -1;
		angle = 3.1415 - atan( (-ySide/(xSide)));
	}else{
		angle = atan( (-ySide/(xSide)));
	}
	
	angleOfRotation = angle;
	deltaX = cos(angleOfRotation)*speed;
	deltaY = sin(angleOfRotation)*speed;
	position.x += -deltaX;
	position.y += deltaY;
	MESSAGE(@"new location = %f , %f",position.x,position.y);
	MESSAGE(@"end location = %f , %f",endPosition.x,endPosition.y);
}

- (void)dealloc {
    [super dealloc];
}


@end
