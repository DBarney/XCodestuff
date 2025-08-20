//
//  LinkedArray.m
//  LinkedArray
//
//  Created by Daniel Barney on 3/20/11.
//  Copyright 2011 student. All rights reserved.
//

#import "LinkedArray.h"

void errorMessage(cl_int err);

struct Node64 {
    
    //time is the time stamp of the event
    cl_long time;
    //the pointer to the NSIncovation that is scheduled.
    cl_long pointer;
    
    //this is the next in the linked list
    cl_int next;
};

/*
 this structure will be used to allow each and every core on the device to have an individual list that it can insert into.
 */
struct List {
    
    //location will be the next node that has never been touched.
    cl_int new_node;
    
    //a linked list that contains all the nodes that we have used before, but that are currently unused
    cl_int unused;
    
    // linked list to store events that are still scheduled.
    cl_int head;
    cl_int tail;
};


@implementation LinkedArray

- (id)init
{
    self = [super init];
    if (self) {
		NSData *programSource = [[NSData dataWithContentsOfFile:[[NSBundle mainBundle] pathForResource:@"LinkedArray" ofType:@""]] retain];
		
		/*
		 information about the CL Device we are going to use.
		 */
        errorMessage(clGetPlatformIDs(1, &platform, &platforms_aval));
		errorMessage(clGetDeviceIDs(platform, CL_DEVICE_TYPE_CPU, 1, &device, NULL));
		context = clCreateContext(0, 1, &device, NULL, NULL, &error);
		errorMessage(error);
		queue = clCreateCommandQueue(context, device, 0, &error);
		errorMessage(error);
		error = clGetDeviceInfo(device, CL_DEVICE_MAX_WORK_GROUP_SIZE, sizeof(size_t), &max_work_group_size, &result);
		errorMessage(error);
		error = clGetDeviceInfo(device, CL_DEVICE_MAX_MEM_ALLOC_SIZE, sizeof(cl_ulong), &max_mem_size, &result);
		errorMessage(error);
		
		/*
		 building the program to run on the CL devices.
		 */
		cl_program program;
		const char * bytes = [programSource bytes];
		program = clCreateProgramWithSource(context, 1,(const char **) &bytes, NULL, &error);
		
		clBuildProgram(program, 1, &device, 0, 0, 0);
		
		char* build_log;
		size_t log_size = -2;
		// First call to know the proper size
		clGetProgramBuildInfo(program, device, CL_PROGRAM_BUILD_LOG, 0, NULL, &log_size);
		if(log_size > 1){
			
			build_log = malloc(sizeof(char)*log_size+1);
			// Second call to get the log
			clGetProgramBuildInfo(program, device, CL_PROGRAM_BUILD_LOG, log_size, build_log, NULL);
			build_log[log_size] = '\0';
			NSLog(@"log : %s",build_log);
			free(build_log);
			exit(1);
		}
		
		[programSource release];
		
		/*
		 creating the Kernels that we are going to run on the OpenCL Device
		 */
		kernel_insert_events = clCreateKernel(program, "testing", &error);
		errorMessage(error);
		kernel_remove_events = clCreateKernel(program, "prepareEventsForRemoval", &error);
		errorMessage(error);
		
		
		local_ws = max_work_group_size==1?1:512;
		global_ws = 1024;
		FEL_count = local_ws*2;
		
		/*
		 setting up all the memory that we need
		 */
		FEL = malloc(sizeof(struct List) * FEL_count);
		locks = malloc(sizeof(cl_int) * FEL_count);
		block_size = 2048;
		for(int i = 0; i < FEL_count; i++){
			FEL[i].head=-1;
			FEL[i].tail=-1;
			FEL[i].unused=-1;
			FEL[i].new_node=((int)block_size)*i;
			locks[i] = 0;
		}
		

		
		cl_FEL = clCreateBuffer(context, CL_MEM_READ_WRITE | CL_MEM_USE_HOST_PTR, sizeof(struct List) * FEL_count, FEL, &error);
		errorMessage(error);
		cl_Locks = clCreateBuffer(context, CL_MEM_READ_WRITE | CL_MEM_USE_HOST_PTR, sizeof(cl_int) * FEL_count, locks, &error);
		errorMessage(error);
		
		currentTime = 0;
		timeRange = 9999;
		
		cl_CurrentTime = clCreateBuffer(context, CL_MEM_READ_WRITE | CL_MEM_USE_HOST_PTR, sizeof(cl_long), &currentTime, &error);
		errorMessage(error);
		cl_RemoveCount = clCreateBuffer(context, CL_MEM_READ_WRITE, sizeof(cl_int),NULL, &error);
		errorMessage(error);
		
		bufferSize = global_ws;
		bufferLocation = 0;
		block_size = block_size*FEL_count;
		
		eventBuffer = malloc(sizeof(cl_long)*bufferSize);
		timeBuffer = malloc(sizeof(cl_long)*bufferSize);
		out_Buffer = malloc(sizeof(cl_long)*bufferSize);
		
		cl_EventBuffer = clCreateBuffer(context, CL_MEM_READ_WRITE, sizeof(cl_long)*bufferSize, NULL, &error);
		errorMessage(error);
		cl_TimeBuffer = clCreateBuffer(context, CL_MEM_READ_WRITE, sizeof(cl_long)*bufferSize, NULL, &error);
		errorMessage(error);
		cl_NodeBlock = clCreateBuffer(context, CL_MEM_READ_WRITE, sizeof(struct Node64)*block_size, NULL, &error);
		errorMessage(error);
		nodeBlock = malloc(sizeof(struct Node64)*block_size);
		
		
		/*
		 setting up the arguments to the Kernels we have built.
		 */
		
		errorMessage(clSetKernelArg(kernel_insert_events, 0, sizeof(cl_mem),  &cl_FEL));
		errorMessage(clSetKernelArg(kernel_insert_events, 1, sizeof(cl_int),  &FEL_count));
		errorMessage(clSetKernelArg(kernel_insert_events, 2, sizeof(cl_mem),  &cl_EventBuffer));
		errorMessage(clSetKernelArg(kernel_insert_events, 3, sizeof(cl_mem),  &cl_TimeBuffer));
		errorMessage(clSetKernelArg(kernel_insert_events, 4, sizeof(cl_long), &bufferSize));
		errorMessage(clSetKernelArg(kernel_insert_events, 5, sizeof(cl_mem),  &cl_NodeBlock));
		errorMessage(clSetKernelArg(kernel_insert_events, 6, sizeof(cl_int),  &block_size));
		errorMessage(clSetKernelArg(kernel_insert_events, 7, sizeof(cl_mem),  &cl_Locks));
		
		
		
		errorMessage(clSetKernelArg(kernel_remove_events, 0, sizeof(cl_mem),  &cl_FEL));
		errorMessage(clSetKernelArg(kernel_remove_events, 1, sizeof(cl_int),  &FEL_count));
		errorMessage(clSetKernelArg(kernel_remove_events, 2, sizeof(cl_mem),  &cl_EventBuffer));
		errorMessage(clSetKernelArg(kernel_remove_events, 3, sizeof(cl_long), &bufferSize));
		errorMessage(clSetKernelArg(kernel_remove_events, 4, sizeof(cl_mem),  &cl_NodeBlock));
		errorMessage(clSetKernelArg(kernel_remove_events, 5, sizeof(cl_int),  &block_size));
		
		errorMessage(clSetKernelArg(kernel_remove_events, 6, sizeof(cl_long), &timeRange));
		errorMessage(clSetKernelArg(kernel_remove_events, 7, sizeof(cl_mem), &cl_CurrentTime));
		errorMessage(clSetKernelArg(kernel_remove_events, 8, sizeof(cl_mem), &cl_RemoveCount));

		
		inserting = NULL;
		removing = NULL;
		/*
		 freeing any memory.
		 */
		
    }
	
    return self;
}



-(void)scheduleEvent:(NSInvocation*) anEvent atFutureTime:(long)time{
	
	//gcc thread safe function
	long location = __sync_fetch_and_add(&bufferLocation,1);
	
	if(location > bufferSize){
		
		//we have used all of them up, so we need to reset this.
		bufferLocation = bufferSize;
		
		[self sendOffEvents];
		
		bufferSize += 1024;
		location = 0;
		
		errorMessage(clSetKernelArg(kernel_insert_events, 4, sizeof(cl_long), &bufferSize));
		errorMessage(clSetKernelArg(kernel_remove_events, 3, sizeof(cl_long), &bufferSize));
		
		eventBuffer = malloc(sizeof(cl_long)*bufferSize);
		timeBuffer = malloc(sizeof(cl_long)*bufferSize);
		out_Buffer = malloc(sizeof(cl_long)*bufferSize);
		
		cl_EventBuffer = clCreateBuffer(context, CL_MEM_READ_WRITE, sizeof(cl_long)*bufferSize, NULL, &error);
		errorMessage(error);
		cl_TimeBuffer = clCreateBuffer(context, CL_MEM_READ_WRITE, sizeof(cl_long)*bufferSize, NULL, &error);
		errorMessage(error);
		
		errorMessage(clSetKernelArg(kernel_insert_events, 2, sizeof(cl_mem),  &cl_EventBuffer));
		errorMessage(clSetKernelArg(kernel_insert_events, 3, sizeof(cl_mem),  &cl_TimeBuffer));
		errorMessage(clSetKernelArg(kernel_remove_events, 2, sizeof(cl_mem),  &cl_EventBuffer));
		
	}
	
	eventBuffer[location] = (long)anEvent;
	timeBuffer[location] = time;
	
	
	
	
}

-(void) displayFEL{
	cl_event events[2];
	events[0] = inserting;
	events[1] = removing;
	if(inserting != NULL && removing != NULL){
		errorMessage(clEnqueueReadBuffer(queue, cl_FEL, CL_TRUE, 0, sizeof(struct List) * FEL_count, FEL, 2, events, NULL));
		errorMessage(clEnqueueReadBuffer(queue, cl_NodeBlock, CL_TRUE, 0, sizeof(struct Node64)*block_size, nodeBlock, 2, events, NULL));
	}else{
		events[0] = (inserting!=NULL)?inserting:removing;
		errorMessage(clEnqueueReadBuffer(queue, cl_FEL, CL_TRUE, 0, sizeof(struct List) * FEL_count, FEL, 1, events, NULL));
		errorMessage(clEnqueueReadBuffer(queue, cl_NodeBlock, CL_TRUE, 0, sizeof(struct Node64)*block_size, nodeBlock, 1, events, NULL));
	}
	
	
	for(int i = 0; i < FEL_count; i++){
		struct List aFEL = FEL[i];
		NSLog(@"FEL new:%i unused:%i head:%i tail:%i",aFEL.new_node,aFEL.unused,aFEL.head,aFEL.tail);
		int location = aFEL.head;
		int count = 0;
		while (location != -1) {
			count++;
			struct Node64 aNode = nodeBlock[location];
			NSLog(@"Node : %i to %i at %llu for %@",location,aNode.next,aNode.time,aNode.pointer);
			location = aNode.next;
		}
		
	}
	
}

-(void)sendOffEvents{
	/*
	 now we send the events off to the OpenCL devices.
	 */
	long currentSize = bufferLocation;
	cl_event events[2];
	
	errorMessage(clEnqueueWriteBuffer(queue, cl_EventBuffer, CL_TRUE, 0, sizeof(cl_long)*currentSize, eventBuffer, 0, NULL, &events[0]));
	errorMessage(clEnqueueWriteBuffer(queue, cl_TimeBuffer, CL_TRUE, 0, sizeof(cl_long)*currentSize, timeBuffer, 0, NULL, &events[1]));
	
	errorMessage(clSetKernelArg(kernel_insert_events, 4, sizeof(cl_long), &currentSize));
	
	errorMessage(clEnqueueNDRangeKernel(queue, kernel_insert_events, 1, NULL, &global_ws, &local_ws, 2, &events[0], &inserting));
	bufferLocation = 0;
	clReleaseEvent(events[0]);
	clReleaseEvent(events[1]);
//	[self displayFEL];
}

-(int)returnTimeAndEvents:(cl_long **) allEvents andNumber:(int*)event_count{
	const size_t size = FEL_count;
	if(removing == NULL){
		errorMessage(clEnqueueNDRangeKernel(queue, kernel_remove_events, 1, NULL, &size, &local_ws, 0, NULL, &removing));
	}else{
		errorMessage(clEnqueueNDRangeKernel(queue, kernel_remove_events, 1, NULL, &size, &local_ws, 1, &inserting, &removing));
	}
	clReleaseEvent(inserting);
	/*
	 now we get all the events from the OpenCL devices.
	 */
	
    cl_int numberToRead = 0;
	cl_event events[2];
	/*
	 might want to make these asyncronous. could improve time.
	 */
    errorMessage(clEnqueueReadBuffer(queue, cl_RemoveCount, CL_TRUE, 0, sizeof(cl_int), &numberToRead, 1, &removing, &events[0]));
	
    errorMessage(clEnqueueReadBuffer(queue, cl_CurrentTime, CL_FALSE, 0, sizeof(cl_long), &currentTime, 1, &removing, &events[1]));
	
	if(numberToRead > bufferSize){
		numberToRead = bufferSize;
	}
    errorMessage(clEnqueueReadBuffer(queue, cl_EventBuffer, CL_TRUE, 0, numberToRead*sizeof(cl_long), out_Buffer, 2, &events[0], NULL)); 
	
	(*event_count) = numberToRead;
	(*allEvents) = out_Buffer;
	clReleaseEvent(removing);
	clReleaseEvent(events[0]);
	clReleaseEvent(events[1]);
	
	return currentTime;
}


- (void)dealloc
{
    [super dealloc];
}

@end




void errorMessage(cl_int err){
	NSString* value = @"UNKNOWN";
	static int count = 0;
	count++;
    switch (err) {
		case CL_SUCCESS:                            return;
            
		case CL_INVALID_PLATFORM:					value = @"CL_INVALID_PLATFORM"; break;
		case CL_INVALID_DEVICE_TYPE:				value = @"CL_INVALID_DEVICE_TYPE"; break;
		case CL_INVALID_VALUE:						value = @"CL_INVALID_VALUE"; break;
		case CL_DEVICE_NOT_FOUND:					value = @"CL_DEVICE_NOT_FOUND"; break;
			
		case CL_INVALID_KERNEL:						value = @"CL_INVALID_KERNEL"; break;
		case CL_INVALID_ARG_INDEX:					value = @"CL_INVALID_ARG_INDEX"; break;
		case CL_INVALID_ARG_VALUE:					value = @"CL_INVALID_ARG_VALUE"; break;
		case CL_INVALID_MEM_OBJECT:					value = @"CL_INVALID_MEM_OBJECT"; break;
		case CL_INVALID_SAMPLER:					value = @"CL_INVALID_SAMPLER"; break;
		case CL_INVALID_ARG_SIZE:					value = @"CL_INVALID_ARG_SIZE"; break;
			
		case CL_INVALID_PROGRAM_EXECUTABLE:			value = @"CL_INVALID_PROGRAM_EXECUTABLE"; break;
		case CL_INVALID_COMMAND_QUEUE:				value = @"CL_INVALID_COMMAND_QUEUE"; break;
		case CL_INVALID_CONTEXT:					value = @"CL_INVALID_CONTEXT"; break;
		case CL_INVALID_KERNEL_ARGS:				value = @"CL_INVALID_KERNEL_ARGS"; break;
		case CL_INVALID_WORK_DIMENSION:				value = @"CL_INVALID_WORK_DIMENSION"; break;
		case CL_INVALID_WORK_GROUP_SIZE:			value = @"CL_INVALID_WORK_GROUP_SIZE"; break;
		case CL_INVALID_WORK_ITEM_SIZE:				value = @"CL_INVALID_WORK_ITEM_SIZE"; break;
		case CL_INVALID_GLOBAL_OFFSET:				value = @"CL_INVALID_GLOBAL_OFFSET"; break;
		case CL_OUT_OF_RESOURCES:					value = @"CL_OUT_OF_RESOURCES"; break;
		case CL_MEM_OBJECT_ALLOCATION_FAILURE:		value = @"CL_MEM_OBJECT_ALLOCATION_FAILURE"; break;
		case CL_INVALID_EVENT_WAIT_LIST:			value = @"CL_INVALID_EVENT_WAIT_LIST"; break;
		case CL_OUT_OF_HOST_MEMORY:					value = @"CL_OUT_OF_HOST_MEMORY"; break;
			
		case CL_INVALID_DEVICE:                     value = @"CL_INVALID_DEVICE"; break;
			
		default:									value = @"UNKNOWN"; break;
	}
	NSLog(@"an Error has occured %@ on %i",value,count);
	exit(1);
}