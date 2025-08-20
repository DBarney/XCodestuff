//
//  GenericNode.h
//  Simulation
//
//  Created by Daniel Barney on 1/20/10.
//  Copyright 2010 __MyCompanyName__. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "StructCategories.h"

@interface GenericFactory : NSObject {
	NSMutableDictionary *queues;
	NSMutableDictionary *sorters;
	NSMutableDictionary *accumulators;
	NSMutableDictionary *generators;
}

@property (nonatomic, retain) NSMutableDictionary *queues;
@property (nonatomic, retain) NSMutableDictionary *sorters;
@property (nonatomic, retain) NSMutableDictionary *accumulators;
@property (nonatomic, retain) NSMutableDictionary *generators;

-(void)newGeneration:(Generator *) aGenerator;
-(void)addToStepQueue:(StepQueue *)aQueue;
-(void)notifyAccumulator:(Accumulator *)anAccumulator;
-(void)resetAccumulator:(Accumulator *) anAccumulator;
-(void)sort:(Sorter *)aSorter;

@end
