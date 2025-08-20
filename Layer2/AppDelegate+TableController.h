//
//  AppDelegate+TableController.h
//  Layer2
//
//  Created by Daniel Barney on 5/11/11.
//  Copyright 2011 student. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "Layer2AppDelegate.h"


@interface Layer2AppDelegate (TableController) <NSTableViewDelegate,NSTableViewDataSource>


-(IBAction)selectRow:(id)sender;
-(IBAction)changeProductionTime:(id)sender;
-(IBAction)changeInturruptTime:(id)sender;

-(IBAction)Go:(id)sender;
-(IBAction)Stop:(id)sender;


-(IBAction)New:(id)sender;
-(IBAction)Delete:(id)sender;


-(IBAction)setCreationScript:(id)sender;
-(IBAction)setDeletionScript:(id)sender;
-(IBAction)setPriorityScript:(id)sender;
-(IBAction)setCanCreateScript:(id)sender;
@end
