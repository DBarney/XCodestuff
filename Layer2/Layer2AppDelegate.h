//
//  Layer2AppDelegate.h
//  Layer2
//
//  Created by Daniel Barney on 8/16/10.
//  Copyright 2010 student. All rights reserved.
//

#import <Cocoa/Cocoa.h>

@interface Layer2AppDelegate : NSObject <NSApplicationDelegate> {
    NSWindow *window;
}

@property (nonatomic,retain) IBOutlet NSTableView *table;
@property (assign) IBOutlet NSWindow *window;

@property (assign) IBOutlet NSTextField *displayName;
@property (assign) IBOutlet NSTextField *productionCost;
@property (assign) IBOutlet NSTextField *inturruptionCost;
@property (nonatomic,retain) IBOutlet NSTableView *requirements;



@property (assign) IBOutlet NSTextView *createScript;
@property (assign) IBOutlet NSTextView *destructScript;
@property (assign) IBOutlet NSTextView *thePriorityScript;
@property (assign) IBOutlet NSTextView *theCanCreateScript;

@end