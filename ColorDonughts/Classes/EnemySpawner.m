//
//  EnemySpawner.m
//  Defence
//
//  Created by Daniel on 11/13/08.
//  Copyright 2008 BYU-I. All rights reserved.
//

#import "EnemySpawner.h"
#import "EnemyOnPath.h"
#import "EnemyRandomDirection.h"
#import "DefenceAppDelegate.h"
#import "RotatingPlayer.h"


@implementation EnemySpawner
NSTimer *timer;

NSMutableArray *enemies;

@synthesize TheScreen;

-(id) initWithTimeInterval:(int)interval onview:(UIView*)gameScreen{
	if(self = [super init]){
		enemies = [[NSMutableArray alloc] initWithCapacity:1];
		TheScreen = gameScreen;
		[TheScreen setSpawner:self];
		
		
		EnemyRandomDirection *lightPurple = [[EnemyRandomDirection alloc] initAtPoint:CGPointMake(160.0, 240.0) withGroup: enemies andPicture:@"LightPurpleDonught"];
		EnemyRandomDirection *neonPurple = [[EnemyRandomDirection alloc] initAtPoint:CGPointMake(160.0, 240.0) withGroup: enemies andPicture:@"NeonPurpleDonught"];
		EnemyRandomDirection *orange = [[EnemyRandomDirection alloc] initAtPoint:CGPointMake(160.0, 240.0) withGroup: enemies andPicture:@"OrangeDonught"];
		EnemyRandomDirection *red = [[EnemyRandomDirection alloc] initAtPoint:CGPointMake(160.0, 240.0) withGroup: enemies andPicture:@"RedDonught"];
		EnemyRandomDirection *yellow = [[EnemyRandomDirection alloc] initAtPoint:CGPointMake(160.0, 240.0) withGroup: enemies andPicture:@"YellowDonught"];
		EnemyRandomDirection *blue = [[EnemyRandomDirection alloc] initAtPoint:CGPointMake(160.0, 240.0) withGroup: enemies andPicture:@"BlueDonught"];
		EnemyRandomDirection *green = [[EnemyRandomDirection alloc] initAtPoint:CGPointMake(160.0, 240.0) withGroup: enemies andPicture:@"GreenDonught"];
		EnemyRandomDirection *teal = [[EnemyRandomDirection alloc] initAtPoint:CGPointMake(160.0, 240.0) withGroup: enemies andPicture:@"TealDonught"];
		
		
		[TheScreen addSubview:lightPurple];
		[TheScreen addSubview:neonPurple];
		[TheScreen addSubview:orange];
		[TheScreen addSubview:red];
		[TheScreen addSubview:yellow];
		[TheScreen addSubview:blue];
		[TheScreen addSubview:green];
		[TheScreen addSubview:teal];
		
		//timer = [NSTimer scheduledTimerWithTimeInterval:1 target:self selector:@selector(myTimerFireMethod:) userInfo:nil repeats:YES];
		
		//[TheScreen addSubview:[[RotatingPlayer alloc] initialize]];
		MESSAGE(@"started adding enemies");
		
	}
	return self;
}

-(NSMutableArray*) getEnemies{
	return enemies;
}

- (void)myTimerFireMethod:(NSTimer*)theTimer{
	EnemyRandomDirection *enem = [EnemySpawner generateRandomDirectionalEnemy];
	[TheScreen addSubview:enem];
	[enemies addObject: enem];
	//[enem release];
	//MESSAGE(@"adding another enemy");
}

+(EnemyRandomDirection*)generateRandomDirectionalEnemy{
	return [[EnemyRandomDirection alloc] initAtPoint:CGPointMake(160.0, 240.0) withGroup: enemies];
}

+(EnemyOnPath*)generatePathEnemy {
	EnemyOnPath *newEnemy = [[EnemyOnPath alloc] initAtPoint:CGPointMake(25.0,0) WithPath:[PathOfEnemies GenerateTestData]];	
	return newEnemy;
}

@end
