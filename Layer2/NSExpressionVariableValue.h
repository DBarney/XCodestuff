//
//  NSExpressionVariableValue.h
//  Layer2
//
//  Created by Daniel Barney on 5/16/11.
//  Copyright 2011 student. All rights reserved.
//

#import <Foundation/Foundation.h>


@interface NSExpressionVariableValue : NSExpression {
@private
    
}

@property (nonatomic, retain) NSString *varName;

-(id)initWithName:(NSString*)name;

@end
