/*
 *  CMethods.h
 *  Idea Test
 *
 *  Created by Daniel on 7/25/09.
 *  Copyright 2009 BYU-I. All rights reserved.
 *
 */

#import "CMethodsFuncitionDefs.h"


#pragma mark functions for setting up custom thread safe objects
Class getDataClass(Class aClass){
	NSString *HolderClass = [NSString stringWithFormat:CLASS_GENERATED_HOLDER_STRING_FORMAT,aClass];
	return [NSClassFromString([NSString stringWithFormat:CLASS_GENERATED_DATA_STRING_FORMAT,HolderClass]) retain];
}

Class setUpAClass(Class aClass){
	NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
	MESSAGE(@"getting name of class %@",aClass);
	NSString *HolderClass = [NSString stringWithFormat:CLASS_GENERATED_HOLDER_STRING_FORMAT,aClass];
	NSString *dataClass = [NSString stringWithFormat:CLASS_GENERATED_DATA_STRING_FORMAT,HolderClass];
	NSString *changableHolder = [NSString stringWithFormat:CLASS_GENERATED_POINTER_STRING_FORMAT,dataClass];
	MESSAGE(@"doing the check!");
	Class aHolder = NSClassFromString(HolderClass);
	Class aDataClass;
	Class pointerHolder;
	if(aHolder == Nil){//Nil is for classes
		MESSAGE(@"Custom subclass does not exist.");
		
		aHolder = objc_allocateClassPair(aClass,[HolderClass UTF8String],0);
		aDataClass = objc_allocateClassPair(aClass,[dataClass UTF8String],0);
		pointerHolder = objc_allocateClassPair([PointerHolder class],[changableHolder UTF8String],0);
		
		unsigned int length;
		objc_property_t *allProperties = class_copyPropertyList(aClass, &length);
		
		MESSAGE(@"adding in IVARS");
		class_addIvar(aHolder, "changing" , sizeof(id), log2(sizeof(id)), "@");
		class_addIvar(aHolder, "snapShot" , sizeof(id), log2(sizeof(id)), "@");
		class_addIvar(aHolder, "alterable" , sizeof(id), log2(sizeof(id)), "@");
		class_addIvar(aHolder, "classToUse", sizeof(Class), log2(sizeof(Class)), "#");
		
		MESSAGE(@"adding in MESSAGES");
		class_addMethod(aHolder, NSSelectorFromString(@"init"),(IMP) customInit, "");
		class_addMethod(aHolder, NSSelectorFromString(@"setClass:"),(IMP) setClass, "#");
		class_addMethod(aHolder, NSSelectorFromString(@"setChangeable:"),(IMP) setChangeable, "@");
		class_addMethod(aHolder, NSSelectorFromString(@"update"),(IMP) commitChanges, "");
		class_addMethod(aHolder, NSSelectorFromString(@"refreshFromStore"),(IMP) discard, "");
		class_addMethod(aHolder, NSSelectorFromString(@"getAnotherThreadSafeReference"),(IMP) copy, "");
		class_addMethod(aHolder, NSSelectorFromString(@"getThreadSafeReference"),(IMP) nothing, "");
		class_addMethod(aHolder, NSSelectorFromString(@"dealloc"),(IMP) deallocHolder, "");
		
		class_addMethod(aDataClass, NSSelectorFromString(@"release"),(IMP) rel, "");
		class_addMethod(aDataClass, NSSelectorFromString(@"retain"),(IMP) ret, "");
		class_addMethod(aDataClass, NSSelectorFromString(@"dealloc"),(IMP) deallocate, "");
		class_addIvar(aDataClass, "poolClass", sizeof(Class), log2(sizeof(Class)), "#");
		
		MESSAGE(@"PROPERTIES:");
		
		for(int i = 0; i< length ; i++){
			objc_property_t property = allProperties[i];
			const char* name = property_getName(property);
			const char* attrs = property_getAttributes(property);
			char* type = malloc(2);
			type[0] = attrs[1];
			type[1] = 0;
			MESSAGE(@"\nname :'%s'\nattributes:'%s'\ntype: '%s'", name, attrs,type);
			
			NSString *varHasChanged = [NSString stringWithFormat:BOOLNAME_CSTRING_FORMAT,name];
			MESSAGE(@"bool name '%@'",varHasChanged);
			NSString *varGetter = [NSString stringWithFormat:@"%s",name];
			MESSAGE(@"getter name '%@'",varGetter);
			NSString *capsName = [varGetter capitalizedString];
			NSString *varSetter = [NSString stringWithFormat:@"set%@:",capsName];
			MESSAGE(@"setter name '%@'",varSetter);
			
			if(!class_addIvar(aDataClass, [varHasChanged UTF8String] , sizeof(BOOL), log2(sizeof(BOOL)), "B")){
				MESSAGE(@"unsucessful addition");
			}
			
			MESSAGE(@"type %s",type);
			IMP holderGetter = getHolderIMPGetterForType(type);
			IMP holderSetter = getHolderIMPSetterForType(type);
			class_addMethod(aHolder, NSSelectorFromString(varGetter), holderGetter, "");
			class_addMethod(aHolder, NSSelectorFromString(varSetter), holderSetter,type);
			
			free(type);
			
		}
		
		free(allProperties);
		
		objc_registerClassPair(aHolder);
		objc_registerClassPair(aDataClass);
		objc_registerClassPair(pointerHolder);
		
		
		Class metaClass = objc_getMetaClass([HolderClass UTF8String]);
		class_addMethod(metaClass, NSSelectorFromString(@"allocThreadSafe"), (IMP) allocateSetUpObject , "");
		class_addMethod(metaClass, NSSelectorFromString(@"alloc"), (IMP) allocateSetUpObject , "");	
		
		Class dataMetaClass = objc_getMetaClass([dataClass UTF8String]);
		class_addMethod(dataMetaClass, NSSelectorFromString(@"getPooledVariable"),(IMP) allocateOrGetFromPool, "");
		
	}	
	[pool release];
	return aHolder;
}

#pragma mark metaClass for the DATA class

int allocated;

id allocateOrGetFromPool(id self, SEL _cmd){
	Class thePool = NSClassFromString([NSString stringWithFormat:CLASS_GENERATED_POINTER_STRING_FORMAT,[self class]]);
	id newSelf = [thePool popOffUnusedObject];
	
	if(newSelf == nil){
		struct objc_super aSuper;
		aSuper.receiver = self;
		aSuper.class = [self superclass];
		newSelf = [self new];
		
		NSString *changableHolder = [NSString stringWithFormat:CLASS_GENERATED_POINTER_STRING_FORMAT,[self class]];
		Class theHolder = NSClassFromString(changableHolder);
		setVariable(newSelf, "poolClass", theHolder);
		
		allocated++;
		MESSAGE(@"generating new %@",newSelf);
	}else{
		MESSAGE(@"resetting a grabbed object %@",newSelf);
		
		NSString *className = [NSString stringWithFormat:@"%@",[newSelf class]];
		MESSAGE(className);
		className = [className stringByReplacingOccurrencesOfString:DATA_HOLDER_COMBO withString:@""];
		MESSAGE(className);
		unsigned int length;
		objc_property_t *allProperties = class_copyPropertyList(NSClassFromString(className), &length);
		MESSAGE(@"starting to commit %i",length);
		for(int i = 0; i< length; i++){
			objc_property_t prop = allProperties[i];
			const char* name = property_getName(prop);
			NSString *boolName = [NSString stringWithFormat:BOOLNAME_CSTRING_FORMAT,name];
			MESSAGE(@"name is %@",boolName);
			object_setInstanceVariable(newSelf, [boolName UTF8String], NO);
		}
		
		free(allProperties);
		
	}
	return newSelf;
}

#pragma mark pool methods for the DATA class

id rel(id self, SEL _cmd){
	struct objc_super aSuper;
	aSuper.receiver = self;
	aSuper.class = [self superclass];
	int retCount = [self retainCount]-1;
	objc_msgSendSuper(&aSuper,@selector(release));
	MESSAGE(@"@@@@@@@@@@@@ release count %i of %@",retCount,self);
	return self;
}

id ret(id self, SEL _cmd){
	struct objc_super aSuper;
	aSuper.receiver = self;
	aSuper.class = [self superclass];
	objc_msgSendSuper(&aSuper,@selector(retain));
	MESSAGE(@"############ retain  count %i of %@",[self retainCount],self);
	return self;
}

void deallocate(id self, SEL _cmd){
	MESSAGE(@"adding %@ to stack",self);
	//	[self retain];
	Class thePool = getVariable(self, "poolClass");
	[thePool pushUnusedObject:self];
}

void destroyObject(id self, SEL _cmd){
	struct objc_super aSuper;
	aSuper.receiver = self;
	aSuper.class = [self superclass];
	objc_msgSendSuper(&aSuper,@selector(dealloc));
}

#pragma mark getters and setters for the DATA class
BOOL getChangedFromName(id self, const char * name){
	BOOL value = NO;
	object_getInstanceVariable(self, name, (void ** ) &value);
	return value;
}

BOOL hasChanged ( id self, SEL _cmd){
	NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
	NSString *varName = NSStringFromSelector(_cmd);
	MESSAGE(@"going to check off of the SEL %@",varName);
	varName = [NSString stringWithFormat:BOOLNAME_STRING_FORMAT,varName];
	MESSAGE(@"checking var : '%@'",varName);
	BOOL value = getChangedFromName(self, [varName UTF8String]);
	[pool release];
	return value;
}

void setChanged ( id self, SEL _cmd, BOOL newValue){
	NSAutoreleasePool * pool = [[NSAutoreleasePool alloc] init];
	NSString *varName = NSStringFromSelector(_cmd);
	NSRange aRange = [varName rangeOfString:@":"];
	if(aRange.length >=1){
		MESSAGE(@"removing junk from var name %@",varName);
		aRange.length = 1;
		aRange.location = 3;
		NSString *first = [varName substringWithRange:aRange];
		aRange.length = [varName length]-5;
		aRange.location = 4;
		varName = [varName substringWithRange:aRange];
		varName = [NSString stringWithFormat:@"%@%@",[first lowercaseString],varName];
		//		[varName retain];
		
	}
	varName = [NSString stringWithFormat:BOOLNAME_STRING_FORMAT,varName];
	object_setInstanceVariable(self, [varName UTF8String] ,&newValue);
	MESSAGE(@"################# changed var : '%@'",varName);
	[pool release];
}



#pragma mark metaClass for the HOLDER class

id allocateSetUpObject (id self, SEL _cmd){
	NSAutoreleasePool *aPool = [[NSAutoreleasePool alloc] init];
	NSString *className = [NSString stringWithFormat:@"%@",[self class]];
	MESSAGE(@"class name %@",className);
	className = [className stringByReplacingOccurrencesOfString:CLASS_GENERATED_HOLDER_STRING withString:@""];
	MESSAGE(@"class name %@",className);
	Class aClass = objc_getClass([className UTF8String]);
	
	NSObject *newObject = class_createInstance(setUpAClass(aClass), 0);
	[newObject setClass:getDataClass(aClass)];
	MESSAGE(@"generating %@",newObject);
	[aPool release];
	return newObject;
}

#pragma mark methods for the HOLDER class

id customInit ( id self, SEL _cmd){
	NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
	
	
	NSString *changableHolder = [NSString stringWithFormat:CLASS_GENERATED_DATA_STRING_FORMAT,[self class]];
	changableHolder = [NSString stringWithFormat:CLASS_GENERATED_POINTER_STRING_FORMAT,changableHolder];
	
	Class theHolder = NSClassFromString(changableHolder);
	NSLog(@"allocating holder of class type %@",changableHolder);
	id holder = [[theHolder alloc] init];
	setVariable(self, "changing", [holder retain]);
	[pool release];
	return self;
}


id copy( id self, SEL _cmd){
	MESSAGE(@"making new copy of holder class %@",self);
	id newCopy = [[self class] alloc];
	id oldData = [getVariable(self, "changing") retain];
	
	
	setVariable(newCopy, "changing", oldData);
	setVariable(newCopy, "poolClass", getVariable(self, "poolClass"));
	setVariable(newCopy, "classToUse", getVariable(self, "classToUse"));
	return newCopy;
}

void deallocHolder(id self, SEL _cmd){
	discard(self, _cmd);
	id holder = getVariable(self, "changing");
	[holder release];
	destroyObject(self, _cmd);
}

void discard( id self, SEL _cmd){
	MESSAGE(@"\nresetting the changes that have been made");
	id snapShot = getVariable(self, "snapShot");
	id alterable = getVariable(self, "alterable");
	if(snapShot != nil){
		[snapShot release];
		setVariable(self, "snapShot", nil);
	}
	if(alterable != nil){
		[alterable release];
		setVariable(self, "alterable", nil);
	}
}

void commitChanges ( id self, SEL _cmd){
	NSAutoreleasePool * pool = [[NSAutoreleasePool alloc] init];
	MESSAGE(@"\ncommiting");
	id alterable = getVariable(self, "alterable");
	id snapShot = getVariable(self, "snapShot");
	id holder = getVariable(self, "changing");
	MESSAGE(@"getting alterable %@",alterable);
	if(alterable != nil){
		MESSAGE(@"it does exist");
		[alterable retain];
		/*
		 need to add in a loop that grabs data from the previous versions of the data or the snap shot
		 */
		
		unsigned int length;
		
		NSString *className = [NSString stringWithFormat:@"%@",[self class]];
		className = [className stringByReplacingOccurrencesOfString:CLASS_GENERATED_HOLDER_STRING withString:@""];
		
		objc_property_t *allProperties = class_copyPropertyList(NSClassFromString(className), &length);
		MESSAGE(@"starting to commit %i",length);
		for(int i = 0; i< length; i++){
			objc_property_t prop = allProperties[i];
			const char* name = property_getName(prop);
			NSString *boolName = [NSString stringWithFormat:BOOLNAME_CSTRING_FORMAT,name];
			MESSAGE(@"name is %@",boolName);
			id value;
			if(!getChangedFromName(alterable, [boolName UTF8String])){
				MESSAGE(@"commiting %s",name);
				object_getInstanceVariable(snapShot, name,(void ** ) &value);
				object_setInstanceVariable(alterable, name, value);
			}
		}
		
		free(allProperties);
		
		[holder setBase:alterable];
		[alterable release];
		[snapShot release];
	}
	setVariable(self, "alterable", nil);
	setVariable(self, "snapShot", nil);
	[pool release];
}

#pragma mark methods for the PointerHolder class

id getVariable(id self, const char *varName){
	NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
	id value;
	object_getInstanceVariable(self, varName, (void ** ) &value);
	MESSAGE(@"getting Variable %s %@",varName,value);
	[pool release];
	return value;
}

void setVariable(id self, const char *varName, id newValue){
	MESSAGE(@"setting variable %s %@",varName, newValue);
	object_setInstanceVariable(self, varName,newValue);
}

void setClass( id self, SEL _cmd, Class classType){
	MESSAGE(@"set class to be of type %@",classType);
	object_setInstanceVariable(self, "classToUse", classType);
}

void setChangeable ( id self, SEL _cmd, id newValue){
	id holder = [[PointerHolder alloc] init];
	[holder retain];
	[holder setBase:newValue];
	setVariable(self, "changing", holder);
}

#pragma mark filler function 

id nothing (id self, SEL _cmd){
	NEEDMESSAGE(@"called %@ on an object that has already been set up.",NSStringFromSelector(_cmd));
	return self;
}