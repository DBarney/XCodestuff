//
//  operationTest.h
//  Idea Test
//
//  Created by Daniel on 7/23/09.
//  Copyright 2009 BYU-I. All rights reserved.
//

#import <Cocoa/Cocoa.h>
#import "TestNumber.h"


@interface operationTest : NSOperation {
	BOOL cancelled;
	BOOL hasFinished;
	BOOL isRunning;
	
	TestNumber *theNumber;
}
@property (nonatomic, retain) TestNumber *theNumber;

@end
