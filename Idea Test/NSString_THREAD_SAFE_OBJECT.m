//
//  NSString_THREAD_SAFE_OBJECT.m
//  Idea Test
//
//  Created by Daniel on 8/11/09.
//  Copyright 2009 BYU-I. All rights reserved.
//

#import "NSString_THREAD_SAFE_OBJECT.h"


@implementation NSCFString_THREAD_SAFE_OBJECT

-(id)init{
	self = [super init];
	NSLog(@"string");
	return self;
}

-(void) setClass:(Class)aClass{}
-(void) setChangeable:(id)somthing{}

@end

@implementation NSCFString_THREAD_SAFE_OBJECT_DATA
+(id)alloc{return nil;}
+(id)new{return nil;}
@end