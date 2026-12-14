// RtMidi demo: MIDI helpers (decoding for the monitor, sending a GML array, checking results).

/// Sends a GML array of bytes (0..255) as one MIDI message, e.g. a sysex [0xF0, 0x7E, 0x7F, 0x09, 0x01, 0xF7].
/// Returns an RtMidiError (Ok = 0).
function rtm_send_array(_handle, _bytes)
{
    var _n = array_length(_bytes);
    if (_n == 0) return RtMidiError.InvalidArgument;
    var _b = buffer_create(_n, buffer_fixed, 1);
    for (var _i = 0; _i < _n; _i++) buffer_write(_b, buffer_u8, _bytes[_i]);
    var _r = rtmidi_out_send(_handle, _b, 0, _n);
    buffer_delete(_b);
    return _r;
}

/// "C4", "F#5"... (MIDI note 60 = C4)
function rtm_note_name(_note)
{
    static __names = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"];
    return __names[_note mod 12] + string(_note div 12 - 1);
}

/// "90 3C 64"
function rtm_hex(_bytes, _max = 16)
{
    static __digits = "0123456789ABCDEF";
    var _s = "";
    var _n = min(array_length(_bytes), _max);
    for (var _i = 0; _i < _n; _i++)
    {
        var _v = _bytes[_i];
        _s += string_char_at(__digits, (_v >> 4) + 1) + string_char_at(__digits, (_v & 15) + 1) + " ";
    }
    if (array_length(_bytes) > _max) _s += "...";
    return string_trim(_s);
}

/// A readable line for one MIDI message
function rtm_describe(_bytes)
{
    if (array_length(_bytes) == 0) return "(empty)";
    var _s = _bytes[0];
    var _d1 = array_length(_bytes) > 1 ? _bytes[1] : 0;
    var _d2 = array_length(_bytes) > 2 ? _bytes[2] : 0;
    var _ch = (_s & 15) + 1;
    switch (_s & 0xF0)
    {
        case 0x80: return $"Note Off      ch {_ch}  {rtm_note_name(_d1)}  vel {_d2}";
        case 0x90: return (_d2 == 0) ? $"Note Off      ch {_ch}  {rtm_note_name(_d1)}  (vel 0)" : $"Note On       ch {_ch}  {rtm_note_name(_d1)}  vel {_d2}";
        case 0xA0: return $"Aftertouch    ch {_ch}  {rtm_note_name(_d1)}  {_d2}";
        case 0xB0: return $"Control       ch {_ch}  CC {_d1} = {_d2}";
        case 0xC0: return $"Program       ch {_ch}  {_d1}";
        case 0xD0: return $"Pressure      ch {_ch}  {_d1}";
        case 0xE0: return $"Pitch Bend    ch {_ch}  {(_d1 | (_d2 << 7)) - 8192}";
    }
    switch (_s)
    {
        case 0xF0: return $"SysEx         {array_length(_bytes)} bytes";
        case 0xF8: return "Timing Clock";
        case 0xFA: return "Start";
        case 0xFB: return "Continue";
        case 0xFC: return "Stop";
        case 0xFE: return "Active Sensing";
        case 0xFF: return "Reset";
    }
    return "System";
}

/// Shows a failed call (negative result) in the footer; returns the result
function rtm_check(_result, _what)
{
    if (is_numeric(_result) && _result < 0)
    {
        global.rtm_last_message = _what + " failed (" + string(_result) + "): " + rtmidi_get_last_error();
        show_debug_message("[RtMidi demo] " + global.rtm_last_message);
    }
    return _result;
}

/// The port lists as arrays of names
function rtm_list_inputs()
{
    var _a = [];
    var _n = rtmidi_in_port_count();
    for (var _i = 0; _i < _n; _i++) array_push(_a, rtmidi_in_port_name(_i));
    return _a;
}

function rtm_list_outputs()
{
    var _a = [];
    var _n = rtmidi_out_port_count();
    for (var _i = 0; _i < _n; _i++) array_push(_a, rtmidi_out_port_name(_i));
    return _a;
}

/// Adds a line to the shared log shown on the ports page (hot-plug events, opens, closes)
function rtm_log(_line)
{
    array_insert(global.rtm_events, 0, date_time_string(date_current_datetime()) + "  " + _line);
    if (array_length(global.rtm_events) > 14) array_resize(global.rtm_events, 14);
    show_debug_message("[RtMidi demo] " + _line);
}
