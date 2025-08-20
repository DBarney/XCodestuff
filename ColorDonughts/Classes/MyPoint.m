//
//  Point.m
//  Defence
//
//  Created by Daniel on 11/13/08.
//  Copyright 2008 BYU-I. All rights reserved.
//

#import "MyPoint.h"


@implementation MyPoint


-(id)makePointAtX:(float)x andY:(float)y Duration:(float)theDuration{
	self = [self init];
	thePoint = CGPointMake(x,y);
	theTime = theDuration;
	return self;
	}

-(float)getDuration{
	return theTime;
}
-(CGPoint)getPoint{
	return thePoint;
}
@end
