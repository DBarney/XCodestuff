//
//  SplitList.m
//  Simulation
//
//  Created by Daniel Barney on 3/12/10.
//  Copyright 2010 Apple Inc. All rights reserved.
//

#import "SplitList.h"


/*
 this structure holds all of the events in a structure in memory.
 */

struct SLNode {
	NSInvocation* event;
	struct SLNode* next;
	Event type;
	//this can be a boolean or the number of loops left to do.
	NSNumber* count;
	//this is the time it was scheduled at
	long long callTime;
	//this is how far into the future it should be scheduled again.
	long long increment;
};


struct SplitList {
	struct SLNode **futureEvents;
	struct SLNode **listTails;
	NSString **insertionLocks;
	
	BOOL *canInsert;
	BOOL *canRemove;
	
	int currentTime;
	int arrayCount;
};

long long getTime(struct SLNode* node){
	return node->callTime;
}

void invokeAndAdvance(struct SplitList* aList,struct SLNode **node){
	struct SLNode *theNode = (*node);
	NSInvocation *event = theNode->event;
	[event invoke];
	//if it is a conditional we check the condition, if it is an counted, we check the count.
	//this code is still untested
	if(		(theNode->type == eventCondition	&& [theNode->count boolValue]) 
	   ||	(theNode->type == eventCount		&& [theNode->count intValue] > 0)){
		
		//we cannot reuse the node struct because it is inuse in another list, so we use a different one.
		struct SLNode* newNode = cachePop(&unused);
		newNode->increment = theNode->increment;
		newNode->callTime = theNode->callTime + theNode->increment;
		NSNumber* count = NULL;
		if(theNode->type == eventCondition){
			count = theNode->count;
		}else{
			count = [NSNumber numberWithInt:[theNode->count intValue] -1];
		}
		newNode->count = count;
		newNode->event = theNode->event;
		newNode->type = theNode->type;
		SLInsert(aList, newNode);
	}else if(theNode->type != eventCaheable){
		[event release];
		theNode->event = NULL;
	}
	(*node) = theNode->next;
}

void SLNodeSetData(struct SLNode *node,NSInvocation* event,Event type, NSNumber* count,long long callTime){
	node->event = event;
	node->type = type;
	node->count = count;
	node->callTime = callTime;
}

struct SLNode* cachePop(struct SLNode **stack){
	struct SLNode* popped;
	
	@synchronized(@"chache"){
		popped = *stack;
		if(popped != NULL){
			*stack = (*stack)->next;
		}	
	}
	
	if(popped == NULL){
		popped = malloc(sizeof(struct SLNode));
	}
	return popped;
}


void pushHeadAndTail(struct SLNode **stack,struct SLNode* head, struct SLNode *tail){
	@synchronized(@"chache"){
		tail->next = *stack;
		*stack = head;
	}
}

void cachePush(struct SLNode **stack,struct SLNode *head){
	@synchronized(@"chache"){
		head->next = *stack;
		*stack = head;
	}
}


int SLGetArrayCount(struct SplitList* aList){
	if(aList != nil){
		return aList->arrayCount;
	}
	return -1;
}

int SLGetTime(struct SplitList* aList){
	if(aList != nil){
		return aList->currentTime;
	}
	return -1;
}

void SLSetUp(struct SplitList** aList,int number){
	
	struct SplitList* newList = malloc(sizeof(struct SplitList));
	
	newList->currentTime = -1;
	newList->arrayCount = number;
	newList->futureEvents = malloc(sizeof(struct SLNode*)*number);
	newList->listTails = malloc(sizeof(struct SLNode*)*number);
	newList->canInsert = malloc(sizeof(BOOL)*number);
	newList->canRemove = malloc(sizeof(BOOL)*number);
	newList->insertionLocks = malloc(sizeof(NSString*)*number);
	
	for(int i =0; i < number; i++){
		newList->futureEvents[i] = nil;
		newList->listTails[i] = nil;
		newList->canInsert[i] = YES;
		newList->canRemove[i] = NO;
		
		newList->insertionLocks[i] = [NSString stringWithFormat:@"lock position : %i",i];
	}
	*aList = newList;
}


void BLOKING_SLInsert(struct SplitList* aList,struct SLNode *event){
	int position = rand()%aList->arrayCount;
	if (aList->futureEvents[position] == nil || aList->futureEvents[position]->callTime >= event->callTime) {
		event->next = aList->futureEvents[position];
		aList->futureEvents[position] = event;
	} else {
		struct SLNode* current = aList->futureEvents[position];
		struct SLNode* prev = nil;
		while (current->next != nil &&  event->callTime > current->next->callTime) {
			prev = current;
			current = current->next;
		}
		event->next = current->next; 
		current->next = event;
	}
}

void SLInsert(struct SplitList* aList,struct SLNode *event){
	
	int position = rand()%aList->arrayCount;
	
	while (YES) {
		if(aList->canInsert[position]){
			@synchronized(aList->insertionLocks[position]){
				if(aList->canInsert[position]){
					aList->canInsert[position] = NO;
					break;
				}
			}
		}
		position = (position + 1) % aList->arrayCount;
	}
	
	if (aList->futureEvents[position] == nil || aList->futureEvents[position]->callTime >= event->callTime) {
		event->next = aList->futureEvents[position];
		aList->futureEvents[position] = event;
	} else {
		struct SLNode* current = aList->futureEvents[position];
		struct SLNode* prev = nil;
        
		while (current->next != nil &&  event->callTime > current->next->callTime) {
			prev = current;
			current = current->next;
		}
		event->next = current->next; 
		current->next = event;
	}
	aList->canInsert[position] = YES;
}

int SLFindNewTime(struct SplitList* aList){
	
	int tempTime = 0xeffffff;//largest integer? probly not..
	for(int i = 0; i < aList->arrayCount; i++){
		
		if(aList->futureEvents[i] != nil && tempTime > aList->futureEvents[i]->callTime){
			tempTime = aList->futureEvents[i]->callTime;
		}
		//stop threads from inserting into this future event list.
		aList->canInsert[i] = NO;
		
		//show that we need to check this future event list over again.
		aList->canRemove[i] = YES; 
	}
	if(tempTime <= aList->currentTime){
		NSLog(@"something is wrong %i %i",tempTime,aList->currentTime);
	}
	if(tempTime == 0xeffffff){
		return -1;
	}
	
	//and we set the new time.
	aList->currentTime = tempTime;
	return tempTime;
}

int SLAppendSomeEvents(struct SplitList* aList, struct SLNode ** head, struct SLNode ** tail, int position){
	int eventCount = 0;
	if(aList->canRemove[position]){
		BOOL needsChecking = NO;
		/*
		 a unique lock for each position allows multiple threads to be inside of here as long as they are not
		 checking the same position
		 */
		
		@synchronized(aList->insertionLocks[position]){
			needsChecking = aList->canRemove[position];
			aList->canRemove[position] = NO; 
		}//end sync
		
		if(needsChecking && aList->futureEvents[position] != nil && aList->futureEvents[position]->callTime == aList->currentTime){
			/*
			 now we pull the events that match the current time off of the stack.
			 */
			
			struct SLNode *temp = aList->futureEvents[position]->next;
			struct SLNode *prev = aList->futureEvents[position];
			eventCount++;
			
			//count how manny events we need to execute
			while (temp != nil && temp->callTime == aList->currentTime) {
				eventCount++;
				prev = temp;
				temp = temp->next;
			}
			
			prev->next = (*head);
			
			if((*head) == nil){
				(*tail) = prev;
			}
			
			(*head) = aList->futureEvents[position];
			aList->futureEvents[position] = temp;
			//allow threads to add to the future event list.
			aList->canInsert[position] = YES;
			
		}
	}//end if
	
	return eventCount;
}
