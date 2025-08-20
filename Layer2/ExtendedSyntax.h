//
//  ExtendedSyntax.h
//  Layer2
//
//  Created by Daniel Barney on 5/13/11.
//  Copyright 2011 student. All rights reserved.
//

#import <Foundation/Foundation.h>


@interface NSExpression (ExtendedSyntax)

+(NSExpression*)parse:(NSString*)code;
+(NSExpression*)expressionForNoOpLHS:(NSExpression*)LHS andRHS:(NSExpression*)RHS;
+(NSExpression*)expressionForSchedule:(NSExpression*)schedule andBody:(NSExpression*) body;
+(NSExpression*)expressionForControlIfComparator:(NSExpression*)compare trueExpression:(NSExpression*) trueBody flaseExpression:(NSExpression*) falseBody;
+(NSExpression*)expressionForCodeBlockWithBody:(NSExpression*)body;
+(NSExpression*)expressionForVariableNamed:(NSString*)name;

@end
