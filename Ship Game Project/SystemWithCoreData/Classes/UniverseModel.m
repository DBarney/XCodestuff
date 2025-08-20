//
//  UniverseModel.m
//  SystemWithCoreData
//
//  Created by Daniel on 8/17/09.
//  Copyright 2009 BYU-I. All rights reserved.
//

#import "UniverseModel.h"

@interface UniverseModel (Private)

-(id)getEntities:(NSString*)name withPredicate:(NSPredicate*) predicate;
-(id)getEntity:(NSString *)name withPredicate:(NSPredicate*) predicate;

@end



@implementation UniverseModel

#pragma mark -
#pragma mark singleton

+(UniverseModel*)instance{
	static UniverseModel* model = nil;
	@synchronized(self){
		if(model == nil){
			model = [[UniverseModel alloc] init];
		}
	}
	return model;
}

#pragma mark -
#pragma mark Front messages for retriveal



-(System*) getSystemForID:(NSNumber *) systemID{
	
	System *theSystem = [self getEntity:@"System" withPredicate:[NSPredicate predicateWithFormat:@"systemID == %@",systemID]];
	
	if(theSystem == nil){
		MESSAGE(@"generating the default data");
		Universe *theUniverse = [NSEntityDescription insertNewObjectForEntityForName:@"Universe" inManagedObjectContext:self.managedObjectContext];
		
		[theUniverse setUniverseID:[NSNumber numberWithInt:1]];
		
		theSystem = (System *)[NSEntityDescription insertNewObjectForEntityForName:@"System" inManagedObjectContext:self.managedObjectContext];
		{
			[theSystem setLocationX:[NSNumber numberWithDouble:10]];
			[theSystem setLocationY:[NSNumber numberWithDouble:20]];
			[theSystem setSystemID:[NSNumber numberWithInt:1]];
			
			Planet *firstPlanet = (Planet *) [NSEntityDescription insertNewObjectForEntityForName:@"Planet" inManagedObjectContext:self.managedObjectContext];
			
			[firstPlanet setLocationX:[NSNumber numberWithDouble:60]];
			[firstPlanet setLocationY:[NSNumber numberWithDouble:100]];
			[firstPlanet setPlanetImage:@"Planet1.png"];
			[firstPlanet setPlanetDesc:@"this is the first default planet that i made"];
			[firstPlanet setPlanetID:[NSNumber numberWithInt:1]];
			[firstPlanet setPlanetSize:[NSNumber numberWithInt:1]];
			
			Planet *secondPlanet = (Planet *) [NSEntityDescription insertNewObjectForEntityForName:@"Planet" inManagedObjectContext:self.managedObjectContext];
			
			[secondPlanet setLocationX:[NSNumber numberWithDouble:320]];
			[secondPlanet setLocationY:[NSNumber numberWithDouble:1000]];
			[secondPlanet setPlanetImage:@"Planet2.png"];
			[secondPlanet setPlanetDesc:@"this is the second default planet that i made"];
			[secondPlanet setPlanetID:[NSNumber numberWithInt:2]];
			[secondPlanet setPlanetSize:[NSNumber numberWithInt:2]];
			
			[theSystem addPlanetsObject:firstPlanet];
			[theSystem addPlanetsObject:secondPlanet];
		}
		
		System *secondSystem = [NSEntityDescription insertNewObjectForEntityForName:@"System" inManagedObjectContext:self.managedObjectContext];
		{
			[secondSystem setLocationX:[NSNumber numberWithDouble:50]];
			[secondSystem setLocationY:[NSNumber numberWithDouble:60]];
			[secondSystem setSystemID:[NSNumber numberWithInt:2]];
			
			Planet *firstPlanet = (Planet *) [NSEntityDescription insertNewObjectForEntityForName:@"Planet" inManagedObjectContext:self.managedObjectContext];
			
			[firstPlanet setLocationX:[NSNumber numberWithDouble:200]];
			[firstPlanet setLocationY:[NSNumber numberWithDouble:-600]];
			[firstPlanet setPlanetImage:@"Planet1.png"];
			[firstPlanet setPlanetDesc:@"this is the third default planet that i made"];
			[firstPlanet setPlanetID:[NSNumber numberWithInt:3]];
			[firstPlanet setPlanetSize:[NSNumber numberWithInt:3]];
						
			Planet *secondPlanet = (Planet *) [NSEntityDescription insertNewObjectForEntityForName:@"Planet" inManagedObjectContext:self.managedObjectContext];
			
			[secondPlanet setLocationX:[NSNumber numberWithDouble:3290]];
			[secondPlanet setLocationY:[NSNumber numberWithDouble:356]];
			[secondPlanet setPlanetImage:@"Planet2.png"];
			[secondPlanet setPlanetDesc:@"this is the fourth default planet that i made"];
			[secondPlanet setPlanetID:[NSNumber numberWithInt:4]];
			[secondPlanet setPlanetSize:[NSNumber numberWithInt:1]];
			
			[secondSystem addPlanetsObject:firstPlanet];
			[secondSystem addPlanetsObject:secondPlanet];
		}
		
		[secondSystem setName:@"Earth"];
		[theSystem setName:@"Alpha Centauri"];
		
		[secondSystem addJumpRoutesToSystemsObject:theSystem];
		[theSystem addJumpRoutesToSystemsObject:secondSystem];
		
		[theUniverse addSystemsInUniverseObject:theSystem];
		[theUniverse addSystemsInUniverseObject:secondSystem];
		
		
		NSError *error = nil;
		
		if(![self.managedObjectContext save:&error]){
			MESSAGE(@"error in saving the data %@",[error description]);
		}
	}
	return theSystem;
}
	
-(Universe*) getCompleteMapForUniverseId:(NSNumber *) universeID{
	return [self getEntity:@"Universe" withPredicate:[NSPredicate predicateWithFormat:@"universeID == %@",universeID]];
}

-(Planet*) getPlanetForID:(NSNumber *) planetID{
	return [self getEntity:@"Planet" withPredicate:[NSPredicate predicateWithFormat:@"planetID == %@",planetID]];
}

-(id)getEntity:(NSString *)name withPredicate:(NSPredicate*) predicate{
	NSArray *results = [self getEntities:name withPredicate:predicate];
	if([results count] != 0){
		return [results objectAtIndex:0];
	}
	return nil;
}

-(id)getEntities:(NSString*)name withPredicate:(NSPredicate*) predicate{
	NSFetchRequest *aRequest = [[NSFetchRequest alloc] init];
	NSEntityDescription *entity = [NSEntityDescription entityForName:name inManagedObjectContext:self.managedObjectContext];
	[aRequest setPredicate:predicate];
	[aRequest setEntity:entity];
	NSError *error = nil;
	NSArray *results = [self.managedObjectContext executeFetchRequest:aRequest error:&error];
	if(error != nil){
		MESSAGE(@"ERROR : %@",[error description]);
	}
	return results;
}


#pragma mark -
#pragma mark Core Data stack

/**
 Returns the managed object context for the application.
 If the context doesn't already exist, it is created and bound to the persistent store coordinator for the application.
 */
- (NSManagedObjectContext *) managedObjectContext {
	
    if (managedObjectContext != nil) {
        return managedObjectContext;
    }
	
    NSPersistentStoreCoordinator *coordinator = [self persistentStoreCoordinator];
    if (coordinator != nil) {
        managedObjectContext = [[NSManagedObjectContext alloc] init];
        [managedObjectContext setPersistentStoreCoordinator: coordinator];
    }
    return managedObjectContext;
}


/**
 Returns the managed object model for the application.
 If the model doesn't already exist, it is created by merging all of the models found in the application bundle.
 */
- (NSManagedObjectModel *)managedObjectModel {
	
    if (managedObjectModel != nil) {
        return managedObjectModel;
    }
    managedObjectModel = [[NSManagedObjectModel mergedModelFromBundles:nil] retain];    
    return managedObjectModel;
}


/**
 Returns the persistent store coordinator for the application.
 If the coordinator doesn't already exist, it is created and the application's store added to it.
 */
- (NSPersistentStoreCoordinator *)persistentStoreCoordinator {
	
    if (persistentStoreCoordinator != nil) {
        return persistentStoreCoordinator;
    }
	
    NSURL *storeUrl = [NSURL fileURLWithPath: [[self applicationDocumentsDirectory] stringByAppendingPathComponent: @"SystemWithCoreData.sqlite"]];
	if([[NSFileManager defaultManager] fileExistsAtPath:[storeUrl absoluteString]]){
		MESSAGE(@"file does not esist yet inserting default data");
	}
	NSError *error = nil;
    persistentStoreCoordinator = [[NSPersistentStoreCoordinator alloc] initWithManagedObjectModel:[self managedObjectModel]];
    if (![persistentStoreCoordinator addPersistentStoreWithType:NSSQLiteStoreType configuration:nil URL:storeUrl options:nil error:&error]) {
		/*
		 Replace this implementation with code to handle the error appropriately.
		 
		 abort() causes the application to generate a crash log and terminate. You should not use this function in a shipping application, although it may be useful during development. If it is not possible to recover from the error, display an alert panel that instructs the user to quit the application by pressing the Home button.
		 
		 Typical reasons for an error here include:
		 * The persistent store is not accessible
		 * The schema for the persistent store is incompatible with current managed object model
		 Check the error message to determine what the actual problem was.
		 */
		MESSAGE(@"Unresolved error %@, %@", error, [error userInfo]);
		abort();
    }    
	
    return persistentStoreCoordinator;
}


#pragma mark -
#pragma mark Application's Documents directory

/**
 Returns the path to the application's Documents directory.
 */
- (NSString *)applicationDocumentsDirectory {
	return [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) lastObject];
}

#pragma mark -
#pragma mark Core Data saving

-(void)saveChanges{
    NSError *error = nil;
    if (managedObjectContext != nil) {
        if ([managedObjectContext hasChanges] && ![managedObjectContext save:&error]) {
			/*
			 Replace this implementation with code to handle the error appropriately.
			 
			 abort() causes the application to generate a crash log and terminate. You should not use this function in a shipping application, although it may be useful during development. If it is not possible to recover from the error, display an alert panel that instructs the user to quit the application by pressing the Home button.
			 */
			MESSAGE(@"Unresolved error %@, %@", error, [error userInfo]);
			abort();
        } 
    }
}

-(void)dealloc{
    [managedObjectContext release];
    [managedObjectModel release];
    [persistentStoreCoordinator release];
	[super dealloc];
}

@end
