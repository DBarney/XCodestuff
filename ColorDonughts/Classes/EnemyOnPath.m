//
//  Enemy.m
//  Defence
//
//  Created by Daniel on 11/13/08.
//  Copyright 2008 BYU-I. All rights reserved.
//

#import "EnemyOnPath.h"


@implementation EnemyOnPath

PathOfEnemies *pathToUse;

-(id)initAtPoint:(CGPoint) point WithPath:(PathOfEnemies*)thePath{
	NSString *filePathString = [[NSBundle mainBundle] pathForResource:@"GreenDonught" ofType:@"png"];
	UIImage *testImage = [[UIImage alloc] initWithContentsOfFile:filePathString];
	pathToUse = thePath;
	if(self = [super initWithImage:testImage]){
		
		[self setFrame:CGRectMake(point.x, point.y, testImage.size.width, testImage.size.height)];
		
		
		[UIView beginAnimations:nil context:NULL];
		[UIView setAnimationDuration:.5];
		[UIView setAnimationTransition:UIViewAnimationTransitionNone forView:self cache:YES];
		[UIView setAnimationDelegate:self];
		[UIView setAnimationDidStopSelector:@selector(fadeOut)];
		self.alpha = 0.85;
		[self goToNextPoint];
		
		[UIView commitAnimations];
    }
	
	//[filePathString release];
	//[testImage release];
    return self;
}

-(void) remove{
	[self removeFromSuperview];
	[self release];
}

-(void)goToNextPoint{
	
	[UIView beginAnimations:nil context:NULL];
	[UIView setAnimationDuration:3];
	[UIView setAnimationTransition:UIViewAnimationTransitionNone forView:self cache:YES];
	[UIView setAnimationDelegate:self];
	[UIView setAnimationCurve:UIViewAnimationCurveLinear];
	if([pathToUse hasNextPoint]){
		[UIView setAnimationDidStopSelector:@selector(goToNextPoint)];
	}else{
		[UIView setAnimationDidStopSelector:@selector(remove)];
	}
	CGPoint aPoint = [pathToUse getNextPoint];
	MESSAGE(@"the point is : %f %f",aPoint.x,aPoint.y);
	self.transform = CGAffineTransformMakeTranslation(aPoint.x,aPoint.y);
	
	[UIView commitAnimations];
}

- (void) fadeIn {
	[UIView beginAnimations:nil context:NULL];
	[UIView setAnimationDuration:.70];
	[UIView setAnimationTransition:UIViewAnimationTransitionNone forView:self cache:YES];
	[UIView setAnimationDelegate:self];
	[UIView setAnimationDidStopSelector:@selector(fadeOut)];
	self.alpha = 0.85;
	
	[UIView commitAnimations];
	
}
- (void) fadeOut {
	[UIView beginAnimations:nil context:NULL];
	[UIView setAnimationDuration:.35];
	[UIView setAnimationTransition:UIViewAnimationTransitionNone forView:self cache:YES];
	[UIView setAnimationDelegate:self];
	[UIView setAnimationDidStopSelector:@selector(fadeIn)];
	self.alpha = 0.5;
	
	[UIView commitAnimations];
	
}


- (void)drawRect:(CGRect)rect {
    // Drawing code
}




- (void)dealloc {
    [super dealloc];
}


@end
