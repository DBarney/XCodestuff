/*
So here is the basic idea:

In a simulaiton eninge there are a lot of events that need to be put on a future event list and pulled out of it.
the main CPU normally is the processor that handles pulling and putting things on the future event list.
this slows the simulaiton down, especially if there are a lot of things that need to be put on the event list.
*/
__kernal void split_list_insert(
	  __global *split_list
	, __global const *event_node
	, const num_to_insert){
	
	const int idx = get_global_id(0);

}

__kernal void split_list_get_time(
	  __global *split_list
	, __global double* current_time){
	
	const int idx = get_global_id(0);

}

__kernal void split_list_get_next_events(
	  __global *split_list
	, const double allowed_error
	, const double current_time
	, __global *event_node events_found
	, const int max){
	
	const int idx = get_global_id(0);


}

__kernel void vector_add_gpu (__global const float* src_a,
                     __global const float* src_b,
                     __global float* res,
		   const int num)
{
   /* get_global_id(0) returns the ID of the thread in execution.
   As many threads are launched at the same time, executing the same kernel,
   each one will receive a different ID, and consequently perform a different computation.*/
   const int idx = get_global_id(0);

   /* Now each work-item asks itself: "is my ID inside the vector's range?"
   If the answer is YES, the work-item performs the corresponding computation*/
   if (idx < num)
      res[idx] = src_a[idx] + src_b[idx];
}