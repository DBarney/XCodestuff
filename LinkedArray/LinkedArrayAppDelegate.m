//
//  LinkedArrayAppDelegate.m
//  LinkedArray
//
//  Created by Daniel Barney on 3/8/11.
//  Copyright 2011 student. All rights reserved.
//

#import "LinkedArrayAppDelegate.h"
#import "LinkedArray.h"

/*
 timing things
 */
#include <assert.h>
#include <CoreServices/CoreServices.h>
#include <mach/mach.h>
#include <mach/mach_time.h>
#include <unistd.h>

@implementation LinkedArrayAppDelegate

@synthesize window;



- (void)applicationDidFinishLaunching:(NSNotification *)aNotification {
	// Insert code here to initialize your application 
	
	LinkedArray *FEL = [[LinkedArray alloc] init];
	[FEL retain];
	NSInvocation *anInvocation = [NSInvocation invocationWithMethodSignature:[self methodSignatureForSelector:@selector(showLog:)]];
	[anInvocation setSelector:@selector(showLog:)];
	[anInvocation setTarget:self];
	[anInvocation retain];
	
	uint64_t        start;
    uint64_t        end;
    uint64_t        elapsed;
    uint64_t        elapsedNano;
    static mach_timebase_info_data_t    sTimebaseInfo;
	
	
    start = mach_absolute_time();
	int repeat = 0;
	int numberRemoved = 0;
	int numberPerCycle = 1024/2;
	
	dispatch_queue_t q_default;
	q_default = dispatch_get_global_queue(0, 0);
	
	for(; repeat*numberPerCycle < 8000000; repeat++){
		for(int i = 0; i < numberPerCycle; i++){
			[FEL scheduleEvent:anInvocation atFutureTime:i];
		}
		
		[FEL sendOffEvents];
		cl_long * allEvents;
		int count = 0;
		cl_long time = [FEL returnTimeAndEvents:&allEvents andNumber:&count];
		numberRemoved += count;
//		NSLog(@"found %i events",count);
//		NSLog(@"the time is %llu",time);
		if(count != numberPerCycle){
			NSLog(@"count is %i on cycle %i",count,repeat);
		}
		__block int wrong_count =0;
		dispatch_apply(count, q_default, ^(size_t i){
			if((id)(allEvents[i]) != anInvocation) wrong_count++;
			[(id)(allEvents[i]) invoke];
		});
		if(wrong_count > 0){
			NSLog(@"found %i events that were wrong",wrong_count);
		}
	}
	end = mach_absolute_time();
	
    // Calculate the duration.
	
    elapsed = end - start;
	
    // Convert to nanoseconds.
	
    // If this is the first time we've run, get the timebase.
    // We can use denom == 0 to indicate that sTimebaseInfo is 
    // uninitialised because it makes no sense to have a zero 
    // denominator is a fraction.
	
    if ( sTimebaseInfo.denom == 0 ) {
        (void) mach_timebase_info(&sTimebaseInfo);
    }
	
    // Do the maths. We hope that the multiplication doesn't 
    // overflow; the price you pay for working in fixed point.
	
    elapsedNano = elapsed * sTimebaseInfo.numer / sTimebaseInfo.denom;
	
	NSLog(@"test completed in %f seconds",elapsedNano/1000000000.0);
	NSLog(@"we scheduled %i in that time.",repeat*numberPerCycle);
	NSLog(@"we executed %i in that time.",numberRemoved);
	NSLog(@"that means in one second we can schedule %f",1/((elapsedNano/1000000000.0)/(repeat*numberPerCycle)));

	NSLog(@"finished");
	exit(0);
}

-(void)test{
	
    /*
    
    NSData *programSource = [[NSData dataWithContentsOfFile:[[NSBundle mainBundle] pathForResource:@"LinkedArray" ofType:@""]] retain];
	
	cl_int error = 0;   // Used to handle error codes
	cl_platform_id platform;
	int unsigned platforms_aval;
	cl_context context;
	cl_command_queue queue;
	cl_device_id device;
	
	// Platform
	error = clGetPlatformIDs(1, &platform, &platforms_aval);
	if (error != CL_SUCCESS) {
//		NSLog(@"Error getting platform id: %@",errorMessage(error));
		exit(error);
	}
	
	NSLog(@"found %i available",platforms_aval);
	
	
	// Device
	error = clGetDeviceIDs(platform, CL_DEVICE_TYPE_CPU, 1, &device, NULL);
	if (error != CL_SUCCESS) {
//		NSLog(@"Error getting device ids: %@",errorMessage(error));
		exit(error);
	}
	// Context
	context = clCreateContext(0, 1, &device, NULL, NULL, &error);
	if (error != CL_SUCCESS) {
//		NSLog(@"Error creating context: %@",errorMessage(error));
		exit(error);
	}
	// Command-queue
	queue = clCreateCommandQueue(context, device, 0, &error);
	if (error != CL_SUCCESS) {
//		NSLog(@"Error creating command queue: %@",errorMessage(error));
		exit(error);
	}	
    
    
	//get info
	
	size_t max_work_group_size;
    size_t result;
	error = clGetDeviceInfo(device, CL_DEVICE_MAX_WORK_GROUP_SIZE, sizeof(size_t), &max_work_group_size, &result);
    if (error != CL_SUCCESS) {
//		NSLog(@"something wrong with the workgroup: %@",errorMessage(error));
		exit(error);
	}
    
    
    
	NSLog(@"the max work group size is : %lu",max_work_group_size);
    
    cl_ulong max_mem_size;
	error = clGetDeviceInfo(device, CL_DEVICE_MAX_MEM_ALLOC_SIZE, sizeof(cl_ulong), &max_mem_size, &result);
    if (error != CL_SUCCESS) {
//		NSLog(@"something wrong with the memory size: %@",errorMessage(error));
		exit(error);
	}
    
    NSLog(@"memory available : %llu",max_mem_size);
    
    /*
     now we need to create and build the program so that we can use the kernels.
     */
    /*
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
    
    
	
    const int size = 1024;
    
    
	const size_t local_ws = max_work_group_size;	// Number of work-items per work-group
    
    const size_t array_count = 5;
	
	const size_t global_ws = size;
    
    
    long block_size = 2048;
    struct Event64 eventBuffer[size];
    
    /*
     in the future we are going to use these.
     */
	/*
    double timeBuffer[size]; 
    NSInvocation *invocationBuffer[size];
    
    struct Node64 node_result[block_size*array_count];
    
    for(int i = 0 ; i < block_size*array_count; i++){
        node_result[i].next = -999;
    }

    
    
    NSLog(@"buffer is %lu in size",sizeof(eventBuffer));
    NSLog(@"with this manny elements %i",size);
    
    
    cl_mem cl_event_buffer = clCreateBuffer(context, CL_MEM_READ_WRITE | CL_MEM_USE_HOST_PTR, sizeof(eventBuffer), &eventBuffer, &error);
    if(error != CL_SUCCESS){
//        NSLog(@"something did not work : %@",errorMessage(error));
    }
    
    cl_mem cl_node_blocks = clCreateBuffer(context, CL_MEM_READ_WRITE | CL_MEM_USE_HOST_PTR, sizeof(node_result), &node_result, &error);
    if(error != CL_SUCCESS){
//        NSLog(@"something did not work : %@",errorMessage(error));
    }
    
    NSInvocation *anInvocation = [NSInvocation invocationWithMethodSignature:[self methodSignatureForSelector:@selector(showLog:)]];
    
    for (int i = 0; i < size; i++) {
        eventBuffer[i].time = 
        (arc4random()%100);
        eventBuffer[i].pointer = (long)anInvocation;
    }
    
    struct List FEL[array_count];
    cl_int locks[array_count];
    
    for(int i = 0; i < array_count; i++){
        FEL[i].head=-1;
        FEL[i].tail=-1;
        FEL[i].unused=-1;
        FEL[i].new_node=((int)block_size)*i;
        NSLog(@"%i",FEL[i].new_node);
        locks[i] = 0;
    }
    
    cl_mem cl_FEL = clCreateBuffer(context, CL_MEM_READ_WRITE | CL_MEM_USE_HOST_PTR, sizeof(FEL), &FEL, &error);
    if(error != CL_SUCCESS){
//        NSLog(@"something did not work : %@",errorMessage(error));
    }
    cl_mem cl_locks = clCreateBuffer(context, CL_MEM_READ_WRITE | CL_MEM_USE_HOST_PTR, sizeof(locks), &locks, &error);
    if(error != CL_SUCCESS){
//        NSLog(@"something did not work : %@",errorMessage(error));
    }
    long time = 0;
    cl_mem cl_time = clCreateBuffer(context, CL_MEM_READ_WRITE , sizeof(cl_long), &time, &error);
    if(error != CL_SUCCESS){
//        NSLog(@"something did not work : %@",errorMessage(error));
    }
    
    
    
    cl_kernel kernel_insert_events = clCreateKernel(program, "testing", &error);
    
    error = clSetKernelArg(kernel_insert_events, 0, sizeof(cl_mem), &cl_FEL);
    if(error != CL_SUCCESS){
//        NSLog(@"something did not work : %@",errorMessage(error));
    }error = clSetKernelArg(kernel_insert_events, 1, sizeof(cl_int), &array_count);
    if(error != CL_SUCCESS){
//        NSLog(@"something did not work : %@",errorMessage(error));
    }error = clSetKernelArg(kernel_insert_events, 2, sizeof(cl_mem), &cl_event_buffer);
    if(error != CL_SUCCESS){
//        NSLog(@"something did not work : %@",errorMessage(error));
    }error = clSetKernelArg(kernel_insert_events, 3, sizeof(cl_int), &size);
    if(error != CL_SUCCESS){
//        NSLog(@"something did not work : %@",errorMessage(error));
    }error = clSetKernelArg(kernel_insert_events, 4, sizeof(cl_mem), &cl_node_blocks);
    if(error != CL_SUCCESS){
//        NSLog(@"something did not work : %@",errorMessage(error));
    }error = clSetKernelArg(kernel_insert_events, 5, sizeof(cl_int), &cl_FEL);
    if(error != CL_SUCCESS){
//        NSLog(@"something did not work : %@",errorMessage(error));
    }error = clSetKernelArg(kernel_insert_events, 6, sizeof(cl_mem), &cl_locks);
    if(error != CL_SUCCESS){
//        NSLog(@"something did not work : %@",errorMessage(error));
    }
    
    
    cl_event runProgram;
    
    error = clEnqueueNDRangeKernel(queue, kernel_insert_events, 1, NULL, &global_ws, &local_ws, 0, NULL, &runProgram);
    if(error != CL_SUCCESS){
//        NSLog(@"something did not work : %@",errorMessage(error));
    }
  /*  
    
    error = clEnqueueReadBuffer(queue, cl_FEL, CL_TRUE, 0, sizeof(FEL), &FEL, 1, &runProgram, NULL);    
    error = clEnqueueReadBuffer(queue, cl_node_blocks, CL_TRUE, 0, sizeof(node_result), &node_result, 1, &runProgram, NULL);    
    
    for(int j = 0; j < array_count; j++){
        NSLog(@"block %i",j);
        for (int i = 0; i < 6; i++) {
            NSLog(@"%ld %i %lld %@",i+j*block_size,node_result[i+j*block_size].next,node_result[i+j*block_size].time,node_result[i+j*block_size].pointer);
        }
    }
    
    for (int i = 0; i < array_count; i++) {
        NSLog(@"head :%i tail :%i unused Node : %i",FEL[i].head,FEL[i].tail,FEL[i].new_node);
        int temp = FEL[i].head;
        int count=0;
        while (temp == -1 && count < 6) {
            NSLog(@"%i %i %lld %@",temp,node_result[temp].next,node_result[temp].time,node_result[temp].pointer);
            temp = node_result[temp].next;
            count++;
        }
        
    }
    
    
    long time_range = 5;
    
    cl_kernel kernel_remove_events = clCreateKernel(program, "prepareEventsForRemoval", &error);
    
    error = clSetKernelArg(kernel_remove_events, 0, sizeof(cl_mem), &cl_FEL);
    if(error != CL_SUCCESS){
        NSLog(@"something did not work : %@",errorMessage(error));
    }error = clSetKernelArg(kernel_remove_events, 1, sizeof(cl_int), &array_count);
    if(error != CL_SUCCESS){
        NSLog(@"something did not work : %@",errorMessage(error));
    }error = clSetKernelArg(kernel_remove_events, 2, sizeof(cl_mem), &cl_event_buffer);
    if(error != CL_SUCCESS){
        NSLog(@"something did not work : %@",errorMessage(error));
    }error = clSetKernelArg(kernel_remove_events, 3, sizeof(cl_int), &size);
    if(error != CL_SUCCESS){
        NSLog(@"something did not work : %@",errorMessage(error));
    }error = clSetKernelArg(kernel_remove_events, 4, sizeof(cl_mem), &cl_node_blocks);
    if(error != CL_SUCCESS){
        NSLog(@"something did not work : %@",errorMessage(error));
    }error = clSetKernelArg(kernel_remove_events, 5, sizeof(cl_int), &cl_FEL);
    if(error != CL_SUCCESS){
        NSLog(@"something did not work : %@",errorMessage(error));
    }error = clSetKernelArg(kernel_remove_events, 6, sizeof(cl_mem), &cl_locks);
    if(error != CL_SUCCESS){
        NSLog(@"something did not work : %@",errorMessage(error));
    }error = clSetKernelArg(kernel_remove_events, 7, sizeof(cl_long), &time_range);
    if(error != CL_SUCCESS){
        NSLog(@"something did not work : %@",errorMessage(error));
    }error = clSetKernelArg(kernel_remove_events, 8, sizeof(cl_mem), &cl_time);
    if(error != CL_SUCCESS){
        NSLog(@"something did not work : %@",errorMessage(error));
    }
    
    error = clEnqueueNDRangeKernel(queue, kernel_remove_events, 1, NULL, &array_count, &local_ws, 0, NULL, &runProgram);
    if(error != CL_SUCCESS){
        NSLog(@"something did not work : %@",errorMessage(error));
    }
    
    int numberToRead;
    error = clEnqueueReadBuffer(queue, cl_locks, CL_TRUE, 0, sizeof(cl_int), &numberToRead, 1, &runProgram, NULL);
    if(error != CL_SUCCESS){
        NSLog(@"something did not work : %@",errorMessage(error));
    }
    
    NSLog(@"number of events to read in: %i",numberToRead);
    
    error = clEnqueueReadBuffer(queue, cl_event_buffer, CL_TRUE, 0, numberToRead*sizeof(struct Event64), &eventBuffer, 1, &runProgram, NULL); 
    if(error != CL_SUCCESS){
        NSLog(@"something did not work : %@",errorMessage(error));
    }
    for (int i = 0; i < numberToRead; i++) {
        NSLog(@"result %lld %@",eventBuffer[i].time,eventBuffer[i].pointer);
    }
    
    /*
    struct Node64 nodeBlock[block_size];
    
    for (int i = 0; i < block_size; i++) {
        nodeBlock[i].time = 999;
    }
    cl_mem block;
    for (int i = 0; i < local_ws; i++){
        NSLog(@"creating buffer of size %lu",sizeof(nodeBlock));
        block = clCreateBuffer(context, CL_MEM_READ_WRITE | CL_MEM_USE_HOST_PTR, sizeof(nodeBlock), &nodeBlock, &error);
        FEL[i].head=0;
        FEL[i].tail=0;
        FEL[i].numberLeft=block_size;
        FEL[i].untouched=block;
        FEL[i].unused=0;
    }
    
    cl_mem cl_eventBuffer;
    cl_mem cl_FEL;
    
    cl_eventBuffer = clCreateBuffer(context, CL_MEM_COPY_HOST_PTR, sizeof(eventBuffer), &eventBuffer, &error);
    
    if(error != CL_SUCCESS){
        NSLog(@"something did not work : %@",errorMessage(error));
    }
    cl_FEL = clCreateBuffer(context, CL_MEM_COPY_HOST_PTR, sizeof(FEL), &FEL, &error);
    
    if(error != CL_SUCCESS){
        NSLog(@"something did not work : %@",errorMessage(error));
    }
    
    
    
    cl_kernel kernel_insert_events = clCreateKernel(program, "insertEvents", &error);
    if(error != CL_SUCCESS){
        NSLog(@"something did not work : %@",errorMessage(error));
    }
    
    error = clSetKernelArg(kernel_insert_events, 0, sizeof(cl_mem), &cl_FEL);
    if(error != CL_SUCCESS){
        NSLog(@"something did not work : %@",errorMessage(error));
    }
    error = clSetKernelArg(kernel_insert_events, 1, sizeof(cl_int), &block_size);
    if(error != CL_SUCCESS){
        NSLog(@"something did not work : %@",errorMessage(error));
    }
    error = clSetKernelArg(kernel_insert_events, 2, sizeof(cl_mem), &cl_eventBuffer);
    if(error != CL_SUCCESS){
        NSLog(@"something did not work : %@",errorMessage(error));
    }
    error = clSetKernelArg(kernel_insert_events, 3, sizeof(cl_int), &size);
    if(error != CL_SUCCESS){
        NSLog(@"something did not work : %@",errorMessage(error));
    }
    error = clSetKernelArg(kernel_insert_events, 4, sizeof(cl_mem), &block);
    if(error != CL_SUCCESS){
        NSLog(@"something did not work : %@",errorMessage(error));
    }
    
    cl_event runProgram;
    
    error = clEnqueueNDRangeKernel(queue, kernel_insert_events, 1, NULL, &global_ws, &local_ws, 0, NULL, &runProgram);
    if(error != CL_SUCCESS){
        NSLog(@"something did not work : %@",errorMessage(error));
    }
    
    
    error = clEnqueueReadBuffer(queue, cl_eventBuffer, CL_TRUE, 0, sizeof(eventBuffer), &new_eventBuffer, 1, &runProgram, NULL);
    
    if(error != CL_SUCCESS){
        NSLog(@"something did not work : %@",errorMessage(error));
    }
	
    for (int i = 0; i < size; i++) {
        NSLog(@"%f %@",new_eventBuffer[i].time,new_eventBuffer[i].pointer);
    }
    
    
*//*
	clReleaseCommandQueue(queue);
	clReleaseContext(context);

//	clReleaseMemObject(res_d);
    
    // clean up and exit program
    free(programSource); 
	
	exit(0);
   */
}

-(void) showLog:(int)number{
//    NSLog(@"this is working %i",number);
}

@end


