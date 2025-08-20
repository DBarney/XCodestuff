//
//  Planet.h
//  Defence
//
//  Created by Daniel on 11/24/08.
//  Copyright 2008 BYU-I. All rights reserved.
//

#import <UIKit/UIKit.h>


@interface Planet : NSObject {

	double radius;
	UIImage *thePlanet;
	double OrbitTime;
	double timeOffset;
	
}

- (id)initWithImage:(UIImage*) image AndAtPoint:(CGPoint) aPoint andOrbitTime:(int)orbitInHours;
-(CGPoint)getLocationWIthTime:(int)hours;
-(void) showSpacePortScreen;
@property (nonatomic,retain) UIImage *thePlanet;
@end
