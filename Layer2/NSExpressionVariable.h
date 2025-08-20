//
//  NSExpressionVariableCreation.h
//  Layer2
//
//  Created by Daniel Barney on 5/16/11.
//  Copyright 2011 student. All rights reserved.
//

#import <Foundation/Foundation.h>


@interface NSExpressionVariable : NSExpression {
@private
    
}

@property (nonatomic, retain) NSString *varName;

-(id)initWithName:(NSString*)name;

@end
