//
//  main.m
//  SystemWithCoreData
//
//  Created by Daniel on 8/17/09.
//  Copyright BYU-I 2009. All rights reserved.
//

#import <UIKit/UIKit.h>

int main(int argc, char *argv[]) {
    
    NSAutoreleasePool * pool = [[NSAutoreleasePool alloc] init];
    int retVal = UIApplicationMain(argc, argv, nil, nil);
    [pool release];
    return retVal;
}

void doNothing(NSString* message, ...){}