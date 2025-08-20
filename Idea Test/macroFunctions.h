/*
 *  macroFunctions.h
 *  Idea Test
 *
 *  Created by Daniel on 7/28/09.
 *  Copyright 2009 BYU-I. All rights reserved.
 *
 */

#define GenerateGetterAndSetter(type,nameType)\
type holderGet ## nameType( id self, SEL _cmd){\
	NSAutoreleasePool * pool = [[NSAutoreleasePool alloc] init];\
	MESSAGE(@"inside of holder get a variable '%@'",NSStringFromSelector(_cmd));\
	NSObject *alterable = getVariable(self, "alterable");\
	NSObject *snapShot = getVariable(self, "snapShot");\
	id objectToSend = nil;\
	if(alterable != nil){\
		MESSAGE(@"alterable exists %@",alterable);\
		if(hasChanged(alterable, _cmd)){\
			MESSAGE(@"has chanded");\
			objectToSend = alterable;\
		}else{\
			MESSAGE(@"has not changed");\
			objectToSend = snapShot;\
		}\
	}else {\
		if(snapShot == nil){\
			MESSAGE(@"snapShot has not been taken");\
			snapShot = [getVariable(self, "changing") base];\
			setVariable(self, "snapShot", snapShot);\
		}\
		objectToSend = snapShot;\
	}\
	[pool release];\
	return ((type (*)(id, SEL)) objc_msgSend)(objectToSend,_cmd);\
}\
\
void holderSet ## nameType( id self, SEL _cmd, type data){\
	NSAutoreleasePool * pool = [[NSAutoreleasePool alloc] init];\
	MESSAGE(@"inside of holder set a variable '%@'",NSStringFromSelector(_cmd));\
	NSObject *snapShot = getVariable(self, "snapShot");\
	if(snapShot == nil){\
		MESSAGE(@"no snapShot aquired, getting a reference to the 'changable' one");\
		snapShot = [getVariable(self, "changing") base];\
		setVariable(self, "snapShot", snapShot);\
	}\
	NSObject * alterable = getVariable(self, "alterable");\
	if(alterable == nil){\
		MESSAGE(@"no alterable aquired getting new one");\
		Class aClass = getVariable(self, "classToUse");\
		alterable = [aClass getPooledVariable];\
		MESSAGE(@"###### recieved new alterable %@",alterable);\
		MESSAGE(@"inited? %@",alterable);\
		setVariable(self, "alterable", alterable);\
	}\
	setChanged(alterable, _cmd,YES);\
	MESSAGE(@"have set changed");\
	((void (*) (id, SEL, type))objc_msgSend)(alterable,_cmd,data);\
	[pool release];\
}\

GenerateGetterAndSetter(id, Id);

GenerateGetterAndSetter(char, Char);
GenerateGetterAndSetter(short, Short);
GenerateGetterAndSetter(int, Int);
GenerateGetterAndSetter(long , Long);
GenerateGetterAndSetter(long long,LongLong);

GenerateGetterAndSetter(unsigned char, UChar);
GenerateGetterAndSetter(unsigned short, UShort);
GenerateGetterAndSetter(unsigned int, UInt);
GenerateGetterAndSetter(unsigned long, ULong);
GenerateGetterAndSetter(unsigned long long, ULongLong);

GenerateGetterAndSetter(double,  Double);
GenerateGetterAndSetter(float, Float);
GenerateGetterAndSetter(BOOL, Boolean);

