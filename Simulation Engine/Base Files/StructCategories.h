//
//  StructCategories.h
//  Simulation
//
//  Created by Daniel Barney on 1/20/10.
//  Copyright 2010 __MyCompanyName__. All rights reserved.
//

#import <Cocoa/Cocoa.h>

@class Sorter;
@class Accumulator;


@interface Generator : NSObject {
	
}

@property (nonatomic,retain)   Sorter *aSorter;
@property (nonatomic)   int timeTaken;
@property (nonatomic)   int numberGenerated;


@end

@interface StepQueue : NSObject {
}
@property (nonatomic,retain)   Accumulator *accumulator;
@property (nonatomic)   BOOL isEndPoint;
@property (nonatomic)   int timeTaken;
@property (nonatomic)   int queue;

@end

@interface Sorter : NSObject {	
}
@property (nonatomic,retain)   NSArray *nextQueues;
@property (nonatomic)   int timeTaken;
@property (nonatomic)   int queue;
@property (nonatomic)   BOOL isBusy;

@end

@interface Accumulator : NSObject {
	NSLock *theLock;
}
@property (nonatomic,retain)   Sorter *aSorter;
@property (nonatomic,retain)   NSArray *requirements;
@property (nonatomic)   int timeTaken;
@property (nonatomic)   BOOL isBusy;

-(BOOL)tryLock;
-(void)unlock;

@end

@interface Requirement : NSObject {
}
@property (nonatomic,retain)   StepQueue *queue;
@property (nonatomic)   int numberNeeded;

@end
