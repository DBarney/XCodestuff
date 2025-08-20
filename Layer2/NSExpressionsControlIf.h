//
//  NSExpressionsControlIf.h
//  Layer2
//
//  Created by Daniel Barney on 5/14/11.
//  Copyright 2011 student. All rights reserved.
//

#import <Foundation/Foundation.h>


@interface NSExpressionsControlIf : NSExpression {
@private
    
}

@property (nonatomic, retain) NSExpression *comparator;
@property (nonatomic, retain) NSExpression *trueBody;
@property (nonatomic, retain) NSExpression *falseBody;


-(id)initWithComparator:(NSExpression*)theComparator trueBody:(NSExpression*)theTrueBody andFalseBody:(NSExpression*)theFalseBody;
@end
