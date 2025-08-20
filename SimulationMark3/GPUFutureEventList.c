/*
 *  GPUFutureEventList.c
 *  SimulationMark3
 *
 *  Created by Daniel Barney on 3/7/11.
 *  Copyright 2011 student. All rights reserved.
 *
 */

#include "GPUFutureEventList.h"
#include <OpenCL/opencl.h>

struct event_node {
	double time;
	void* pointer;
	struct event_node* next;
};

struct split_list {
	struct event_node ** lists;
	int list_count;
};



