//
//  NSExpressionLoop.h
//  Layer2
//
//  Created by Daniel Barney on 5/15/11.
//  Copyright 2011 student. All rights reserved.
//

#import <Foundation/Foundation.h>


@interface NSExpressionLoop : NSExpression {
@private
    
}

@property (nonatomic, retain) NSExpression *conditional;
@property (nonatomic, retain) NSExpression *loop;

@end
