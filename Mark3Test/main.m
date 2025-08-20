//
//  main.m
//  Mark3Test
//
//  Created by Daniel Barney on 3/7/11.
//  Copyright 2011 student. All rights reserved.
//

#import <Cocoa/Cocoa.h>
#import <OpenCL/OpenCL.h>


int main(int argc, char *argv[])
{

	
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
	
	
	/*
	 now we are going to allocate a few vectors and set every thing up
	 */
	
	const int size = 1234567;
	float* src_a_h = malloc(sizeof(float)*size);
	float* src_b_h = malloc(sizeof(float)*size);
	float* res_h = malloc(sizeof(float)*size);
	// Initialize both vectors
	for (int i = 0; i < size; i++) {
		src_a_h[i] = (float) i;
		src_b_h[i] = (float) i;
	}
	
	
	const int mem_size = sizeof(float)*size;
	// Allocates a buffer of size mem_size and copies mem_size bytes from src_a_h
	cl_mem src_a_d = clCreateBuffer(context, CL_MEM_READ_ONLY | CL_MEM_COPY_HOST_PTR, mem_size, src_a_h, &error);
	cl_mem src_b_d = clCreateBuffer(context, CL_MEM_READ_ONLY | CL_MEM_COPY_HOST_PTR, mem_size, src_b_h, &error);
	cl_mem res_d = clCreateBuffer(context, CL_MEM_WRITE_ONLY, mem_size, NULL, &error);
	
	
	// Creates the program
	// Uses NVIDIA helper functions to get the code string and it's size (in bytes)
	size_t src_size = 0;
	const char* path = shrFindFilePath("vector_add_gpu.cl", NULL);
	const char* source = oclLoadProgSource(path, "", &src_size);
	cl_program program = clCreateProgramWithSource(context, 1, &source, &src_size, &error);
	assert(error == CL_SUCCESS);
	
	// Builds the program
	error = clBuildProgram(program, 1, &device, NULL, NULL, NULL);
	assert(error == CL_SUCCESS);
	
	// Shows the log
	char* build_log;
	size_t log_size;
	// First call to know the proper size
	clGetProgramBuildInfo(program, device, CL_PROGRAM_BUILD_LOG, 0, NULL, &log_size);
	build_log = new char[log_size+1];
	// Second call to get the log
	clGetProgramBuildInfo(program, device, CL_PROGRAM_BUILD_LOG, log_size, build_log, NULL);
	build_log[log_size] = '\0';
	cout << build_log << endl;
	delete[] build_log;
	
	// Extracting the kernel
	cl_kernel vector_add_kernel = clCreateKernel(program, "vector_add_gpu", &error);
	assert(error == CL_SUCCESS);
	
    return 0;
}
