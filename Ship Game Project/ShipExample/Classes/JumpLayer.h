//
//  JumpLayer.h
//  SystemWithCoreData
//
//  Created by Daniel on 8/18/09.
//  Copyright 2009 BYU-I. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <QuartzCore/QuartzCore.h>
#import "Universe.h"

@interface JumpLayer : CALayer {
	Universe *theUniverse;
	
	BOOL hidden;

}

@property(nonatomic,retain) Universe *theUniverse;

//-(void) drawSystemMap:(System*)theSystem inContext:(CGContextRef )context boundedBy:(CGRect ) rect;

@end
