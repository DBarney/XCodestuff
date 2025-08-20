//
//  NSExpressionSchedule.h
//  Layer2
//
//  Created by Daniel Barney on 5/13/11.
//  Copyright 2011 student. All rights reserved.
//

#import <Foundation/Foundation.h>


@interface NSExpressionSchedule : NSExpression {
@private
    
}
-(id)initWithSchedule:(NSExpression*)schedule andBody:(NSExpression*) body;

@property (nonatomic, retain) NSExpression *scheduledTime;
@property (nonatomic, retain) NSExpression *body;

@end
