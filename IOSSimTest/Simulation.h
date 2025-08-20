//
//  Simulation.h
//  IOSSimTest
//
//  Created by Daniel Barney on 8/3/10.
//  Copyright 2010 student. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "Threadable.h"


@interface Simulation : NSObject <EngineDelegate>{
	
	Call* running;
}
+(void)go;

@end
