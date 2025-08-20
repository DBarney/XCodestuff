//
//  ExtendedSyntax.m
//  Layer2
//
//  Created by Daniel Barney on 5/13/11.
//  Copyright 2011 student. All rights reserved.
//

#import "ExtendedSyntax.h"
#import "ExpressionParser.h"
#import "NSExpressionNoOp.h"
#import "NSExpressionSchedule.h"
#import "NSExpressionsControlIf.h"
#import "NSExpressionBlock.h"

#import "NSExpressionVariable.h"

#import <objc/runtime.h>

@interface NSExpression (ExtendedSyntaxPrivate)

+(NSExpression*)recursiveParse:(ExpressionParser *)parser;
+(NSExpression*)abuse:(NSString*) LHS;

@end


@implementation NSExpression (ExtendedSyntax)

+(NSExpression*)abuse:(NSString*) LHS{
	return [(NSComparisonPredicate*)[NSPredicate predicateWithFormat:[NSString stringWithFormat:@"%@ = true",LHS]] leftExpression];
}

+(NSExpression*)recursiveParse:(ExpressionParser *)parser{
	static NSDictionary *functionMapping = nil;
	if(functionMapping == nil){
		functionMapping = [NSDictionary dictionaryWithObjectsAndKeys:
						   @"parseEnd:",@"end",
						   @"parseDo:",@"do",
						   @"parseSemiColon:",@";",
						   @"parseSemiColon:",@"then",
						   @"parseIn:",@"in",
						   @"parseIf:",@"if",
						   nil];
	}
	
	NSString *selector = [functionMapping objectForKey:[parser currentIdentifier]];
	if(selector == nil){
		@throw [NSException exceptionWithName:@"Keyword out of place" reason:[NSString stringWithFormat:@"The Keyword \"%@\" is out of place and confused the parser",[parser currentIdentifier]] userInfo:nil];
	}
	
	return objc_msgSend(self,NSSelectorFromString(selector),parser);
}

+(NSExpression*)parseEnd:(ExpressionParser*)parser{
	[parser consumeToKeyWord];//eat end
	return nil;
}

+(NSExpression*)parseDo:(ExpressionParser*)parser{
	[parser consumeToKeyWord];//eat do
	NSExpression *temp;
	NSExpression *exp = nil;
	while ((temp = [self recursiveParse:parser]) != nil) {
		exp = [NSExpression expressionForNoOpLHS:exp andRHS:temp];
		[parser consumeToKeyWord];
	}
	return [NSExpression expressionForCodeBlockWithBody:exp];
}

+(NSExpression*)parseSemiColon:(ExpressionParser*)parser{
	return [self abuse:[parser getCachedIdentifiers]];
}

+(NSExpression*)parseIn:(ExpressionParser*)parser{
	if(![[parser consumeToKeyWord] isEqual:@"execute"]){ //eat in
		@throw [NSException exceptionWithName:@"Missing Keyword" reason:@"The in statement requires an execute key word" userInfo:nil];
	}
	NSExpression *time = [self abuse:[parser getCachedIdentifiers]];
	[parser consumeToKeyWord];//eat schedule
	return [NSExpression expressionForSchedule:time andBody:[self recursiveParse:parser]];
}

+(NSExpression*)parseIf:(ExpressionParser*)parser{
	if(![[parser consumeToKeyWord] isEqual:@"then"]){ //eat if
		@throw [NSException exceptionWithName:@"Missing keyword" reason:@"The conditional of an if statement must be followed by the then keyword" userInfo:nil];
	};
	NSExpression *condition = [self recursiveParse:parser];
	[parser consumeToKeyWord]; //eat then
	NSExpression *trueBody = [self recursiveParse:parser];
	[parser consumeToKeyWord];//eat what ever is there
	
	NSExpression *falseBody = nil;
	if([[parser currentIdentifier] isEqualToString:@"else"]){
		[parser consumeToKeyWord];//eat else
		falseBody = [self recursiveParse:parser];
	}else{
		NSLog(@"unable to find an else statement");
	}
	return [NSExpression expressionForControlIfComparator:condition trueExpression:trueBody flaseExpression:falseBody];
}

+(NSExpression*)parseVar:(ExpressionParser*)parser{
	NSExpression *exp = nil;
	
	NSString *varName = [parser nextIdentifier];
	
	NSLog(@"creating a variable with the name %@",varName);
	
	
	
	return [self expressionForVariableNamed:varName];
}

+(NSExpression*)parse:(NSString*)code{
	if([code length] == 0) return nil;
	//we are fooling it into thinking that this is a function thing, hahaha.
	ExpressionParser *parser = [[ExpressionParser alloc] initWithExpressionString:[NSString stringWithFormat:@"do %@ end", code]];
	NSSet *keys = [NSSet setWithObjects:@";",@"if",@"in",@"else",@"do",@"end",@"then",@"execute", nil];
	parser.reservedWords = keys;
	do {
		NSLog(@"found type %i %@",[parser getType] ,[parser nextIdentifier]);
	}while ([parser getType] != IdentifierType_OEF);
	return nil;
	NSExpression* exp = nil;
	@try {
		[parser consumeToKeyWord];
		exp = [self recursiveParse:parser];
	}
	@catch (NSException *exception) {
		NSLog(@"unable to continue parsing, reason: %@",[exception reason]);
	}
	NSLog(@"expression created: %@",exp);
	return exp;
}

+(NSExpression*)expressionForVariableNamed:(NSString*)name{
	return [[NSExpressionVariable alloc] initWithName:name];
}

+(NSExpression*)expressionForCodeBlockWithBody:(NSExpression*)body{
	return [[NSExpressionBlock alloc] initWithBody:body];
}

+(NSExpression*)expressionForNoOpLHS:(NSExpression*)LHS andRHS:(NSExpression*)RHS{
	return  [[NSExpressionNoOp alloc] initWithLHS:LHS andRHS:RHS];
}

+(NSExpression*)expressionForSchedule:(NSExpression*)schedule andBody:(NSExpression*) body{
	return [[NSExpressionSchedule alloc] initWithSchedule:schedule andBody:body];
}

+(NSExpression*)expressionForControlIfComparator:(NSExpression*)compare trueExpression:(NSExpression*) trueBody flaseExpression:(NSExpression*) falseBody{
	return [[NSExpressionsControlIf alloc] initWithComparator:compare trueBody:trueBody andFalseBody:falseBody];
}
					   
@end
