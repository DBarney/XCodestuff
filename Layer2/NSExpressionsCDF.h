//
//  NSExpressionsCDF.h
//  Layer2
//
//  Created by Daniel Barney on 5/15/11.
//  Copyright 2011 student. All rights reserved.
//

#import <Foundation/Foundation.h>

enum type{
	CDF_Create = 0,
	CDF_Destroy,
	CDF_Finish
};


@interface NSExpressionsCDF : NSExpression {
@private
    
}

@property (nonatomic) enum type chosenType;
@property (nonatomic,retain) NSString *node;

@end
