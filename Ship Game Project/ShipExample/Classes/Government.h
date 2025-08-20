//
//  Government.h
//  ShipExample
//
//  Created by Daniel on 8/20/09.
//  Copyright 2009 BYU-I. All rights reserved.
//

#import <CoreData/CoreData.h>


@interface Government :  NSManagedObject  
{
}

@property (nonatomic, retain) NSString * name;
@property (nonatomic, retain) NSString * description;
@property (nonatomic, retain) NSString * image;
@property (nonatomic, retain) NSSet* allies;
@property (nonatomic, retain) NSSet* enemies;

@end


@interface Government (CoreDataGeneratedAccessors)
- (void)addAlliesObject:(Government *)value;
- (void)removeAlliesObject:(Government *)value;
- (void)addAllies:(NSSet *)value;
- (void)removeAllies:(NSSet *)value;

- (void)addEnemiesObject:(Government *)value;
- (void)removeEnemiesObject:(Government *)value;
- (void)addEnemies:(NSSet *)value;
- (void)removeEnemies:(NSSet *)value;

@end

