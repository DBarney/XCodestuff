//
//  StatsPackage.h
//  Layer2
//
//  Created by Daniel Barney on 5/11/11.
//  Copyright 2011 student. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "ResourceState.h"


@interface StatsPackage : NSObject {
@private
	NSMutableDictionary *stats;
	long entryCount;
    
}

-(void)registerNewResource:(ResourceState*)resource;
-(void)registerNode:(Node*) aNode;
-(void)registerNodeName:(Node*)aNode;

-(void)resource:(ResourceState*)resource hasBecomeBusyWith:(Node*)state;
-(void)resourceIsInProgress:(ResourceState*)resource;
-(void)resourceIsDone:(ResourceState*)resource;
-(void)resourceWasDestroyed:(ResourceState*)resource;

-(void)cycleDone;
-(void)finish;

+(StatsPackage*)stats;

@end
