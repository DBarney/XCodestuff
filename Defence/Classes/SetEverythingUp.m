//
//  EnemySpawner.m
//  Defence
//
//  Created by Daniel on 11/13/08.
//  Copyright 2008 BYU-I. All rights reserved.
//

#import "SetEverythingUp.h"
#import "DefenceAppDelegate.h"
#import "RotatingPlayer.h"


@implementation SetEverythingUp
NSTimer *timer;

NSMutableArray *enemies;

@synthesize TheScreen,aPlayer,aField;

-(id) initWithTimeInterval:(int)interval onview:(UIView*)gameScreen{
	if(self = [super init]){
		enemies = [[NSMutableArray alloc] initWithCapacity:1];
		TheScreen = gameScreen;
		[TheScreen setSpawner:self];
		//timer = [NSTimer scheduledTimerWithTimeInterval:1 target:self selector:@selector(myTimerFireMethod:) userInfo:nil repeats:YES];
		
		[[UIAccelerometer sharedAccelerometer] setUpdateInterval:(1.0 / 60.0)];
		[[UIAccelerometer sharedAccelerometer] setDelegate:self];
		
		aField = [[StarSystem alloc] initWithFrame:[TheScreen frame]];
		
		[TheScreen addSubview:aField];
		
		aPlayer = [[RotatingPlayer alloc] initialize];
		[TheScreen addSubview:aPlayer];

	
		MESSAGE(@"started adding enemies");
		
	}
	return self;
}

- (void)accelerometer:(UIAccelerometer *)accelerometer didAccelerate:(UIAcceleration *)acceleration{
		[aPlayer accelerometer:accelerometer didAccelerate:acceleration];
		[aField accelerometer:accelerometer didAccelerate:acceleration];
}

-(NSMutableArray*) getEnemies{
	return enemies;
}
@end
