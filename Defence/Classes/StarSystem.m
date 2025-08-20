//
//  StartField.m
//  Defence
//
//  Created by Daniel on 11/21/08.
//  Copyright 2008 BYU-I. All rights reserved.
//

#import "StarSystem.h"


@implementation StarSystem

@synthesize anArray;

CGRect viewableArea;

- (id)initWithFrame:(CGRect)frame {
	anArray = [[NSMutableArray alloc] initWithCapacity:1];
    if (self = [super initWithFrame:frame]) {
        // Initialization code
		
//		shipsInSystem[0] = [[EnemyShip alloc] initWithImage:[UIImage imageNamed:@"GreenDonught.png"] AndAtPoint:CGPointMake(0.0, 0.0)];
		numberOfShips =0;
		
		starGroupFast[0] = CGPointMake(arc4random() % (320),arc4random() % (480));
		starGroupFast[1] = CGPointMake(arc4random() % (320),arc4random() % (480));
		starGroupFast[2] = CGPointMake(arc4random() % (320),arc4random() % (480));
		starGroupFast[3] = CGPointMake(arc4random() % (320),arc4random() % (480));
		starGroupFast[4] = CGPointMake(arc4random() % (320),arc4random() % (480));
		starGroupFast[5] = CGPointMake(arc4random() % (320),arc4random() % (480));
		starGroupFast[6] = CGPointMake(arc4random() % (320),arc4random() % (480));
		
							   
									   
									   
		starGroupSlow[0] = CGPointMake(arc4random() % (320),arc4random() % (480));
		starGroupSlow[1] = CGPointMake(arc4random() % (320),arc4random() % (480));
		starGroupSlow[2] = CGPointMake(arc4random() % (320),arc4random() % (480));
		starGroupSlow[3] = CGPointMake(arc4random() % (320),arc4random() % (480));
		starGroupSlow[4] = CGPointMake(arc4random() % (320),arc4random() % (480));																																																  
		starGroupSlow[5] = CGPointMake(arc4random() % (320),arc4random() % (480));
		starGroupSlow[6] = CGPointMake(arc4random() % (320),arc4random() % (480));
						
		
		/*
		 
		 Planet			Distance           Mass				Time for 1			Hours
						from               of Planet		Orbit              
						Sun               (x10 ^22 kg)		of Sun
						(million km)						(days)       
		 
		 Mercury            58              33.0             88.0				2212
		 
		 Venus              108             487              224.7        
		 
		 Earth              150             598             365.2         
		 
		 Mars               228             64.2            687.0         
		 
		 Jupiter            778            190,000          4332          
		 
		 Saturn             1,429          56,900           10760 
		 
		 Uranus             2,871          8,690            30700         
		 
		 Neptune            4,504          10,280           60200         
		 
		 Pluto              5,913          1.49             90600 
		 
		 
		 Planet      Astronomical      Classroom        Millions of      Millions of
						Units*       Scale (in cm)      Kilometers          Miles
		 
		 Mercury         0.4               4               57.9               36
		 
		 Venus           0.7               7              108.2               67
		 
		 Earth           1.0              10              149.6               93
		 
		 Mars            1.5              15              227.9              142
		 
		 asteroids**     2.8              28              418.9              257
		 
		 Jupiter         5.2              52              778.3              485
		 
		 Saturn          9.5              95            1,427.0              890
		 
		 Uranus         19.2             192            2,869.6             1780
		 
		 Neptune        30.1             301            4,496.6             2810
		 
		 Pluto          39.5             395            5,900               3670
		 
		 */
		
		aGroupOfPlanets[0] = [[Planet alloc] initWithImage:[UIImage imageNamed:@"Planet2.png"] AndAtPoint:CGPointMake(0.0,579) andOrbitTime:2112];
		aGroupOfPlanets[1] = [[Planet alloc] initWithImage:[UIImage imageNamed:@"Planet2.png"] AndAtPoint:CGPointMake(0.0,1082) andOrbitTime:5457];
		aGroupOfPlanets[2] = [[Planet alloc] initWithImage:[UIImage imageNamed:@"Planet1.png"] AndAtPoint:CGPointMake(0.0,1496) andOrbitTime:8760];
		aGroupOfPlanets[3] = [[Planet alloc] initWithImage:[UIImage imageNamed:@"Planet1.png"] AndAtPoint:CGPointMake(0.0,2279) andOrbitTime:16488];
		numberOfPlanets = 4;
		[self setBackgroundColor:[UIColor clearColor]];
		
		Time =0;
		viewableArea = CGRectMake(0.0, 579.0, 320.0, 480.0);
		shouldUpdatePosition=YES;
		//NSTimer *timer = [NSTimer scheduledTimerWithTimeInterval:1.0/30.0 target:self selector:@selector(drawRect:) userInfo:nil repeats:YES];
    }
    return self;
}

- (void)touchesBegan:(NSSet *)touches withEvent:(UIEvent *)event{
	NSLog(@"the screen was touched!");
	NSEnumerator *enumerator = [touches objectEnumerator];
	UITouch *aTouch;
	CGRect imageRect;
	while ((aTouch = [enumerator nextObject])) {
	for(int i =0; i< numberOfPlanets; i++){
		Planet *aPlanet = aGroupOfPlanets[i];
		UIImage *aImage = [aPlanet thePlanet];
		CGPoint aLocation = [aPlanet getLocationWIthTime:Time];
		imageRect.origin = CGPointMake(aLocation.x - viewableArea.origin.x,aLocation.y - viewableArea.origin.y);
		
		imageRect.size.width = aImage.size.width/2;
		imageRect.size.height = aImage.size.height/2;
		
			if(CGRectContainsPoint(imageRect,  [aTouch locationInView:self] )){
				NSLog(@"oh no!");
				
				[self bringPlanetScreenupFromPlanet: aPlanet];
			}
		
		}
		
	}
}

-(void) bringPlanetScreenupFromPlanet:(Planet *) aPlanet{
	shouldUpdatePosition = NO;
	xDelta = 0;
	yDelta = 0;
	
}

+(CGPoint)getPlayerPosition{
	MESSAGE(@"%f %f",viewableArea.origin.x+160, viewableArea.origin.y+240);
	return CGPointMake(viewableArea.origin.x+160, viewableArea.origin.y+240);
}

-(void)updateDustMotionX:(int)changeInX andY:(int) changeInY{
	for(int i=0; i<7; i++){
		starGroupFast[i].x-= changeInX/1.5;
		starGroupFast[i].y-= changeInY/1.5;
		starGroupSlow[i].x-= changeInX/2;
		starGroupSlow[i].y-= changeInY/2;
		
		if(starGroupSlow[i].x >320 || starGroupSlow[i].x <0){
			starGroupSlow[i].x = 320 - starGroupSlow[i].x;
			starGroupSlow[i].y = arc4random() % (480);
		}
		if(starGroupFast[i].x >320 || starGroupFast[i].x <0){
			starGroupFast[i].x = 320 - starGroupFast[i].x;
			starGroupFast[i].y = arc4random() % (480);
		}
		if(starGroupFast[i].y >480 || starGroupFast[i].y <0){
			starGroupFast[i].y = 480 - starGroupFast[i].y;
			starGroupFast[i].x = arc4random() % (320);
		}
		if(starGroupSlow[i].y >480 || starGroupSlow[i].y <0){
			starGroupSlow[i].y = 480 - starGroupSlow[i].y;
			starGroupSlow[i].x = arc4random() % (320);
		}
	}
	//MESSAGE(@"redrawing");
}


- (void)drawRect:(CGRect)rect {
    // Drawing code
	//MESSAGE(@"drawing");
	CGContextRef context = UIGraphicsGetCurrentContext();

	
	

	
	CGContextSetRGBStrokeColor(context, 1.0, 1.0, 1.0, 0.8);
	CGContextSetRGBFillColor(context, 0.0, 0.0, 1.0, 0.8);
	CGContextSetLineWidth(context, 1.0);
	//draw the speaks that show movement.
	for(int i=0; i<7; i++){
		CGContextAddArc(context, starGroupFast[i].x,starGroupFast[i].y , 1, 0, 1, 1);
		CGContextStrokePath(context);
		CGContextAddArc(context, starGroupSlow[i].x,starGroupSlow[i].y , 1, 0, 3.14, 1);
		CGContextStrokePath(context);
	}
	
	
	//draw the sun.
	
	CGPoint sunPoint = CGPointMake(0 - viewableArea.origin.x,0 - viewableArea.origin.y);
	
	CGContextSetRGBStrokeColor(context,1.0, 1.0, 0.0, 1.0);
	CGContextSetRGBFillColor(context, 1.0, 1.0, 0.0, 1.0);
	CGContextSetLineWidth(context, 2.0);
	CGContextAddArc(context, sunPoint.x/15 + 160,sunPoint.y/15 + 240, 7.0, 0, 6.28, 0);
	CGContextStrokePath(context);
	
	
	//draw Planets that are in the viewing area.
	CGContextSetRGBStrokeColor(context,0.0, 0.0, 1.0, 1.0);
	CGContextSetRGBFillColor(context, 0.0, 0.0, 1.0, 1.0);
	CGContextSetLineWidth(context, 1.0);
	CGRect imageRect;
	for(int i =0; i< numberOfPlanets; i++){
		Planet *aPlanet = aGroupOfPlanets[i];
		UIImage *aImage = [aPlanet thePlanet];
		CGPoint aLocation = [aPlanet getLocationWIthTime:Time];
		imageRect.origin = CGPointMake(aLocation.x - viewableArea.origin.x,aLocation.y - viewableArea.origin.y);
		MESSAGE(@"location is x = %f y = %f",imageRect.origin.x, imageRect.origin.y);
		imageRect.size.width = aImage.size.width/2;
		imageRect.size.height = aImage.size.height/2;
		CGContextDrawImage(context, imageRect, [aImage CGImage]);
		
		CGContextAddArc(context,  imageRect.origin.x/15 + 160,imageRect.origin.y/15 + 240, 4.0, 0, 6.28, 0);
		CGContextStrokePath(context);
		CGContextAddArc(context, imageRect.origin.x/15 + 160,imageRect.origin.y/15 + 240, 1, 0, 6.28, 0);
		CGContextStrokePath(context);
		
	}
	
	//draw the ships that are in the viewing area.
	CGContextSetRGBStrokeColor(context,0.0, 1.0, 0.0, 1.0);
	CGContextSetRGBFillColor(context, 0.0, 1.0, 0.0, 1.0);
	CGContextSetLineWidth(context, 1.0);
	
	for(int i=0; i<numberOfShips; i++){
		EnemyShip *aShip = shipsInSystem[i];
		CGPoint aShipLoaction =  [aShip getLocation];
		
		
		UIImage *aImage = [aShip theShip];
		imageRect.origin = CGPointMake(aShipLoaction.x - viewableArea.origin.x,aShipLoaction.y - viewableArea.origin.y);
		MESSAGE(@"location is x = %f y = %f",imageRect.origin.x, imageRect.origin.y);
		imageRect.size.width = aImage.size.width/2;
		imageRect.size.height = aImage.size.height/2;
		CGContextDrawImage(context, imageRect, [aImage CGImage]);
		
		
		imageRect.origin = CGPointMake(aShipLoaction.x - viewableArea.origin.x,aShipLoaction.y - viewableArea.origin.y);
		
		CGContextAddArc(context,imageRect.origin.x/15 + 160,imageRect.origin.y/15 + 240, 2.0, 0, 6.28, 0);
		CGContextStrokePath(context);
	}
}

-(void)updateScreenPositionX:(int)changeInX andY:(int) changeInY{
	viewableArea.origin.x += changeInX; 
	viewableArea.origin.y += changeInY;
}

- (void)accelerometer:(UIAccelerometer *)accelerometer didAccelerate:(UIAcceleration *)acceleration{
	if(shouldUpdatePosition){
		Time += 1.0;
		if(acceleration.z >-0.9){
			
			if(xDelta >15){
				xDelta = 15;
			} else if(yDelta >15){
				yDelta = 15;
			}if(xDelta <-15){

				xDelta = -15;
			}else if(yDelta <-15){
				yDelta = -15;
			}
			
			xDelta += (-acceleration.x)/3.0;
			yDelta += (acceleration.y)/3.0;
			
		}
		[self updateDustMotionX:xDelta/3.0 andY:yDelta/3.0];
		[self updateScreenPositionX:xDelta/3.0 andY:yDelta/3.0];
		//MESSAGE(@"updataing field");
		if(((int)Time) % 2 == 1){
			[self setNeedsDisplay];
		}
	}
}


- (void)dealloc {
    [super dealloc];
}


@end
