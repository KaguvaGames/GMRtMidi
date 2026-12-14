// ##### extgen :: Auto-generated file do not edit!! #####

#import <Foundation/Foundation.h>

@interface GMRtMidiInternal : NSObject
- (char*)__EXT_NATIVE__rtmidi_get_version;
- (double)__EXT_NATIVE__rtmidi_get_api;
- (char*)__EXT_NATIVE__rtmidi_get_api_name;
- (char*)__EXT_NATIVE__rtmidi_get_last_error;
- (double)__EXT_NATIVE__rtmidi_set_client_name:(char*)name;
- (double)__EXT_NATIVE__rtmidi_shutdown;
- (double)__EXT_NATIVE__rtmidi_in_port_count;
- (char*)__EXT_NATIVE__rtmidi_in_port_name:(double)index;
- (double)__EXT_NATIVE__rtmidi_in_find_port:(char*)name_part;
- (double)__EXT_NATIVE__rtmidi_out_port_count;
- (char*)__EXT_NATIVE__rtmidi_out_port_name:(double)index;
- (double)__EXT_NATIVE__rtmidi_out_find_port:(char*)name_part;
- (double)__EXT_NATIVE__rtmidi_in_open:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__rtmidi_in_open_virtual:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__rtmidi_in_close:(double)handle;
- (double)__EXT_NATIVE__rtmidi_in_is_open:(double)handle;
- (char*)__EXT_NATIVE__rtmidi_in_get_name:(double)handle;
- (double)__EXT_NATIVE__rtmidi_in_ignore_types:(double)handle arg1:(double)sysex arg2:(double)timing arg3:(double)active_sensing;
- (double)__EXT_NATIVE__rtmidi_in_set_callback:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__rtmidi_out_open:(double)index;
- (double)__EXT_NATIVE__rtmidi_out_open_virtual:(char*)port_name;
- (double)__EXT_NATIVE__rtmidi_out_close:(double)handle;
- (double)__EXT_NATIVE__rtmidi_out_is_open:(double)handle;
- (char*)__EXT_NATIVE__rtmidi_out_get_name:(double)handle;
- (double)__EXT_NATIVE__rtmidi_out_send:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__rtmidi_out_note_on:(double)handle arg1:(double)channel arg2:(double)note arg3:(double)velocity;
- (double)__EXT_NATIVE__rtmidi_out_note_off:(double)handle arg1:(double)channel arg2:(double)note arg3:(double)velocity;
- (double)__EXT_NATIVE__rtmidi_out_control_change:(double)handle arg1:(double)channel arg2:(double)controller arg3:(double)value;
- (double)__EXT_NATIVE__rtmidi_out_program_change:(double)handle arg1:(double)channel arg2:(double)program;
- (double)__EXT_NATIVE__rtmidi_out_pitch_bend:(double)handle arg1:(double)channel arg2:(double)value;
- (double)__EXT_NATIVE__rtmidi_out_channel_pressure:(double)handle arg1:(double)channel arg2:(double)pressure;
- (double)__EXT_NATIVE__rtmidi_out_all_notes_off:(double)handle;
- (double)__EXT_NATIVE__rtmidi_hotplug_set_callback:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__rtmidi_hotplug_stop;
- (double)__EXT_NATIVE__GMRtMidi_invocation_handler:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__GMRtMidi_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
@end

