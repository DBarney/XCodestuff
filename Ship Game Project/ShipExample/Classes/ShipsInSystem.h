//
//  ShipsInSystem.h
//  ShipExample
//
//  Created by Daniel on 8/20/09.
//  Copyright 2009 BYU-I. All rights reserved.
//

#import <CoreData/CoreData.h>

@class Ship;

@interface ShipsInSystem :  NSManagedObject  
{
}

@property (nonatomic, retain) NSNumber * probability;
@property (nonatomic, retain) Ship * shipType;

@end



