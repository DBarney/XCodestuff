//
//  LinkedArray.h
//  LinkedArray
//
//  Created by Daniel Barney on 3/20/11.
//  Copyright 2011 student. All rights reserved.
//

#import <Foundation/Foundation.h>
#include <OpenCL/OpenCL.h>

struct List;
struct Node64;
struct Event64;
struct Options;

@interface LinkedArray : NSObject {
@private
    struct Options *options;
    struct List *FEL;
    int FEL_count;
	cl_int *locks;
	
	struct Node64 *nodeBlock;
    
    cl_long *eventBuffer;
    cl_long *timeBuffer;
	cl_long *out_Buffer;
	
	long bufferSize;
	int bufferLocation;
	
	cl_kernel kernel_insert_events;
	cl_kernel kernel_remove_events;
	
	cl_mem cl_EventBuffer;
	cl_mem cl_TimeBuffer;
	cl_mem cl_NodeBlock;
	long block_size;
	
	cl_mem cl_FEL;
	cl_mem cl_Locks;
	cl_mem cl_CurrentTime;
	cl_mem cl_RemoveCount;
	cl_mem cl_Options;
	
	cl_long currentTime;
	cl_long timeRange;
	
	cl_int error;
	cl_platform_id platform;
	int unsigned platforms_aval;
	cl_context context;
	cl_command_queue queue;
	cl_device_id device;
	
	size_t max_work_group_size;
	size_t result;
	cl_ulong max_mem_size;
	
	size_t local_ws;
	size_t global_ws;
	
	
    cl_event inserting;
    cl_event removing;
	
}

-(void)scheduleEvent:(NSInvocation*) anEvent atFutureTime:(long)time;
-(void)sendOffEvents;
-(int)returnTimeAndEvents:(cl_long **) allEvents andNumber:(int*)event_count;

@end
