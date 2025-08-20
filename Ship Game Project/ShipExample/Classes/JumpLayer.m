//
//  JumpLayer.m
//  SystemWithCoreData
//
//  Created by Daniel on 8/18/09.
//  Copyright 2009 BYU-I. All rights reserved.
//

#import "JumpLayer.h"
#import "System.h"

@interface JumpLayer (Private)
-(void)recursiveDrawSystem:(System *)aSystem drawInContext:(CGContextRef)context checkIn:(NSMutableArray*) check;
@end


@implementation JumpLayer

@synthesize theUniverse;

-(id)init{
	if(self = [super init]){
		hidden = NO;
		self.borderColor = [[UIColor redColor] CGColor];
		self.borderWidth = 2.0;
	}
	return self;
}

- (void)drawInContext:(CGContextRef)theContext{
	System *aSystem = [theUniverse.SystemsInUniverse anyObject];
	NSMutableArray *hasBeenChecked = [[NSMutableArray alloc] initWithCapacity:[theUniverse.SystemsInUniverse count]];
	[self recursiveDrawSystem:aSystem drawInContext:theContext checkIn:hasBeenChecked];
}

-(void)recursiveDrawSystem:(System *)aSystem drawInContext:(CGContextRef)context checkIn:(NSMutableArray*) check{
	[check addObject:aSystem];
	
	CGContextSetRGBStrokeColor(context, 1.0, 0, 0, 1.0);
	CGContextSetRGBFillColor(context, 1.0, 0, 0, 1.0);
	CGContextAddArc(context, [aSystem.locationX doubleValue], [aSystem.locationY doubleValue], 2, 0, 2*M_PI, 1);
	CGContextStrokePath(context);
	/*
	 drawing code
	 */
	
	NSEnumerator *objects = [[aSystem JumpRoutesToSystems] objectEnumerator];
	System *anotherSystem = nil;
	while (anotherSystem = [objects nextObject]) {
		if(![check containsObject:anotherSystem]){
			[self recursiveDrawSystem:anotherSystem drawInContext:context checkIn:check];
			CGContextSetRGBStrokeColor(context, 0.0, 0, 1.0, 1.0);
			CGContextSetRGBFillColor(context, 0, 0, 1.0, 1.0);
			const CGPoint points[2] = {	CGPointMake([aSystem.locationX doubleValue],[aSystem.locationY doubleValue]),
										CGPointMake([anotherSystem.locationX doubleValue],[anotherSystem.locationY doubleValue])};
			CGContextStrokeLineSegments(context, points, 2);
			CGContextStrokePath(context);
		}
	}
	
}


- (BOOL)containsPoint:(CGPoint)thePoint{
	MESSAGE(@"jump checking");
	CALayer *jump = [self presentationLayer];
	if(CGRectContainsPoint(jump.frame, thePoint)){
		if(hidden){
			hidden = NO;
			self.frame = CGRectMake(10, 60, 300, 300);
		}else{
			NSEnumerator *systems = [self.theUniverse.SystemsInUniverse objectEnumerator];
			System *aSystem = nil;
			BOOL passed = NO;
			while(aSystem = [systems nextObject]){
				
				double distance = sqrt(pow(thePoint.x-self.frame.origin.x-[aSystem.locationX doubleValue],2)+pow(thePoint.y-self.frame.origin.y-[aSystem.locationY doubleValue],2));
				MESSAGE(@"distance %f",distance);
				if( distance < 15){
					passed = YES;
					break;
				}
			}
			[systems allObjects];
			if(passed){
				MESSAGE(@"system has been touched %@",aSystem);
				[self.superlayer.delegate setTheSystem:aSystem];
			}else{
				hidden = YES;
				self.frame = CGRectMake(0, 0, 50, 50);
			}
		}
		return YES;
	}
	
	return NO;
}

@end
