//
//  ExpressionParser.m
//  Layer2
//
//  Created by Daniel Barney on 5/14/11.
//  Copyright 2011 student. All rights reserved.
//

#import "ExpressionParser.h"


@implementation ExpressionParser

@synthesize reservedWords;

- (id)init
{
    self = [super init];
    if (self) {
        // Initialization code here.
		loc = 0;
		len = 0;
		id_len = 0;
		cache_loc = 0;
		rawExpression = nil;
		reservedWords = [[NSSet alloc] init];
		
		type = IdentifierType_OEF;
    }
    
    return self;
}

- (void)dealloc
{
    [super dealloc];
}



-(id)initWithExpressionString:(NSString*)expression{
	self = [self init];
	if(self){
		rawExpression = expression;
		len = [rawExpression length];
	}
	return self;
}

-(void)readNextIdentifier{
	type = IdentifierType_OEF;
	id_len = 0;
	if(loc == len) return;
	
	unsigned char c;
	while (loc < len && isspace(c = [rawExpression characterAtIndex:loc++]));
	int start = loc-1;
	
	if(c == '"'){//string
		while (loc < len && (((c = [rawExpression characterAtIndex:loc++]) == '\\' && loc++ < len) || c != '"'));
		type = IdentifierType_String;
		
	}else if(c == '\''){//string
		while (loc < len && (((c = [rawExpression characterAtIndex:loc++]) == '\\' && loc++ < len) || c != '\''));
		type = IdentifierType_String;
		
	}else if(isalpha(c)){//identifier
		while (loc < len && isalpha(c = [rawExpression characterAtIndex:loc++]) || isnumber(c) || c == '_');
		if(loc < len){
			loc--;
		}
		type = IdentifierType_Identifier;
		
	}else if(isnumber(c)){//number
		BOOL alreadyFound = NO;
		while (loc < len && isnumber(c = [rawExpression characterAtIndex:loc++]) || (c == '.' && (!alreadyFound && (alreadyFound = YES))));
		if(loc < len){
			loc--;
		}
		type = IdentifierType_Number;
	}else{
		type = IdentifierType_Character;
	}
	id_len = loc-start;
	if(type == IdentifierType_Identifier && [self.reservedWords containsObject:[self currentIdentifier]]){
		type = IdentifierType_KeyWord;
	}
}


-(id)nextIdentifier{
	[self readNextIdentifier];
	return [self currentIdentifier];
}


-(void)readToKeyWord{
	id_len = 0;
	while (loc < len) {
		int start = loc;
		unsigned char c = [rawExpression characterAtIndex:loc++];
		if(isspace(c)) continue;
		
		//we now ignore everything inside of strings.
		if(c == '"'){//string
			while (loc < len && (((c = [rawExpression characterAtIndex:loc++]) == '\\' && loc++ < len) || c != '"'));
			//we are not interested in strings
			
		}else if(c == '\''){//string
			while (loc < len && (((c = [rawExpression characterAtIndex:loc++]) == '\\' && loc++ < len) || c != '\''));
			//we are not interested in strings
			
		}else if(isalpha(c)){//identifier
			while (loc < len && isalpha(c = [rawExpression characterAtIndex:loc++]) || isnumber(c) || c == '_');
			//we are interested in identifiers
			if(loc < len){
				loc--;
			}
				   
		}else if(isnumber(c)){//number
			BOOL alreadyFound = NO;
			while (loc < len && isnumber(c = [rawExpression characterAtIndex:loc++]) || (c == '.' && (!alreadyFound && (alreadyFound = YES))));
			
			if(loc < len){
				loc--;
			}
		}

		
		id_len = loc-start;
		if([self.reservedWords containsObject:[self currentIdentifier]]){
			break;
		}else{
			//it isn't a keyword so we just reset the length counter and continue
			id_len = 0;
		}
		
		
	}
	
}

-(id)currentIdentifier{
	if(id_len == 0) return nil;
	NSRange range = {.location=loc-id_len, .length=id_len};
	return [rawExpression substringWithRange:range];
}
-(id)consumeToKeyWord{
	cache_loc = loc;
	[self readToKeyWord];
	
	return [self currentIdentifier];
}

-(id)getCachedIdentifiers{
	if(id_len == 0) return nil;
	NSRange range = {.location=cache_loc, .length=loc-cache_loc-id_len};
	return [rawExpression substringWithRange:range];
}

-(void)clearCache{
	cache_loc = loc;
}

-(enum IdentifierType)getType{
	return type;
}

-(BOOL)isIdentifier{
	return type == IdentifierType_Identifier;
}
-(BOOL)isString{
	return type == IdentifierType_String;
}
-(BOOL)isNumber{
	return type == IdentifierType_Number;
}
-(BOOL)isKeyWord{
	return type == IdentifierType_KeyWord;
}
-(BOOL)isCharacter{
	return type == IdentifierType_Character;
}

@end
