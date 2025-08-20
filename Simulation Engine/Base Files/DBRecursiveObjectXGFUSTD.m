//
//  TestObject2.m
//  Simulation
//
//  Created by Daniel Barney on 2/4/10.
//  Copyright 2010 Apple Inc. All rights reserved.
//

#import "DBRecursiveObjectXGFUSTD.h"
#import "SimEngine.h"


@implementation DBRecursiveObjectXGFUSTD

-(id)init{
	if(self = [super init]){
		for(int count = 0; count < 10; count++){	
			for(int i = 0; i <200; i++){
				[[self getProxy:count] recursiveCall];
			}
		}
		[[[SimEngine getSingleton] getProxy:60*60*24/10] stop];
	}
	return self;
}

-(void)recursiveCall{
	[[self getProxy:10] recursiveCall];
}

+(NSMethodSignature *)instanceMethodSignatureForSelector:(SEL)aSelector{
	static NSMethodSignature* sig2 = [NSMethodSignature signatureWithObjCTypes:"@:"];
	static NSMethodSignature* sig = nil;
	if(sig == nil){
		sig = [[NSMethodSignature signatureWithObjCTypes:"@:"] retain];
	}
	return sig;
}

@end
