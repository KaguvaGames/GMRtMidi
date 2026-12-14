/**
 * @function_partial rtmidi_get_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial rtmidi_get_api
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial rtmidi_get_api_name
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial rtmidi_get_last_error
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial rtmidi_set_client_name
 * @param {String} name
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial rtmidi_shutdown
 * @function_end
 */

/**
 * @function_partial rtmidi_in_port_count
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial rtmidi_in_port_name
 * @param {Real} index
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial rtmidi_in_find_port
 * @param {String} name_part
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial rtmidi_out_port_count
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial rtmidi_out_port_name
 * @param {Real} index
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial rtmidi_out_find_port
 * @param {String} name_part
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial rtmidi_in_open
 * @param {Real} index
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial rtmidi_in_open_virtual
 * @param {String} port_name
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial rtmidi_in_close
 * @param {Real} handle
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial rtmidi_in_is_open
 * @param {Real} handle
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial rtmidi_in_get_name
 * @param {Real} handle
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial rtmidi_in_ignore_types
 * @param {Real} handle
 * @param {Bool} sysex
 * @param {Bool} timing
 * @param {Bool} active_sensing
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial rtmidi_in_set_callback
 * @param {Real} handle
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial rtmidi_out_open
 * @param {Real} index
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial rtmidi_out_open_virtual
 * @param {String} port_name
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial rtmidi_out_close
 * @param {Real} handle
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial rtmidi_out_is_open
 * @param {Real} handle
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial rtmidi_out_get_name
 * @param {Real} handle
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial rtmidi_out_send
 * @param {Real} handle
 * @param {Buffer} data
 * @param {Real} offset
 * @param {Real} size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial rtmidi_out_note_on
 * @param {Real} handle
 * @param {Real} channel
 * @param {Real} note
 * @param {Real} velocity
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial rtmidi_out_note_off
 * @param {Real} handle
 * @param {Real} channel
 * @param {Real} note
 * @param {Real} velocity
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial rtmidi_out_control_change
 * @param {Real} handle
 * @param {Real} channel
 * @param {Real} controller
 * @param {Real} value
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial rtmidi_out_program_change
 * @param {Real} handle
 * @param {Real} channel
 * @param {Real} program
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial rtmidi_out_pitch_bend
 * @param {Real} handle
 * @param {Real} channel
 * @param {Real} value
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial rtmidi_out_channel_pressure
 * @param {Real} handle
 * @param {Real} channel
 * @param {Real} pressure
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial rtmidi_out_all_notes_off
 * @param {Real} handle
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial rtmidi_hotplug_set_callback
 * @param {Function} callback
 * @param {Real} interval_ms
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial rtmidi_hotplug_stop
 * @returns {Real}
 * @function_end
 */

/**
 * @enum_partial RtMidiError
 * @member Ok
 * @member InvalidHandle
 * @member InvalidArgument
 * @member PortNotFound
 * @member DriverError
 * @member SystemError
 * @member Unsupported
 * @member Failed
 * @enum_end
 */

/**
 * @enum_partial RtMidiApi
 * @member Unspecified
 * @member MacOSXCore
 * @member LinuxAlsa
 * @member UnixJack
 * @member WindowsMM
 * @member Dummy
 * @member WebMidi
 * @member WindowsUWP
 * @member AndroidAMidi
 * @enum_end
 */

/**
 * @enum_partial RtMidiDirection
 * @member Input
 * @member Output
 * @enum_end
 */

