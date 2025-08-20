//
//  Universe.h
//  ShipExample
//
//  Created by Daniel on 8/20/09.
//  Copyright 2009 BYU-I. All rights reserved.
//

#import <CoreData/CoreData.h>

@class System;

@interface Universe :  NSManagedObject  
{
}

@property (nonatomic, retain) NSNumber * universeID;
@property (nonatomic, retain) NSSet* SystemsInUniverse;

@end


@interface Universe (CoreDataGeneratedAccessors)
- (void)addSystemsInUniverseObject:(System *)value;
- (void)removeSystemsInUniverseObject:(System *)value;
- (void)addSystemsInUniverse:(NSSet *)value;
- (void)removeSystemsInUniverse:(NSSet *)value;

@end

