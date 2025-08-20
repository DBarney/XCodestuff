/*
 *  CaseStatements.h
 *  Idea Test
 *
 *  Created by Daniel on 7/27/09.
 *  Copyright 2009 BYU-I. All rights reserved.
 *
 */

/*
 c A char
 i An int
 s A short
 l A long l is treated as a 32-bit quantity on 64-bit programs.
 q A long long
 C An unsigned char
 I An unsigned int
 S An unsigned short
 L An unsigned long
 Q An unsigned long long
 f A float
 d A double
 B A C++ bool or a C99 _Bool
 v A void
 * A character string (char *)
 @ An object (whether statically typed or typed id)
 */
#define GENERATE_CASE(name,IMPName)\
IMP name(const char * type){\
	NSAutoreleasePool *aPool = [[NSAutoreleasePool alloc] init];\
	IMP theIMP = nil;\
	if(!strcmp(type, "d")){\
		MESSAGE(@"double");\
		theIMP = (IMP) IMPName ## Double;\
	}else  if(!strcmp(type, "f")){\
		MESSAGE(@"float");\
		theIMP = (IMP) IMPName ## Float;\
	}else  if(!strcmp(type, "B")){\
		MESSAGE(@"boolean");\
		theIMP = (IMP) IMPName ## Boolean;\
	}else  if(!strcmp(type, "c")){\
		MESSAGE(@"char");\
		theIMP = (IMP) IMPName ## Char;\
	}else if(!strcmp(type, "i")){\
		MESSAGE(@"int");\
		theIMP = (IMP) IMPName ## Int;\
	}else  if(!strcmp(type, "s")){\
		MESSAGE(@"short");\
		theIMP = (IMP) IMPName ## Short;\
	}else  if(!strcmp(type, "l")){\
		MESSAGE(@"long");\
		theIMP = (IMP) IMPName ## Long;\
	}else  if(!strcmp(type, "q")){\
		MESSAGE(@"long long");\
		theIMP = (IMP) IMPName ## LongLong;\
	}else  if(!strcmp(type, "C")){\
		MESSAGE(@"unsigned char");\
		theIMP = (IMP) IMPName ## UChar;\
	}else if(!strcmp(type, "I")){\
		MESSAGE(@"unsigned int");\
		theIMP = (IMP) IMPName ## UInt;\
	}else  if(!strcmp(type, "S")){\
		MESSAGE(@"unsigned short");\
		theIMP = (IMP) IMPName ## UShort;\
	}else  if(!strcmp(type, "L")){\
		MESSAGE(@"unsigned long");\
		theIMP = (IMP) IMPName ## ULong;\
	}else  if(!strcmp(type, "Q")){\
		MESSAGE(@"unsigned long long");\
		theIMP = (IMP) IMPName ## ULongLong;\
	}else  if(!strcmp(type, "@")){\
		MESSAGE(@"id");\
		theIMP = (IMP) IMPName ## Id;\
	}\
	[aPool release];\
	return theIMP;\
}\


GENERATE_CASE(getHolderIMPSetterForType,holderSet);
GENERATE_CASE(getHolderIMPGetterForType,holderGet);