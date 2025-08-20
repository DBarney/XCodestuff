#import <Foundation/Foundation.h>
#import "TestNumber.h"
#import "operationTest.h"
#import "NSObject+ThreadSafe.h"

int main (int argc, const char * argv[]) {
    NSAutoreleasePool * pool = [[NSAutoreleasePool alloc] init];
    [pool drain];
	
	TestNumber *aNumber = [[TestNumber allocThreadSafe] init];
//	aNumber = [aNumber getThreadSafeReference];
//	NEEDMESSAGE(@"can alloc a new one? %@",[[aNumber class] allocThreadSafe]);
	
	[aNumber setOne:@"this is a big test"];
	/*
	[aNumber setTwo:345];
	[aNumber setThree:3.1415];
	[aNumber setThirteen:3.1];
	[aNumber hello];
	 */
	[aNumber update];
	TestNumber *anotherNumber = [aNumber getAnotherThreadSafeReference];
	[anotherNumber setOne:@"this is going to be thrown away"];
	[anotherNumber refreshFromStore];
	[anotherNumber setOne:@"this is going to be thrown away"];
	[anotherNumber update];
	[anotherNumber setOne:@"this is going to be thrown away"];
	[anotherNumber update];
	[anotherNumber setOne:@"this is going to be thrown away"];
	[anotherNumber update];
	[anotherNumber setOne:@"this is going to be thrown away"];
	[anotherNumber update];
	/*
	[aNumber hello];
	 
	NEEDMESSAGE(@"first '%@'",[aNumber one]);
	NEEDMESSAGE(@"first '%i'",[aNumber two]);
	NEEDMESSAGE(@"double '%f'",[aNumber three]);
	NEEDMESSAGE(@"float '%f'",[aNumber thirteen]);

	TestNumber *anotherNumber = [aNumber getAnotherThreadSafeReference];
	NEEDMESSAGE(@"second '%@'",[anotherNumber one]);
	NEEDMESSAGE(@"second '%i'",[anotherNumber two]);
	[anotherNumber setOne:@"this is going to be thrown away"];
	[aNumber setOne:@"this is the second test"];
	[aNumber update];
	NEEDMESSAGE(@"first %@",aNumber);
	NEEDMESSAGE(@"first '%@'",[aNumber one]);
	NEEDMESSAGE(@"first '%i'",[aNumber two]);
	NEEDMESSAGE(@"second %@",anotherNumber);
	
	
	NEEDMESSAGE(@"second '%@'",[anotherNumber one]);
	NEEDMESSAGE(@"second '%i'",[anotherNumber two]);
	
	[anotherNumber refreshFromStore];
	NEEDMESSAGE(@"second '%@'",[anotherNumber one]);
	NEEDMESSAGE(@"second '%i'",[anotherNumber two]);
	NEEDMESSAGE(@"second '%f'",[anotherNumber three]);
	NEEDMESSAGE(@"second '%f'",[anotherNumber thirteen]);
	
	 
	*/
	NSOperationQueue *aQueue = [[NSOperationQueue alloc] init];
	[aQueue setMaxConcurrentOperationCount:100];
	 
	
	NEEDMESSAGE(@"starting");
	[aNumber retain];
	for(int i=0; i < 10000; i++){
		operationTest *op = [[operationTest alloc] init];
		[op setTheNumber:[aNumber getAnotherThreadSafeReference]];
		[aQueue addOperation:op];
		[op release];
	}
	NEEDMESSAGE(@"done Building");
	[aQueue waitUntilAllOperationsAreFinished];
	NEEDMESSAGE(@"done");
	// */
	[pool release];
    return 0;
}


void doNothing(NSString * message, ...){
}

