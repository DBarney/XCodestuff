//
//  StatsPackage.m
//  Layer2
//
//  Created by Daniel Barney on 5/11/11.
//  Copyright 2011 student. All rights reserved.
//

#import "StatsPackage.h"
#import "ResourceState.h"

#import <Threadable/Threadable.h>


@implementation StatsPackage

- (id)init
{
    self = [super init];
    if (self) {
        // Initialization code here.
		stats = [[[NSMutableDictionary alloc] init] retain];
		entryCount = 0;
    }
    
    return self;
}

- (void)dealloc
{
    [super dealloc];
}

-(void)registerNode:(Node*) aNode{
	NSMutableDictionary *allNodes = [stats objectForKey:@"nodeCreationTime"];
	if(allNodes == nil) {
		allNodes = [[NSMutableDictionary alloc]init];
		[stats setObject:allNodes forKey:@"nodeCreationTime"];
	}
	
	[allNodes setObject:[NSNumber numberWithLongLong:[Engine defaultForThread]->simulatedTime] forKey:[NSNumber numberWithInt:[aNode UNIQUEID]]];
}

-(void)registerNewResource:(ResourceState*)resource{
	
	NSMutableDictionary *allResources = [stats objectForKey:@"resourceCreationTime"];
	if(allResources == nil) {
		allResources = [[NSMutableDictionary alloc] init];
		[stats setObject:allResources forKey:@"resourceCreationTime"];
	}
	
	[allResources setObject:[NSNumber numberWithLongLong:[Engine defaultForThread]->simulatedTime] forKey:[NSNumber numberWithInt:resource.UNIQUEID]];	
}

-(void)registerNodeName:(Node*)aNode{
	NSMutableDictionary *allNodes = [stats objectForKey:@"nodeCreationTime"];
	if(allNodes == nil) {
		allNodes = [[NSMutableDictionary alloc]init];
		[stats setObject:allNodes forKey:@"nodeCreationTime"];
	}
	
	[allNodes setObject:[NSNumber numberWithLongLong:[Engine defaultForThread]->simulatedTime] forKey:[aNode name]];
	[allNodes removeObjectForKey:[NSNumber numberWithInt:[aNode UNIQUEID]]];
}

-(void)resource:(ResourceState*) resource hasChangedWithKey:(NSString*)key{
	
	NSMutableDictionary *becomeBusy = [stats objectForKey:key];
	if(becomeBusy == nil) {
		becomeBusy = [[NSMutableDictionary alloc]init];
		[stats setObject:becomeBusy forKey:key];
	}
	
	NSMutableArray *objectStats = [stats objectForKey:[NSNumber numberWithInt:resource.UNIQUEID]];
	
	if(objectStats == nil) {
		objectStats = [[NSMutableArray alloc]init];
		[becomeBusy setObject:objectStats forKey:[NSNumber numberWithInt:resource.UNIQUEID]];
	}
	[objectStats addObject:[NSNumber numberWithInt:[Engine defaultForThread]->simulatedTime]];
	__sync_add_and_fetch(&entryCount,1);
}

-(void)resource:(ResourceState*)resource hasBecomeBusyWith:(Node*)state{
	NSLog(@"at %lld, %@ is working on %@",[Engine defaultForThread]->simulatedTime,resource,state);
	[self resource:resource hasChangedWithKey:@"Busy"];
}

-(void)resourceIsInProgress:(ResourceState*)resource{
	NSLog(@"starting work on %@",resource);
	[self resource:resource hasChangedWithKey:@"InProgress"];
	
}

-(void)resourceIsDone:(ResourceState*)resource{
	NSLog(@"work is complete for %@",resource);
	[self resource:resource hasChangedWithKey:@"Done"];
	
}

-(void)resourceWasDestroyed:(ResourceState*)resource{
	NSLog(@"%@ has been destroyed",resource);
	[self resource:resource hasChangedWithKey:@"Destroyed"];
	
}

-(void)write:(NSMutableDictionary*)changes{
	NSAutoreleasePool *aPool = [[NSAutoreleasePool alloc] init];
	NSString *path = [[changes objectForKey:@"SPECIALPATHKEY"] retain];
	[changes removeObjectForKey:@"SPECIALPATHKEY"];
	path = [path stringByExpandingTildeInPath];
	
	NSMutableData *data = [[NSMutableData alloc] init];
	
	NSArchiver *anArchiver = [[NSArchiver alloc] initForWritingWithMutableData:data];
	[anArchiver encodeRootObject:changes];
	
	[[NSFileManager defaultManager] createFileAtPath:path contents:[anArchiver archiverData] attributes:nil];
	
	[aPool release];
}

-(void)writeChanges:(NSMutableDictionary*)changes toCacheFile:(NSString*)path{
	[changes setObject:path forKey:@"SPECIALPATHKEY"];
	[self performSelectorInBackground:@selector(write:)  withObject:changes];
}

-(void)cycleDone{
	NSLog(@"Cycle is complete");
	
	if (entryCount > 3000) {
		entryCount = 0;
		NSMutableDictionary *dict = stats;
		stats = [[[NSMutableDictionary alloc] init] retain];
		[self writeChanges:dict toCacheFile:[NSString stringWithFormat:@"~/%lld_Simulation.cache",[Engine defaultForThread]->simulatedTime]];
	}
}

-(void)finish{
	NSLog(@"finishing up the simulation");
	[self writeChanges:stats toCacheFile:[NSString stringWithFormat:@"~/%lld_Simulation.cache",[Engine defaultForThread]->simulatedTime]];
}

+(StatsPackage*)stats{
	static StatsPackage* stats = nil;
	if(stats == nil){
		stats = [[[StatsPackage alloc] init] retain];
	}
	return stats;
}

@end
