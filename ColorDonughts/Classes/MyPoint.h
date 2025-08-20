//
//  Point.h
//  Defence
//
//  Created by Daniel on 11/13/08.
//  Copyright 2008 BYU-I. All rights reserved.
//

#import <UIKit/UIKit.h>


@interface MyPoint : NSObject {
	
	CGPoint thePoint;
	float theTime;
	
}

-(id)makePointAtX:(float)x andY:(float)y Duration:(float)theDuration;
-(float)getDuration;
-(CGPoint)getPoint;
@end
