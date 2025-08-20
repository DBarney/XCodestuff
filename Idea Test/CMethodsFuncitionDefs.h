/*
 *  CMethodsFuncitionDefs.h
 *  Idea Test
 *
 *  Created by Daniel on 8/4/09.
 *  Copyright 2009 BYU-I. All rights reserved.
 *
 */

#define BOOLNAME_STRING @"_HAS_CHANGED_FLAG"
#define BOOLNAME_STRING_FORMAT @"%@_HAS_CHANGED_FLAG"
#define BOOLNAME_CSTRING_FORMAT @"%s_HAS_CHANGED_FLAG"

#define CLASS_GENERATED_HOLDER_STRING @"_THREAD_SAFE_OBJECT"
#define CLASS_GENERATED_HOLDER_STRING_FORMAT @"%@_THREAD_SAFE_OBJECT"
#define CLASS_GENERATED_HOLDER_CSTRING_FORMAT @"%_THREAD_SAFE_OBJECT"

#define CLASS_GENERATED_DATA_STRING @"_DATA"
#define CLASS_GENERATED_DATA_STRING_FORMAT @"%@_DATA"
#define CLASS_GENERATED_DATA_CSTRING_FORMAT @"%s_DATA"

#define CLASS_GENERATED_POINTER_STRING @"_HOLDER"
#define CLASS_GENERATED_POINTER_STRING_FORMAT @"%@_HOLDER"
#define CLASS_GENERATED_POINTER_CSTRING_FORMAT @"%s_HOLDER"

#define DATA_HOLDER_COMBO @"_THREAD_SAFE_OBJECT_DATA"

id allocateSetUpObject (id self, SEL _cmd);
void setChangeable ( id self, SEL _cmd, id newValue);
id customInit ( id self, SEL _cmd);
id nothing (id self, SEL _cmd);

BOOL hasChanged ( id self, SEL _cmd);
void setChanged ( id self, SEL _cmd, BOOL newValue);
void commitChanges ( id self, SEL _cmd);

void setVariable(id self, const char *varName, id newValue);
id getVariable(id self, const char *varName);
void setClass(id self, SEL _cmd, Class classType);

void deallocHolder(id self, SEL _cmd);

id ret(id self, SEL _cmd);
id rel(id self, SEL _cmd);

id allocateOrGetFromPool(id self, SEL _cmd);
void deallocate(id self, SEL _cmd);
void destroyObject(id self, SEL _cmd);

#import "macroFunctions.h"
#import "CaseStatements.h"


void discard( id self, SEL _cmd);
id copy( id self, SEL _cmd);
