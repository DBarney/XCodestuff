//
//  Planet.h
//  ShipExample
//
//  Created by Daniel on 8/20/09.
//  Copyright 2009 BYU-I. All rights reserved.
//

#import <CoreData/CoreData.h>

@class Comodity;

@interface Planet :  NSManagedObject  
{
}

@property (nonatomic, retain) NSNumber * planetID;
@property (nonatomic, retain) NSNumber * planetSize;
@property (nonatomic, retain) NSNumber * isLandable;
@property (nonatomic, retain) NSString * planetImage;
@property (nonatomic, retain) NSNumber * locationX;
@property (nonatomic, retain) NSString * planetDesc;
@property (nonatomic, retain) NSNumber * locationY;
@property (nonatomic, retain) NSSet* comoditiesForSale;

@end


@interface Planet (CoreDataGeneratedAccessors)
- (void)addComoditiesForSaleObject:(Comodity *)value;
- (void)removeComoditiesForSaleObject:(Comodity *)value;
- (void)addComoditiesForSale:(NSSet *)value;
- (void)removeComoditiesForSale:(NSSet *)value;

@end

