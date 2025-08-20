//
//  ExpressionParser.h
//  Layer2
//
//  Created by Daniel Barney on 5/14/11.
//  Copyright 2011 student. All rights reserved.
//

#import <Foundation/Foundation.h>

enum IdentifierType{
	IdentifierType_Identifier = 0,
	IdentifierType_Number,
	IdentifierType_String,
	IdentifierType_KeyWord,
	IdentifierType_Character,
	IdentifierType_OEF
};


@interface ExpressionParser : NSObject {
@private
    NSString *rawExpression;
	NSMutableString *cache;
	int loc;
	int len;
	int id_len;
	int cache_loc;
	
	enum IdentifierType type;
}

@property (nonatomic,retain) NSSet *reservedWords;

-(id)initWithExpressionString:(NSString*)expression;

-(id)nextIdentifier;
-(id)currentIdentifier;
-(id)consumeToKeyWord;

-(id)getCachedIdentifiers;
-(void)clearCache;

-(enum IdentifierType)getType;

-(BOOL)isIdentifier;
-(BOOL)isString;
-(BOOL)isNumber;
-(BOOL)isKeyWord;
-(BOOL)isCharacter;


@end
