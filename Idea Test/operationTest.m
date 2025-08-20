//
//  operationTest.m
//  Idea Test
//
//  Created by Daniel on 7/23/09.
//  Copyright 2009 BYU-I. All rights reserved.
//

#import "operationTest.h"
#import "NSObject+ThreadSafe.h"

@implementation operationTest

@synthesize theNumber;
int count=0;

-(void) start{
	NSAutoreleasePool *aPool = [[NSAutoreleasePool alloc] init];
    [self willChangeValueForKey:@"isExecuting"];
	isRunning = YES;
    [self didChangeValueForKey:@"isExecuting"];
	cancelled = NO;
	hasFinished = NO;
	
	/*
	 this is the test that we are going to do on the thread.
	 */
	
	for(int theCount = 0; theCount < 10000; theCount++){
		NSString *previousValue = [theNumber one];
		MESSAGE(previousValue);
		BOOL passed = YES;
		int curCount = count++;
		NSString *newVal = [NSString stringWithFormat:@"This is number %i change",curCount];
//		[newVal retain]; 
		/*
		 fibinachi sequence.
		 */
		int first = 1;
		int second = 1;
		while(first<10000){
			first = first + second;
			second = first - second;
		}
		
		passed = [[theNumber one] isEqual:previousValue];

		[theNumber setOne:newVal];
		first = 1;
		second = 1;
		while(first<10000){
			first = first + second;
			second = first - second;
		}
		passed = passed && ([newVal isEqual:[theNumber one]]);
		
	   if(!passed){
			NSLog(@"THE TEST DID NOT PASS \ncur : '%@' \nprev : '%@' \nnew : '%@'",[theNumber one], previousValue, newVal);
		}
		[theNumber update];
		[theNumber refreshFromStore];
//		[aPool drain];
	}
	
	
    [self willChangeValueForKey:@"isFinished"];
	hasFinished = YES;
    [self didChangeValueForKey:@"isFinished"];
	[aPool release];
	
}

-(void)cancel{
	[self willChangeValueForKey:@"isCancelled"];
	cancelled = YES;
	[self didChangeValueForKey:@"isCancelled"];
}

- (BOOL)isCancelled{
	return cancelled;
}

- (BOOL)isExecuting{
	return isRunning;
}

- (BOOL)isFinished{
	return hasFinished;
}

- (BOOL)isConcurrent{
	return NO;
}

@end
