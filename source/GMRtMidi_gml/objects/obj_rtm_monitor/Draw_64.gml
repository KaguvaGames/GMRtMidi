rtm_draw_header("Input monitor", "Play a MIDI keyboard (or send from another app) and watch the messages. rtmidi_in_open(index, callback), rtmidi_in_ignore_types.");
var _w = display_get_gui_width();

rtm_ui_text(24, 76, "Input port:", RTM_COL_DIM);
var _x = 130;
for (var _i = 0; _i < array_length(inputs); _i++)
{
    var _lw = max(140, string_width(inputs[_i]) + 24);
    if (rtm_ui_button(_x, 70, _lw, 32, inputs[_i], _i == in_index && hin > 0)) select_input(_i);
    _x += _lw + 8;
}
if (array_length(inputs) == 0) rtm_ui_text(130, 76, "no inputs: plug a MIDI keyboard in, or create a virtual output on the Virtual ports page", RTM_COL_DIM);
if (rtm_ui_button(_w - 160, 70, 136, 32, "Refresh")) inputs = rtm_list_inputs();

if (rtm_ui_button(24, 116, 220, 32, ignore_sysex ? "SysEx: ignored" : "SysEx: received", !ignore_sysex)) { ignore_sysex = !ignore_sysex; apply_mode(); }
if (rtm_ui_button(256, 116, 120, 32, "Clear")) { lines = []; count = 0; }
if (hin > 0)
{
    var _state = rtmidi_in_is_open(hin) ? "open" : "LOST (unplugged): pick it again";
    rtm_ui_text(400, 122, $"{rtmidi_in_get_name(hin)}: {_state}  |  {count} messages", RTM_COL_DIM);
}

rtm_ui_panel(24, 160, _w - 48, 520);
rtm_ui_text(40, 168, "delta", RTM_COL_ACCENT);
rtm_ui_text(140, 168, "bytes (hex)", RTM_COL_ACCENT);
rtm_ui_text(560, 168, "message", RTM_COL_ACCENT);
for (var _i = 0; _i < array_length(lines); _i++)
{
    var _l = lines[_i], _y = 194 + _i * 21;
    var _c = _i == 0 ? RTM_COL_TEXT : RTM_COL_DIM;
    rtm_ui_text(40, _y, _l[0], _c);
    rtm_ui_text(140, _y, _l[1], _c);
    rtm_ui_text(560, _y, _l[2], _c);
}
