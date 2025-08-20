#import <Foundation/Foundation.h>

#import "SimEngine.h"
#import "DBRecursiveObjectXGFUSTD.h"

int main (int argc, const char * argv[]) {
    NSAutoreleasePool * pool = [[NSAutoreleasePool alloc] init];

	MESSAGE(@"starting to generate");	
	
	NSMutableDictionary *data = [[NSMutableDictionary alloc] init];
	
	if(argc > 1){
		[data setObject:[NSNumber numberWithInt:[[NSString stringWithCString:argv[1]] intValue]] forKey:@"state"];
	}
	if(argc > 2){
		[data setObject:[NSNumber numberWithInt:[[NSString stringWithCString:argv[2]] intValue]] forKey:@"threads"];
	}
	if(argc > 3){
		[data setObject:[NSNumber numberWithInt:[[NSString stringWithCString:argv[3]] intValue]] forKey:@"arrays"];
	}
	
	[[SimEngine getSingleton] setUpWith:data];
	//*
	DBRecursiveObjectXGFUSTD *anObject = [[DBRecursiveObjectXGFUSTD alloc] init];
	[anObject retain];

	/*/
	NSString *path = [[NSBundle mainBundle] bundlePath];
//	NSString *finalPath = [path stringByAppendingPathComponent:@"One_Second.plist"];
	NSString *finalPath = [path stringByAppendingPathComponent:@"TestFactory.plist"];
	NSDictionary *plistData = [[NSDictionary dictionaryWithContentsOfFile:finalPath] retain];
	
	GenericFactory *theFactory = [[GenericFactory alloc] initWithOptions:[NSDictionary dictionaryWithObject:plistData forKey:@"Factory Structure"]];
	[theFactory retain];
	
	//*/
	MESSAGE("done with generation");
	[[SimEngine getSingleton] start];
	
	
	
	sleep(-1);
	
    // insert code here...
    MESSAGE(@"Hello, World!");
    [pool drain];
    return 0;
}

