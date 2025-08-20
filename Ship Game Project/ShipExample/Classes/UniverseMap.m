//
//  UniverseMap.m
//  ShipExample
//
//  Created by Daniel on 8/15/09.
//  Copyright 2009 BYU-I. All rights reserved.
//

#import "UniverseMap.h"


@implementation UniverseMap

-(id)init{
	if(self = [super init]){
		isShown = NO;
		self.frame = CGRectMake(20, 20, 40, 40);
		self.backgroundColor = [[UIColor redColor] CGColor];
		self.contents = nil;
	}
	return self;
}

-(BOOL)containsPoint:(CGPoint) thePoint{
	CALayer *presentation = [self presentationLayer];
	if([super containsPoint:[presentation convertPoint:thePoint fromLayer:presentation.superlayer]]){
		if(isShown){
			MESSAGE(@"hiding");
			isShown = NO;
		}else{
			MESSAGE(@"showing");
			isShown = YES;
		}
		return YES;
	}
	return NO;
}

@end
