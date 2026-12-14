// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMRtMidiInternal_ios.h"
#import "native/GMRtMidiInternal_exports.h"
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

@implementation GMRtMidiInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMRtMidiInternal class];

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

- (char*)__EXT_NATIVE__rtmidi_get_version
{
    return __EXT_NATIVE__rtmidi_get_version();
}
- (double)__EXT_NATIVE__rtmidi_get_api
{
    return __EXT_NATIVE__rtmidi_get_api();
}
- (char*)__EXT_NATIVE__rtmidi_get_api_name
{
    return __EXT_NATIVE__rtmidi_get_api_name();
}
- (char*)__EXT_NATIVE__rtmidi_get_last_error
{
    return __EXT_NATIVE__rtmidi_get_last_error();
}
- (double)__EXT_NATIVE__rtmidi_set_client_name:(char*)name
{
    return __EXT_NATIVE__rtmidi_set_client_name(name);
}
- (double)__EXT_NATIVE__rtmidi_shutdown
{
    return __EXT_NATIVE__rtmidi_shutdown();
}
- (double)__EXT_NATIVE__rtmidi_in_port_count
{
    return __EXT_NATIVE__rtmidi_in_port_count();
}
- (char*)__EXT_NATIVE__rtmidi_in_port_name:(double)index
{
    return __EXT_NATIVE__rtmidi_in_port_name(index);
}
- (double)__EXT_NATIVE__rtmidi_in_find_port:(char*)name_part
{
    return __EXT_NATIVE__rtmidi_in_find_port(name_part);
}
- (double)__EXT_NATIVE__rtmidi_out_port_count
{
    return __EXT_NATIVE__rtmidi_out_port_count();
}
- (char*)__EXT_NATIVE__rtmidi_out_port_name:(double)index
{
    return __EXT_NATIVE__rtmidi_out_port_name(index);
}
- (double)__EXT_NATIVE__rtmidi_out_find_port:(char*)name_part
{
    return __EXT_NATIVE__rtmidi_out_find_port(name_part);
}
- (double)__EXT_NATIVE__rtmidi_in_open:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__rtmidi_in_open(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__rtmidi_in_open_virtual:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__rtmidi_in_open_virtual(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__rtmidi_in_close:(double)handle
{
    return __EXT_NATIVE__rtmidi_in_close(handle);
}
- (double)__EXT_NATIVE__rtmidi_in_is_open:(double)handle
{
    return __EXT_NATIVE__rtmidi_in_is_open(handle);
}
- (char*)__EXT_NATIVE__rtmidi_in_get_name:(double)handle
{
    return __EXT_NATIVE__rtmidi_in_get_name(handle);
}
- (double)__EXT_NATIVE__rtmidi_in_ignore_types:(double)handle arg1:(double)sysex arg2:(double)timing arg3:(double)active_sensing
{
    return __EXT_NATIVE__rtmidi_in_ignore_types(handle, sysex, timing, active_sensing);
}
- (double)__EXT_NATIVE__rtmidi_in_set_callback:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__rtmidi_in_set_callback(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__rtmidi_out_open:(double)index
{
    return __EXT_NATIVE__rtmidi_out_open(index);
}
- (double)__EXT_NATIVE__rtmidi_out_open_virtual:(char*)port_name
{
    return __EXT_NATIVE__rtmidi_out_open_virtual(port_name);
}
- (double)__EXT_NATIVE__rtmidi_out_close:(double)handle
{
    return __EXT_NATIVE__rtmidi_out_close(handle);
}
- (double)__EXT_NATIVE__rtmidi_out_is_open:(double)handle
{
    return __EXT_NATIVE__rtmidi_out_is_open(handle);
}
- (char*)__EXT_NATIVE__rtmidi_out_get_name:(double)handle
{
    return __EXT_NATIVE__rtmidi_out_get_name(handle);
}
- (double)__EXT_NATIVE__rtmidi_out_send:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__rtmidi_out_send(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__rtmidi_out_note_on:(double)handle arg1:(double)channel arg2:(double)note arg3:(double)velocity
{
    return __EXT_NATIVE__rtmidi_out_note_on(handle, channel, note, velocity);
}
- (double)__EXT_NATIVE__rtmidi_out_note_off:(double)handle arg1:(double)channel arg2:(double)note arg3:(double)velocity
{
    return __EXT_NATIVE__rtmidi_out_note_off(handle, channel, note, velocity);
}
- (double)__EXT_NATIVE__rtmidi_out_control_change:(double)handle arg1:(double)channel arg2:(double)controller arg3:(double)value
{
    return __EXT_NATIVE__rtmidi_out_control_change(handle, channel, controller, value);
}
- (double)__EXT_NATIVE__rtmidi_out_program_change:(double)handle arg1:(double)channel arg2:(double)program
{
    return __EXT_NATIVE__rtmidi_out_program_change(handle, channel, program);
}
- (double)__EXT_NATIVE__rtmidi_out_pitch_bend:(double)handle arg1:(double)channel arg2:(double)value
{
    return __EXT_NATIVE__rtmidi_out_pitch_bend(handle, channel, value);
}
- (double)__EXT_NATIVE__rtmidi_out_channel_pressure:(double)handle arg1:(double)channel arg2:(double)pressure
{
    return __EXT_NATIVE__rtmidi_out_channel_pressure(handle, channel, pressure);
}
- (double)__EXT_NATIVE__rtmidi_out_all_notes_off:(double)handle
{
    return __EXT_NATIVE__rtmidi_out_all_notes_off(handle);
}
- (double)__EXT_NATIVE__rtmidi_hotplug_set_callback:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__rtmidi_hotplug_set_callback(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__rtmidi_hotplug_stop
{
    return __EXT_NATIVE__rtmidi_hotplug_stop();
}
- (double)__EXT_NATIVE__GMRtMidi_invocation_handler:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMRtMidi_invocation_handler(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__GMRtMidi_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMRtMidi_queue_buffer(__arg_buffer, __arg_buffer_length);
}
@end

