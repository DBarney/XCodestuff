//
//  Comodity.h
//  ShipExample
//
//  Created by Daniel on 8/20/09.
//  Copyright 2009 BYU-I. All rights reserved.
//

#import <CoreData/CoreData.h>


@interface Comodity :  NSManagedObject  
{
}

@property (nonatomic, retain) NSNumber * highValue;
@property (nonatomic, retain) NSNumber * medValue;
@property (nonatomic, retain) NSString * name;
@property (nonatomic, retain) NSNumber * lowValue;

@end



