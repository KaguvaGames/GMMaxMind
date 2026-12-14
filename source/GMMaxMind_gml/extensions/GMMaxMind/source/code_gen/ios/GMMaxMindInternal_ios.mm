// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMMaxMindInternal_ios.h"
#import "native/GMMaxMindInternal_exports.h"
#import <objc/runtime.h>


extern "C" const char* extOptGetString(char* _ext, char* _opt);

// Adapter: matches const signature expected by the C++ API
static const char* ExtOptGetString(const char* ext, const char* opt)
{
    return extOptGetString(const_cast<char*>(ext), const_cast<char*>(opt));
}

static BOOL GMIsSubclassOf(Class cls, Class base)
{
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        if (c == base) return YES;
    }
    return NO;
}

static void GMInjectSelectorsIntoSubclass(Class subclass, Class base)
{
    // Build set of methods already defined on subclass
    unsigned subCount = 0;
    Method *subList = class_copyMethodList(subclass, &subCount);

    CFMutableSetRef owned = CFSetCreateMutable(kCFAllocatorDefault, 0, NULL);
    for (unsigned i = 0; i < subCount; ++i) {
        CFSetAddValue(owned, method_getName(subList[i]));
    }

    // Walk base class methods
    unsigned baseCount = 0;
    Method *baseList = class_copyMethodList(base, &baseCount);

    for (unsigned i = 0; i < baseCount; ++i) {
        SEL sel = method_getName(baseList[i]);
        const char *name = sel_getName(sel);

        // Only inject extension selectors (methods prefixed with __EXT_NATIVE__)
        if (!name || strncmp(name, "__EXT_NATIVE__", 13) != 0) continue;

        // Add only if subclass doesn't already have it
        if (!CFSetContainsValue(owned, sel)) {
            IMP imp = method_getImplementation(baseList[i]);
            const char *types = method_getTypeEncoding(baseList[i]);
            if (class_addMethod(subclass, sel, imp, types)) {
                CFSetAddValue(owned, sel);
            }
        }
    }

    if (subList) free(subList);
    if (baseList) free(baseList);
    if (owned) CFRelease(owned);
}

@implementation GMMaxMindInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMMaxMindInternal class];

    for (int i = 0; i < num; ++i) {
        Class cls = classes[i];
        if (cls == base) continue;

        // We only care about direct or indirect subclasses
        if (GMIsSubclassOf(cls, base)) {
            GMInjectSelectorsIntoSubclass(cls, base);
        }
    }

    free(classes);

    gm::details::GMRTRunnerInterface ri{};
    ri.ExtOptGetString = &ExtOptGetString;
    GMExtensionInitialise(&ri, sizeof(ri));
}

- (double)__EXT_NATIVE__maxmind_open:(char*)path
{
    return __EXT_NATIVE__maxmind_open(path);
}
- (double)__EXT_NATIVE__maxmind_close:(double)db
{
    return __EXT_NATIVE__maxmind_close(db);
}
- (double)__EXT_NATIVE__maxmind_close_all
{
    return __EXT_NATIVE__maxmind_close_all();
}
- (double)__EXT_NATIVE__maxmind_is_valid:(double)db
{
    return __EXT_NATIVE__maxmind_is_valid(db);
}
- (double)__EXT_NATIVE__maxmind_open_count
{
    return __EXT_NATIVE__maxmind_open_count();
}
- (double)__EXT_NATIVE__maxmind_get_metadata:(double)db arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__maxmind_get_metadata(db, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__maxmind_lookup:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__maxmind_lookup(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
}
- (char*)__EXT_NATIVE__maxmind_lookup_json:(double)db arg1:(char*)ip
{
    return __EXT_NATIVE__maxmind_lookup_json(db, ip);
}
- (char*)__EXT_NATIVE__maxmind_get_value:(double)db arg1:(char*)ip arg2:(char*)path
{
    return __EXT_NATIVE__maxmind_get_value(db, ip, path);
}
- (char*)__EXT_NATIVE__maxmind_country_iso:(double)db arg1:(char*)ip
{
    return __EXT_NATIVE__maxmind_country_iso(db, ip);
}
- (char*)__EXT_NATIVE__maxmind_country_name:(double)db arg1:(char*)ip arg2:(char*)lang
{
    return __EXT_NATIVE__maxmind_country_name(db, ip, lang);
}
- (char*)__EXT_NATIVE__maxmind_country_json:(double)db arg1:(char*)ip arg2:(char*)lang
{
    return __EXT_NATIVE__maxmind_country_json(db, ip, lang);
}
- (double)__EXT_NATIVE__maxmind_last_error_code
{
    return __EXT_NATIVE__maxmind_last_error_code();
}
- (char*)__EXT_NATIVE__maxmind_last_error
{
    return __EXT_NATIVE__maxmind_last_error();
}
- (char*)__EXT_NATIVE__maxmind_get_version
{
    return __EXT_NATIVE__maxmind_get_version();
}
@end

