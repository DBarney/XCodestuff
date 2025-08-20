//
//  SimulationEngine.m
//  SimulationMark3
//
//  Created by Daniel Barney on 3/7/11.
//  Copyright 2011 student. All rights reserved.
//

#import "SimulationEngine.h"
#include <OpenCL/opencl.h>
/*
 this is for testing out the simulation engine
 */

@implementation SimulationEngine


-(void) start{
	
	cl_int error = 0;   // Used to handle error codes
	cl_platform_id platform;
	int unsigned platforms_aval;
	cl_context context;
	cl_command_queue queue;
	cl_device_id device;
	
	// Platform
	error = clGetPlatformIDs(1, &platform, &platforms_aval);
	if (error != CL_SUCCESS) {
			//cout << "Error getting platform id: " << errorMessage(error) << endl;
		exit(error);
	}
	// Device
	error = clGetDeviceIDs(platform, CL_DEVICE_TYPE_GPU, 1, &device, NULL);
	if (error != CL_SUCCESS) {
			//cout << "Error getting device ids: " << errorMessage(error) << endl;
		exit(error);
	}
	// Context
	context = clCreateContext(0, 1, &device, NULL, NULL, &error);
	if (error != CL_SUCCESS) {
			//cout << "Error creating context: " << errorMessage(error) << endl;
		exit(error);
	}
	// Command-queue
	queue = clCreateCommandQueue(context, device, 0, &error);
	if (error != CL_SUCCESS) {
			//cout << "Error creating command queue: " << errorMessage(error) << endl;
		exit(error);
	}	
	
}

@end
