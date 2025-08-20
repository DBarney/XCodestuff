//
//  NSExpressionNoOp.h
//  Layer2
//
//  Created by Daniel Barney on 5/13/11.
//  Copyright 2011 student. All rights reserved.
//

#import <Foundation/Foundation.h>


@interface NSExpressionNoOp : NSExpression {
@private
    
}

@property (nonatomic,retain) NSExpression *LHS;
@property (nonatomic,retain) NSExpression *RHS;
-(id)initWithLHS:(NSExpression*)theLHS andRHS:(NSExpression*)theRHS;

@end
