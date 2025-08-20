//
//  NSMutableDictionary_THREAD_SAFE_OBJECT.h
//  Idea Test
//
//  Created by Daniel on 8/11/09.
//  Copyright 2009 BYU-I. All rights reserved.
//

#import <Cocoa/Cocoa.h>
#import "NSMutableDictionary_THREAD_SAFE_OBJECT_DATA.h"


@interface NSMutableDictionary_THREAD_SAFE_OBJECT : NSMutableDictionary {
	NSMutableDictionary_THREAD_SAFE_OBJECT_DATA *removals;
	NSMutableDictionary_THREAD_SAFE_OBJECT_DATA *oldBase;
}

@end
