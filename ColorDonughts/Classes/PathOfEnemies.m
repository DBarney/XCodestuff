//
//  PathOfEnemies.m
//  Defence
//
//  Created by Daniel on 11/13/08.
//  Copyright 2008 BYU-I. All rights reserved.
//

#import "PathOfEnemies.h"
#import "MyPoint.h"


@implementation PathOfEnemies

@synthesize listOfPoints;


-(id) initWithPath:(NSMutableArray*) list{
	[self init];
	[self setListOfPoints:list];
	pathPosition=0;
	return self;
}

+(PathOfEnemies*)GenerateTestData{
	NSMutableArray *list = [[NSMutableArray alloc] initWithCapacity:4];
	[list addObject:[[MyPoint alloc] makePointAtX:16.0 andY:360.0 Duration:3.0]];
	[list addObject:[[MyPoint alloc] makePointAtX:250.0 andY:360.0 Duration:3.0]];
	[list addObject:[[MyPoint alloc] makePointAtX:250.0 andY:20.0 Duration:3.0]];
	[list addObject:[[MyPoint alloc] makePointAtX:17.0 andY:360.0 Duration:3.0]];
	[list addObject:[[MyPoint alloc] makePointAtX:50.0 andY:360.0 Duration:3.0]];
	[list addObject:[[MyPoint alloc] makePointAtX:200.0 andY:67.0 Duration:3.0]];
	[list addObject:[[MyPoint alloc] makePointAtX:300.0 andY:15.0 Duration:3.0]];
	[list addObject:[[MyPoint alloc] makePointAtX:107.0 andY:200.0 Duration:3.0]];
	
	return [[PathOfEnemies alloc] initWithPath:list];
}

-(bool)hasNextPoint{
	if(pathPosition < ([listOfPoints count]-1)){
		return YES;
	}
	return NO;
}
-(CGPoint)getNextPoint{
	
	MyPoint *thePoint = [listOfPoints objectAtIndex:pathPosition];
	MESSAGE(@"we are at %i in the array of %i points",pathPosition,[listOfPoints count]);
	CGPoint aPoint = [thePoint getPoint];
	MESSAGE(@"INSIDE: the point is : %f %f",aPoint.x,aPoint.y);
	pathPosition++;
	return aPoint;
}



@end
