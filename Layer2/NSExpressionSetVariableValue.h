//
//  NSExpressionSetVariableValue.h
//  Layer2
//
//  Created by Daniel Barney on 5/16/11.
//  Copyright 2011 student. All rights reserved.
//

#import <Foundation/Foundation.h>


@interface NSExpressionSetVariableValue : NSExpression {
@private
    
}

@property (nonatomic, retain) NSExpression *varName;
@property (nonatomic, retain) NSExpression *value;

-(id)initWithName:(NSExpression*) name andValue:(NSExpression*)theValue;

@end
