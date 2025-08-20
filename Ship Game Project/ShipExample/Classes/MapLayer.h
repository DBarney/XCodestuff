//
//  MapLayer.h
//  ShipExample
//
//  Created by Daniel on 8/15/09.
//  Copyright 2009 BYU-I. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <QuartzCore/QuartzCore.h>


@interface MapLayer : CALayer {
	
	id mapProvider;

}

@property (nonatomic, retain) id mapProvider;

@end
