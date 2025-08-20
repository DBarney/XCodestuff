//
//  Ship.h
//  ShipExample
//
//  Created by Daniel on 8/20/09.
//  Copyright 2009 BYU-I. All rights reserved.
//

#import <CoreData/CoreData.h>

@class Government;

@interface Ship :  NSManagedObject  
{
}

@property (nonatomic, retain) NSNumber * turnRateInRADS;
@property (nonatomic, retain) NSNumber * cargoSpace;
@property (nonatomic, retain) NSNumber * baseValue;
@property (nonatomic, retain) NSNumber * armor;
@property (nonatomic, retain) NSNumber * shields;
@property (nonatomic, retain) NSNumber * weaponSpace;
@property (nonatomic, retain) NSNumber * acceleration;
@property (nonatomic, retain) NSNumber * mass;
@property (nonatomic, retain) Government * belongsTo;

@end



