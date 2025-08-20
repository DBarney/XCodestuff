//
//  TestNumber.h
//  Idea Test
//
//  Created by Daniel on 7/25/09.
//  Copyright 2009 BYU-I. All rights reserved.
//

#import <Cocoa/Cocoa.h>


@interface TestNumber : NSObject {
	id one;
	
	int two;
	
	double three;
	
	char four;
	short five;
	long six;
	long long seven;
	
	unsigned int eight;
	unsigned char nine;
	unsigned short ten;
	unsigned long eleven;
	unsigned long long twelve;
	
	float thirteen;
	
}
@property (nonatomic, retain) id one;
@property (nonatomic) int two;
@property (nonatomic) double three;
@property (nonatomic) char four;
@property (nonatomic) short five;
@property (nonatomic) long six;
@property (nonatomic) long long seven;
@property (nonatomic) unsigned int eight;
@property (nonatomic) unsigned char nine;
@property (nonatomic) unsigned short ten;
@property (nonatomic) unsigned long eleven;
@property (nonatomic) unsigned long long twelve;
@property (nonatomic) float thirteen;

-(void)hello;
@end
