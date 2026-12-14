// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum RtMidiError
{
    Ok = 0,
    InvalidHandle = -1,
    InvalidArgument = -2,
    PortNotFound = -3,
    DriverError = -4,
    SystemError = -5,
    Unsupported = -6,
    Failed = -7
}

enum RtMidiApi
{
    Unspecified = 0,
    MacOSXCore = 1,
    LinuxAlsa = 2,
    UnixJack = 3,
    WindowsMM = 4,
    Dummy = 5,
    WebMidi = 6,
    WindowsUWP = 7,
    AndroidAMidi = 8
}

enum RtMidiDirection
{
    Input = 0,
    Output = 1
}

// #####################################################################
// # Constructors
// #####################################################################

// #####################################################################
// # Codecs
// #####################################################################

// #####################################################################
// # Functions
// #####################################################################

// Skipping function rtmidi_get_version (no wrapper is required)


// Skipping function rtmidi_get_api (no wrapper is required)


// Skipping function rtmidi_get_api_name (no wrapper is required)


// Skipping function rtmidi_get_last_error (no wrapper is required)


// Skipping function rtmidi_set_client_name (no wrapper is required)


// Skipping function rtmidi_shutdown (no wrapper is required)


// Skipping function rtmidi_in_port_count (no wrapper is required)


// Skipping function rtmidi_in_port_name (no wrapper is required)


// Skipping function rtmidi_in_find_port (no wrapper is required)


// Skipping function rtmidi_out_port_count (no wrapper is required)


// Skipping function rtmidi_out_port_name (no wrapper is required)


// Skipping function rtmidi_out_find_port (no wrapper is required)


/**
 * @param {Real} _index
 * @param {Function} _callback
 * @returns {Real}
 */
function rtmidi_in_open(_index, _callback)
{
    var __available__ = __GMRtMidi_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMRtMidi_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _index, type: Int32
    if (!is_numeric(_index)) show_error($"{_GMFUNCTION_} :: _index expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _index);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __rtmidi_in_open(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {String} _port_name
 * @param {Function} _callback
 * @returns {Real}
 */
function rtmidi_in_open_virtual(_port_name, _callback)
{
    var __available__ = __GMRtMidi_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMRtMidi_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _port_name, type: String
    if (!is_string(_port_name)) show_error($"{_GMFUNCTION_} :: _port_name expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_port_name));
    buffer_write(__args_buffer__, buffer_string, _port_name);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __rtmidi_in_open_virtual(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function rtmidi_in_close (no wrapper is required)


// Skipping function rtmidi_in_is_open (no wrapper is required)


// Skipping function rtmidi_in_get_name (no wrapper is required)


// Skipping function rtmidi_in_ignore_types (no wrapper is required)


/**
 * @param {Real} _handle
 * @param {Function} _callback
 * @returns {Real}
 */
function rtmidi_in_set_callback(_handle, _callback)
{
    var __available__ = __GMRtMidi_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMRtMidi_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _handle, type: Int32
    if (!is_numeric(_handle)) show_error($"{_GMFUNCTION_} :: _handle expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _handle);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __rtmidi_in_set_callback(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function rtmidi_out_open (no wrapper is required)


// Skipping function rtmidi_out_open_virtual (no wrapper is required)


// Skipping function rtmidi_out_close (no wrapper is required)


// Skipping function rtmidi_out_is_open (no wrapper is required)


// Skipping function rtmidi_out_get_name (no wrapper is required)


/**
 * @param {Real} _handle
 * @param {Id.Buffer} _data
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Real}
 */
function rtmidi_out_send(_handle, _data, _offset, _size)
{
    var __available__ = __GMRtMidi_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _handle, type: Int32
    if (!is_numeric(_handle)) show_error($"{_GMFUNCTION_} :: _handle expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _handle);

    // param: _data, type: Buffer
    if (!buffer_exists(_data)) show_error($"{_GMFUNCTION_} :: _data expected Id.Buffer", true);
    __GMRtMidi_queue_buffer(buffer_get_address(_data), buffer_get_size(_data));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    var __return_value__ = __rtmidi_out_send(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function rtmidi_out_note_on (no wrapper is required)


// Skipping function rtmidi_out_note_off (no wrapper is required)


// Skipping function rtmidi_out_control_change (no wrapper is required)


// Skipping function rtmidi_out_program_change (no wrapper is required)


// Skipping function rtmidi_out_pitch_bend (no wrapper is required)


// Skipping function rtmidi_out_channel_pressure (no wrapper is required)


// Skipping function rtmidi_out_all_notes_off (no wrapper is required)


/**
 * @param {Function} _callback
 * @param {Real} _interval_ms
 * @returns {Real}
 */
function rtmidi_hotplug_set_callback(_callback, _interval_ms)
{
    var __available__ = __GMRtMidi_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMRtMidi_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    // param: _interval_ms, type: Int32
    if (!is_numeric(_interval_ms)) show_error($"{_GMFUNCTION_} :: _interval_ms expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _interval_ms);

    var __return_value__ = __rtmidi_hotplug_set_callback(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function rtmidi_hotplug_stop (no wrapper is required)


/// @ignore
function __GMRtMidi_get_decoders()
{
    static __decoders__ = [];
    return __decoders__;
}
/// @ignore
function __GMRtMidi_get_dispatcher()
{
    static __dispatcher__ = new __GMNativeFunctionDispatcher(__GMRtMidi_invocation_handler, __GMRtMidi_get_decoders());
    return __dispatcher__;
}
/// @ignore
function __GMRtMidi_is_available()
{
    static __available__ = extension_exists("GMRtMidi");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export RtMidiError, RtMidiApi, RtMidiDirection, rtmidi_in_open, rtmidi_in_open_virtual, rtmidi_in_set_callback, rtmidi_out_send, rtmidi_hotplug_set_callback
