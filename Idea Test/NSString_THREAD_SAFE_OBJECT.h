//
//  NSString_THREAD_SAFE_OBJECT.h
//  Idea Test
//
//  Created by Daniel on 8/11/09.
//  Copyright 2009 BYU-I. All rights reserved.
//

#import <Cocoa/Cocoa.h>


@interface NSCFString_THREAD_SAFE_OBJECT : NSString {}
-(void) setClass:(Class)aClass;
-(void) setChangeable:(id)somthing;
@end

@interface NSCFString_THREAD_SAFE_OBJECT_DATA : NSObject {}
@end
