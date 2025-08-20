//
//  PlanetLayer.h
//  ShipExample
//
//  Created by Daniel on 8/15/09.
//  Copyright 2009 BYU-I. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <QuartzCore/QuartzCore.h>
#import "Planet.h"


@interface PlanetLayer : CALayer {
	int uniqueID;
	Planet *planetData;
}
-(id)initWithPlanetData:(Planet*)planet;
-(void) planetTouched;

@end
