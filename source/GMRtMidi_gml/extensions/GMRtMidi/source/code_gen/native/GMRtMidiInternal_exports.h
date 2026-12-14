// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include "core/GMExtUtils.h"

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMRtMidi_invocation_handler(char* __ret_buffer, double __ret_buffer_length);

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMRtMidi_queue_buffer(char* __arg_buffer, double __arg_buffer_length);

GMEXPORT char* __EXT_NATIVE__rtmidi_get_version();
GMEXPORT double __EXT_NATIVE__rtmidi_get_api();
GMEXPORT char* __EXT_NATIVE__rtmidi_get_api_name();
GMEXPORT char* __EXT_NATIVE__rtmidi_get_last_error();
GMEXPORT double __EXT_NATIVE__rtmidi_set_client_name(char* name);
GMEXPORT double __EXT_NATIVE__rtmidi_shutdown();
GMEXPORT double __EXT_NATIVE__rtmidi_in_port_count();
GMEXPORT char* __EXT_NATIVE__rtmidi_in_port_name(double index);
GMEXPORT double __EXT_NATIVE__rtmidi_in_find_port(char* name_part);
GMEXPORT double __EXT_NATIVE__rtmidi_out_port_count();
GMEXPORT char* __EXT_NATIVE__rtmidi_out_port_name(double index);
GMEXPORT double __EXT_NATIVE__rtmidi_out_find_port(char* name_part);
GMEXPORT double __EXT_NATIVE__rtmidi_in_open(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__rtmidi_in_open_virtual(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__rtmidi_in_close(double handle);
GMEXPORT double __EXT_NATIVE__rtmidi_in_is_open(double handle);
GMEXPORT char* __EXT_NATIVE__rtmidi_in_get_name(double handle);
GMEXPORT double __EXT_NATIVE__rtmidi_in_ignore_types(double handle, double sysex, double timing, double active_sensing);
GMEXPORT double __EXT_NATIVE__rtmidi_in_set_callback(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__rtmidi_out_open(double index);
GMEXPORT double __EXT_NATIVE__rtmidi_out_open_virtual(char* port_name);
GMEXPORT double __EXT_NATIVE__rtmidi_out_close(double handle);
GMEXPORT double __EXT_NATIVE__rtmidi_out_is_open(double handle);
GMEXPORT char* __EXT_NATIVE__rtmidi_out_get_name(double handle);
GMEXPORT double __EXT_NATIVE__rtmidi_out_send(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__rtmidi_out_note_on(double handle, double channel, double note, double velocity);
GMEXPORT double __EXT_NATIVE__rtmidi_out_note_off(double handle, double channel, double note, double velocity);
GMEXPORT double __EXT_NATIVE__rtmidi_out_control_change(double handle, double channel, double controller, double value);
GMEXPORT double __EXT_NATIVE__rtmidi_out_program_change(double handle, double channel, double program);
GMEXPORT double __EXT_NATIVE__rtmidi_out_pitch_bend(double handle, double channel, double value);
GMEXPORT double __EXT_NATIVE__rtmidi_out_channel_pressure(double handle, double channel, double pressure);
GMEXPORT double __EXT_NATIVE__rtmidi_out_all_notes_off(double handle);
GMEXPORT double __EXT_NATIVE__rtmidi_hotplug_set_callback(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__rtmidi_hotplug_stop();

