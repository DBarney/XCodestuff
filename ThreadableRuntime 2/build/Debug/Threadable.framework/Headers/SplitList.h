//
//  SplitList.h
//  Simulation
//
//  Created by Daniel Barney on 3/12/10.
//  Copyright 2010 Apple Inc. All rights reserved.
//


/*
 this allows the engine to determine the type of the event being executed
 */

//IOS specific things
#ifdef IOS_DEVICE
#import <Foundation/Foundation.h>
#endif

typedef enum {
	eventSingle = 0,
	eventCount,
	eventCondition,
	eventCaheable
} Event;

struct SplitList;
struct SLNode;

struct SLNode *unused;

long long getTime(struct SLNode* node);
void invokeAndAdvance(struct SplitList* aList,struct SLNode **node);
struct SLNode* unusedStack();

void SLNodeSetData(struct SLNode *node,NSInvocation* event,Event type, NSNumber* count,long long callTime);
struct SLNode* cachePop(struct SLNode **stack);
void cachePush(struct SLNode **stack,struct SLNode *unused);
void pushHeadAndTail(struct SLNode **stack,struct SLNode* head, struct SLNode *tail);


int SLGetArrayCount(struct SplitList* aList);
int SLGetTime(struct SplitList* aList);

//this function allocates all of the memory needed for the Split List to function.
void SLSetUp(struct SplitList** aList,int number);

//this function allows any number of threads, as long as we have enough arrays, to insert into the Split list at any given time.
void SLInsert(struct SplitList* aList,struct SLNode *event);

//this allows any thread to insert into the future event list at any time
//ONLY CALL WHEN THE ENGINE IS NOT RUNNING OTHERWISE YOU CAN AND PROABALY WILL BREAK THE SIMULATION!!
void BLOKING_SLInsert(struct SplitList* aList,struct SLNode *event);

//this function will find the next lowest time on the Split List, store it internally and also return it to the caller.
int SLFindNewTime(struct SplitList* aList);

//this funciton allows any current evenys found to be added to the list that is passed in.
int SLAppendSomeEvents(struct SplitList* aList, struct SLNode ** head, struct SLNode ** tail, int position);

//this deallocates any memory and any objects that are stored
void SLDestroy(struct SplitList* aList);
