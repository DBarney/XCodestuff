//
//  ShipLayer.h
//  ShipExample
//
//  Created by Daniel on 8/15/09.
//  Copyright 2009 BYU-I. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <QuartzCore/QuartzCore.h>

enum status {
	alive = 0,
	disabled
};

@interface ShipLayer : CALayer {

	enum status *ShipStatus;
	
}

@end
