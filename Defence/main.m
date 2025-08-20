//
//  main.m
//  Defence
//
//  Created by Daniel on 11/10/08.
//  Copyright BYU-I 2008. All rights reserved.
//

#import <UIKit/UIKit.h>

int main(int argc, char *argv[]) {
    
    NSAutoreleasePool * pool = [[NSAutoreleasePool alloc] init];
    int retVal = UIApplicationMain(argc, argv, nil, nil);
    [pool release];
    return retVal;
}


void doNothing(NSString* message, ...){}