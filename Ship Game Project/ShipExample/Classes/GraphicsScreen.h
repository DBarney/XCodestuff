//
//  GraphicsScreen.h
//  ShipExample
//
//  Created by Daniel on 8/12/09.
//  Copyright 2009 BYU-I. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "System.h"


@interface GraphicsScreen : UIView {
	
	CALayer *theShip;
	CALayer *systemLayer;
	CALayer *jump;
	
	System *theSystem;
}

@property (nonatomic, retain)System *theSystem;

@end
