//
//  PointerHolder.h
//  Idea Test
//
//  Created by Daniel on 7/30/09.
//  Copyright 2009 BYU-I. All rights reserved.
//

#import <Cocoa/Cocoa.h>

@interface PointerHolder : NSObject {

	NSObject *base;
}

+(void)pushUnusedObject:(id)usedValue;
+(id)popOffUnusedObject;

-(void)setBase:(NSObject *) newValue;
-(NSObject *) base;

+(id)getPooledVariable;


@end
