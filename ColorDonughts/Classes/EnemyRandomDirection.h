//
//  EnemyDirectional.h
//  Defence
//
//  Created by Daniel on 11/14/08.
//  Copyright 2008 BYU-I. All rights reserved.
//

#import <UIKit/UIKit.h>


@interface EnemyRandomDirection : UIView {
	
	int numberOfTimeChangesDirection;
	int xPosition;
	int yPosition;
	int xEndPosition;
	int yEndPosition;
	bool shoudStopAnimating;
	
	NSMutableArray *groupThatIBelongTo;
}
@property (nonatomic, retain) NSMutableArray *groupThatIBelongTo;

-(id) initAtPoint:(CGPoint) aPoint withGroup:(NSMutableArray*)group andPicture:(NSString*) pictureName;
-(BOOL) containsPoint:(CGPoint)aPoint;

@end
