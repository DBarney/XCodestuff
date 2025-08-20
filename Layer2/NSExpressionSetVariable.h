//
//  NSExpressionSetVariable.h
//  Layer2
//
//  Created by Daniel Barney on 5/15/11.
//  Copyright 2011 student. All rights reserved.
//

#import <Foundation/Foundation.h>


@interface NSExpressionSetVariable : NSExpression {
@private
    
}

@property (nonatomic, retain) NSExpression *variable;
@property (nonatomic, retain) NSExpression *value;

@end
