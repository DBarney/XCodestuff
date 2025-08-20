//
//  SplitList.m
//  Simulation
//
//  Created by Daniel Barney on 3/12/10.
//  Copyright 2010 Apple Inc. All rights reserved.
//

#import "SplitList.h"

struct SplitList {
	EventProxy **futureEvents;
	EventProxy **listTails;
	NSString **insertionLocks;
	
	BOOL *canInsert;
	BOOL *canRemove;
	
	int currentTime;
	int arrayCount;
};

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
	newList->futureEvents = malloc(sizeof(EventProxy*)*number);
	newList->listTails = malloc(sizeof(EventProxy*)*number);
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

void SLInsert(struct SplitList* aList,EventProxy *event){
	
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
		EventProxy* current = aList->futureEvents[position];
		EventProxy* prev = nil;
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
		MESSAGE(@"something is wrong %i %i",tempTime,aList->currentTime);
	}
	
	//and we set the new time.
	aList->currentTime = tempTime;
	return tempTime;
}

int SLAppendSomeEvents(struct SplitList* aList, EventProxy ** head, EventProxy ** tail, int position){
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
			
			EventProxy *temp = aList->futureEvents[position]->next;
			EventProxy *prev = aList->futureEvents[position];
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
