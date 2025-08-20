//
//  SplitList.h
//  Simulation
//
//  Created by Daniel Barney on 3/12/10.
//  Copyright 2010 Apple Inc. All rights reserved.
//

#import <Cocoa/Cocoa.h>


#import "EventProxy.h"

struct SplitList;

int SLGetArrayCount(struct SplitList* aList);
int SLGetTime(struct SplitList* aList);

//this function allocates all of the memory needed for the Split List to function.
void SLSetUp(struct SplitList** aList,int number);

//this function allows any number of threads, as long as we have enough arrays, to insert into the Split list at any given time.
void SLInsert(struct SplitList* aList,EventProxy *event);

//this function will find the next lowest time on the Split List, store it internally and also return it to the caller.
int SLFindNewTime(struct SplitList* aList);

//this funciton allows any current evenys found to be added to the list that is passed in.
int SLAppendSomeEvents(struct SplitList* aList, EventProxy ** head, EventProxy ** tail, int position);

//this deallocates any memory and any objects that are stored
void SLDestroy(struct SplitList* aList);