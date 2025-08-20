//
//  EnemyDirectional.m
//  Defence
//
//  Created by Daniel on 11/14/08.
//  Copyright 2008 BYU-I. All rights reserved.
//

#import "EnemyRandomDirection.h"
#import <QuartzCore/CALayer.h>


@implementation EnemyRandomDirection

@synthesize groupThatIBelongTo;

-(id) initAtPoint:(CGPoint) aPoint withGroup:(NSMutableArray*)group andPicture:(NSString*) pictureName{
	
	groupThatIBelongTo = group;
	NSString *filePathString = [[NSBundle mainBundle] pathForResource:pictureName ofType:@"png"];
	UIImage *testImage = [[UIImage alloc] initWithContentsOfFile:filePathString];
	MESSAGE(@"adding...");
	
	shoudStopAnimating = NO;
	numberOfTimeChangesDirection = 0;
	xPosition = 0;
	 yPosition = 0;
	
	xEndPosition = 0;
	yEndPosition = 0;
	if(self = [super initWithFrame:CGRectMake(xPosition, xPosition, testImage.size.width, testImage.size.height)]){
		
		UIImageView *aView = [[UIImageView alloc] initWithImage:testImage];
		
		[self goToNextPoint];
		
    }

    return self;
}

-(BOOL) containsPoint:(CGPoint)aPoint{
	CALayer *aLayer = self.layer;
	if(CGRectContainsPoint([[aLayer presentationLayer] frame], aPoint)){
		MESSAGE(@"a enemy was touched!!!!");
		[self remove];
		return YES;
	}
	return NO;
	
}


-(void) remove{
	[self removeFromSuperview];
	MESSAGE(@"the nubmer of enemies in the group is : %i",[groupThatIBelongTo count]);
	shoudStopAnimating = YES;
	[groupThatIBelongTo removeObject:self];
}

- (float) getSlope {
	return ((float)xPosition - (float)xEndPosition)/((float)yPosition - (float)yEndPosition);
}
- (float) getSlopeForX {
	return ((float)xPosition - (float)xEndPosition);
}
- (float) getSlopeForY {
	return ((float)yPosition - (float)yEndPosition);
}

-(float) getNumberOfSecondsToWaitTillWall{
	
	float timeToTop = yPosition/([self getSlopeForY]);
	float timeToLeft = xPosition/([self getSlopeForX]);
	float timeToRight = (xPosition - 280)/([self getSlopeForX]);
	float timeToBottem = (yPosition - 440)/([self getSlopeForY]); 
	
	float bestOfTopBottem,bestOfRightLeft;	
	if(timeToTop >timeToBottem){
		bestOfTopBottem = timeToTop;
	}else{
		bestOfTopBottem = timeToBottem;
	}
	
	if(timeToLeft>timeToRight){
		bestOfRightLeft = timeToLeft;
	}else{
		bestOfRightLeft = timeToRight;
	}
	
	if(bestOfRightLeft < bestOfTopBottem){
		return bestOfRightLeft;
	}else{
		return bestOfTopBottem;
	}
}

-(float)calculateNewXPositionWithTime:(float)time{
	//MESSAGE(@"X time to wall : %f, at point : %f with slope : %f",time,[self getSlopeForX] * time,[self getSlopeForX]);
	return [self getSlopeForX] * time;
}

-(float)calculateNewYPositionWithTime:(float)time{
	//MESSAGE(@"Y time to wall : %f, at point : %f with slope : %f",time,[self getSlopeForY] * time,[self getSlopeForY]);
	return [self getSlopeForY] * time;
}

-(void)goToNextPoint{
	
	MESSAGE(@"some more things");
	[UIView beginAnimations:nil context:NULL];
	[UIView setAnimationTransition:UIViewAnimationTransitionNone forView:self cache:YES];
	[UIView setAnimationDelegate:self];
	[UIView setAnimationCurve:UIViewAnimationCurveLinear];
	[UIView setAnimationDidStopSelector:@selector(goToNextPoint)];  
	xPosition = xEndPosition;
	yPosition = yEndPosition;
	xEndPosition = (arc4random() % (280));
	yEndPosition = (arc4random() % (440));
	float timeToWall = [self getNumberOfSecondsToWaitTillWall];
	
	numberOfTimeChangesDirection++;
	xEndPosition = xPosition - [self calculateNewXPositionWithTime:timeToWall];
	yEndPosition = yPosition - [self calculateNewYPositionWithTime:timeToWall];
	[UIView setAnimationDuration:(timeToWall)*2];
	self.transform = CGAffineTransformMakeTranslation(xEndPosition ,yEndPosition );
	
	[UIView commitAnimations];
}



@end
