//
//  UniverseModel.h
//  SystemWithCoreData
//
//  Created by Daniel on 8/17/09.
//  Copyright 2009 BYU-I. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "System.h"
#import "Planet.h"
#import "Universe.h"


@interface UniverseModel : NSObject {
	
    NSManagedObjectModel *managedObjectModel;
    NSManagedObjectContext *managedObjectContext;	    
    NSPersistentStoreCoordinator *persistentStoreCoordinator;

}

+(UniverseModel*)instance;

@property (nonatomic, retain, readonly) NSManagedObjectModel *managedObjectModel;
@property (nonatomic, retain, readonly) NSManagedObjectContext *managedObjectContext;
@property (nonatomic, retain, readonly) NSPersistentStoreCoordinator *persistentStoreCoordinator;

- (NSString *)applicationDocumentsDirectory;
-(void)saveChanges;

@end

@interface UniverseModel (GameMethods)

-(System*) getSystemForID:(NSNumber *) systemID;
-(Universe*) getCompleteMapForUniverseId:(NSNumber *) universeID;
-(Planet*) getPlanetForID:(NSNumber *) planetID;

@end
