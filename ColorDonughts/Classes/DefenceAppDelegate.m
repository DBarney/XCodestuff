//
//  DefenceAppDelegate.m
//  Defence
//
//  Created by Daniel on 11/10/08.
//  Copyright BYU-I 2008. All rights reserved.
//

#import "DefenceAppDelegate.h"

#import "EnemySpawner.h"

@implementation DefenceAppDelegate

@synthesize window;


- (void)applicationDidFinishLaunching:(UIApplication *)application {    
	
	[[UIApplication sharedApplication] setStatusBarHidden:YES];
	UIImageView *theBackground = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"StarfieldTest.png"]];
	//CGRect aRect = [theBackground frame];
	//[theBackground setFrame:CGRectMake(-160, -240, aRect.size.width,aRect.size.height)];
	GameScreen *screen = [[GameScreen alloc] initWithFrame:	window.frame];
	//[screen addSubview:theBackground];

	[[EnemySpawner alloc]initWithTimeInterval:0 onview:screen];
	[window addSubview:screen];
	[window makeKeyAndVisible];
}

- (void) fadeIn {
	[UIView beginAnimations:nil context:NULL];
	[UIView setAnimationDuration:.5];
	[UIView setAnimationTransition:UIViewAnimationTransitionNone forView:fade cache:YES];
	[UIView setAnimationDelegate:self];
	[UIView setAnimationDidStopSelector:@selector(fadeOut)];
	fade.alpha = 1.0;
	
	[UIView commitAnimations];
	
}
- (void) fadeOut {
	[UIView beginAnimations:nil context:NULL];
	[UIView setAnimationDuration:.5];
	[UIView setAnimationTransition:UIViewAnimationTransitionNone forView:fade cache:YES];
	[UIView setAnimationDelegate:self];
	[UIView setAnimationDidStopSelector:@selector(fadeIn)];
	fade.alpha = 0.0;
	
	[UIView commitAnimations];
	
}

- (void) transDown {
	[UIView beginAnimations:nil context:NULL];
	[UIView setAnimationDuration:.5];
	[UIView setAnimationTransition:UIViewAnimationTransitionNone forView:translate cache:YES];
	[UIView setAnimationDelegate:self];
	[UIView setAnimationDidStopSelector:@selector(tansUp)];
	translate.transform = CGAffineTransformMakeTranslation(0.0, 100.0);
	
	[UIView commitAnimations];
	
}
- (void) tansUp {
	[UIView beginAnimations:nil context:NULL];
	[UIView setAnimationDuration:.5];
	[UIView setAnimationTransition:UIViewAnimationTransitionNone forView:translate cache:YES];
	[UIView setAnimationDelegate:self];
	[UIView setAnimationDidStopSelector:@selector(transDown)];
	translate.transform = CGAffineTransformMakeTranslation(0.0,0.0);
	
	[UIView commitAnimations];
	
}


- (void) scaleIn {
	
	[UIView beginAnimations:nil context:NULL];
	[UIView setAnimationDuration:1.0];
	[UIView setAnimationTransition:UIViewAnimationTransitionNone forView:scale cache:YES];
	[UIView setAnimationDelegate:self];
	[UIView setAnimationDidStopSelector:@selector(scaleOut)];
	scale.transform = CGAffineTransformMakeScale(3.0f, 1.0f);
	
	[UIView commitAnimations];
}
	
- (void) scaleOut {
	
	[UIView beginAnimations:nil context:NULL];
	[UIView setAnimationDuration:1.0];
	[UIView setAnimationTransition:UIViewAnimationTransitionNone forView:scale cache:YES];
	[UIView setAnimationDelegate:self];
	[UIView setAnimationDidStopSelector:@selector(scaleIn)];
	
	scale.transform = CGAffineTransformMakeScale(1.0f, 3.0f);
	
	[UIView commitAnimations];
		
}
- (void) rotateLeft {
	[UIView beginAnimations:nil context:NULL];
	[UIView setAnimationDuration:2.0];
	[UIView setAnimationTransition:UIViewAnimationTransitionNone forView:rotate cache:YES];
	[UIView setAnimationDelegate:self];
	[UIView setAnimationDidStopSelector:@selector(rotateRight)];
	
	rotate.transform = CGAffineTransformMakeRotation(360.0);
	
	[UIView commitAnimations];
			
}
- (void) rotateRight {
	[UIView beginAnimations:nil context:NULL];
	[UIView setAnimationDuration:2.0];
	[UIView setAnimationTransition:UIViewAnimationTransitionNone forView:rotate cache:YES];
	[UIView setAnimationDelegate:self];
	[UIView setAnimationDidStopSelector:@selector(rotateLeft)];
	
	rotate.transform = CGAffineTransformMakeRotation(0.0);
	
	[UIView commitAnimations];
}


- (void)dealloc {
    [window release];
    [super dealloc];
}


@end
