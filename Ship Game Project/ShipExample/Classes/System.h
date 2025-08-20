//
//  System.h
//  ShipExample
//
//  Created by Daniel on 8/20/09.
//  Copyright 2009 BYU-I. All rights reserved.
//

#import <CoreData/CoreData.h>

@class Government;
@class ShipsInSystem;
@class Planet;

@interface System :  NSManagedObject  
{
}

@property (nonatomic, retain) NSString * name;
@property (nonatomic, retain) NSNumber * systemID;
@property (nonatomic, retain) NSNumber * locationX;
@property (nonatomic, retain) NSNumber * locationY;
@property (nonatomic, retain) Government * owner;
@property (nonatomic, retain) NSSet* JumpRoutesToSystems;
@property (nonatomic, retain) NSSet* Ships;
@property (nonatomic, retain) NSSet* Planets;

@end


@interface System (CoreDataGeneratedAccessors)
- (void)addJumpRoutesToSystemsObject:(System *)value;
- (void)removeJumpRoutesToSystemsObject:(System *)value;
- (void)addJumpRoutesToSystems:(NSSet *)value;
- (void)removeJumpRoutesToSystems:(NSSet *)value;

- (void)addShipsObject:(ShipsInSystem *)value;
- (void)removeShipsObject:(ShipsInSystem *)value;
- (void)addShips:(NSSet *)value;
- (void)removeShips:(NSSet *)value;

- (void)addPlanetsObject:(Planet *)value;
- (void)removePlanetsObject:(Planet *)value;
- (void)addPlanets:(NSSet *)value;
- (void)removePlanets:(NSSet *)value;

@end

