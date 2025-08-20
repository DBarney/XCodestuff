//
//  SplitList.h
//  Simulation
//
//  Created by Daniel Barney on 2/26/10.
//  Copyright 2010 Apple Inc. All rights reserved.
//

struct DBSplitList {
	
	//this is how manny linked lists we are using
	int listCount;
	
	
	/*
	 the following 4 members of the struct are how the Split List keeps track of events and allows multiple threads to access
	 the events at the same time.
	 */
	EventProxy **eventLists;
	BOOL *canInsert;
	BOOL *needsCheck;
	NSString **insertionLocks;
	
	/*
	 these members of the struct are for optimizing the Split List to use a optimal number of arrays.
	 */
	int eventCount;
	double averageInsertionDepth;
	double averageEventsPerSlice;
	
	
	/*
	 this value will tell anything accessing the SplitList how manny processors are optimal for high access speeds.
	 */
	int optimalProcessors;
	
	/*
	 we keep track of the time so that the engine does not have to worry about it.
	 */
	int currentTime;
	
	/*
	 this int keeps track of how manny arrays we have removed events from this time slice.
	 */
	int numberChecked;
};


void SLSetUp(struct DBSplitList* aList, int numLists);
void SLInsert(struct DBSplitList* aList, EventProxy* event);
int SLGetSomeCurrentEvents(struct DBSplitList* aList, EventProxy **head, EventProxy **tail, int *searchPosition);
int SLGetEarliestTimeSlice(struct DBSplitList* aList);

void SLOptimize(struct DBSplitList* aList);



void SLSetUp(struct DBSplitList* aList, int numLists){
	
	aList->listCount = numLists;
	
	aList->eventLists = malloc(sizeof(EventProxy*)*numLists);
	aList->canInsert = malloc(sizeof(BOOL)*numLists);
	aList->needsCheck = malloc(sizeof(BOOL)*numLists);
	aList->insertionLocks = malloc(sizeof(NSString*)*numLists);
	
	aList->eventCount = 0;
	aList->currentTime = 0;
	aList->numberChecked = 0;
	
	for(int i =0; i < numLists; i++){
		aList->eventLists[i] = nil;
		aList->canInsert[i] = YES;
		aList->needsCheck[i] = NO;
		
		aList->insertionLocks[i] = [NSString stringWithFormat:@"lock position : %i",i];
	}
}

int aquireUnusedList(struct DBSplitList* aList, BOOL *firstSet, int startingPosition){
	@synchronized(@"testing"){
		while (YES) {
			if(firstSet[startingPosition]){
				@synchronized(aList->insertionLocks[startingPosition]){
					if(firstSet[startingPosition]){
						firstSet[startingPosition] = NO;
						break;
					}
				}
			}
			startingPosition = (startingPosition + 1) % aList->listCount;
		}
	}
	return startingPosition;
}

void SLInsert(struct DBSplitList* aList, EventProxy* event){
	@synchronized(@"insertion check"){
		int position = aquireUnusedList(aList,aList->canInsert,rand()%aList->listCount);
		
		if (aList->eventLists[position] == nil || aList->eventLists[position]->callTime >= event->callTime) {
			
			event->next = aList->eventLists[position];
			aList->eventLists[position] = event;
			
		} else {
			
			EventProxy* current = aList->eventLists[position];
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
}

int SLGetSomeCurrentEvents(struct DBSplitList* aList, EventProxy **head, EventProxy **tail, int *searchPosition){
	int count = 0;//this counter hold how manny events we have pulled out.
	@synchronized(@"removal check"){
		//we want to make sure that we are not checking too manny arrays for events.
		@synchronized(@"make sure lock"){
			aList->numberChecked++;
			if(aList->numberChecked > aList->listCount){
				return -1; //negative one is a flag indicating that there are no more events.
			}
		}
		
		int posititon = aquireUnusedList(aList,aList->needsCheck,*searchPosition);
		*searchPosition = posititon;
		
		if (aList->eventLists[posititon] != nil) {
			EventProxy *temp = aList->eventLists[posititon]->next;
			EventProxy *prev = aList->eventLists[posititon];
			
			//count how manny events we need to execute
			while (temp != nil && temp->callTime == aList->currentTime) {
				count++;
				prev = temp;
				temp = temp->next;
			}
			
			prev->next = *head;
			
			if(prev->next == nil){
				*tail = prev;
			}
			
			*head = aList->eventLists[posititon];
			aList->eventLists[posititon] = temp;
		}
		//allow threads to add to the future event list.
		aList->canInsert[posititon] = YES;
	}
	return count;
}

int SLGetEarliestTimeSlice(struct DBSplitList* aList){
	int tempTime = 0x7fffffff;//largest positive integer.
	aList->numberChecked = 0;
	for(int i = 0; i < aList->listCount; i++){
		if(aList->eventLists[i] != nil && tempTime > aList->eventLists[i]->callTime){
			tempTime = aList->eventLists[i]->callTime;
		}
		//stop threads from inserting into this future event list.
		aList->canInsert[i] = NO;
		//show that we need to check this future event list once again.
		aList->needsCheck[i] = YES; 
	}
	if(tempTime <= aList->currentTime){
		NSLog(@"something is wrong %i %i",tempTime,aList->currentTime);
	}
	aList->currentTime = tempTime;
	return aList->currentTime;
}

void SLOptimize(struct DBSplitList* aList){
	
}
