//
//  ShipLayer.h
//  ShipExample
//
//  Created by Daniel on 8/12/09.
//  Copyright 2009 BYU-I. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "ShipLayer.h"
#import "ShipUIAccelerometerDelegate.h"
#import "ButtonLayer.h"

@protocol XYUpdate

-(oneway void) updateX:(double)x Y:(double)y;

@end



@interface PlayableShipLayer : ShipLayer <AcceleromterTarget,ShipButtonProtocol>{
	
	CABasicAnimation *rotation;
	CABasicAnimation *move;
	CALayer *theButtons;
	
	BOOL shouldAcel;
	double acceleration;
	CGPoint xySpeed;
	double maxSpeed;
	
	id<XYUpdate> theScreen;
}

@property CGPoint xySpeed;

-(void)scheduleTargetForXYUpdate:(id<XYUpdate>)target;

+(id)instance;

@end
