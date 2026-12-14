rtm_draw_header("Output", "Mouse or A W S E D F T G Y H U J K play notes, Z / X change octave. rtmidi_out_note_on / _control_change / _program_change / _pitch_bend / _send.");
var _w = display_get_gui_width();

// Ports
rtm_ui_text(24, 76, "Output port:", RTM_COL_DIM);
var _x = 140;
for (var _i = 0; _i < array_length(outputs); _i++)
{
    var _lw = max(140, string_width(outputs[_i]) + 24);
    if (rtm_ui_button(_x, 70, _lw, 32, outputs[_i], _i == out_index && out > 0)) select_output(_i);
    _x += _lw + 8;
}
if (array_length(outputs) == 0) rtm_ui_text(140, 76, "no outputs: try the Virtual ports page (macOS / iOS / Linux) or plug a device in", RTM_COL_DIM);
if (rtm_ui_button(_w - 160, 70, 136, 32, "Refresh")) outputs = rtm_list_outputs();
if (out > 0 && !rtmidi_out_is_open(out)) rtm_ui_text(24, 108, "The device was unplugged: pick a port again.", c_red);

// Keyboard: two octaves
var _kx = 24, _ky = 140, _ww = 44, _wh = 180;
var _white = [0, 2, 4, 5, 7, 9, 11];
var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
var _hover = -1;
for (var _o = 0; _o < 2; _o++)
for (var _i = 0; _i < 7; _i++)
{
    var _n = base_note + _o * 12 + _white[_i];
    var _x1 = _kx + (_o * 7 + _i) * _ww;
    draw_set_colour(held[_n] ? RTM_COL_ACCENT : c_white);
    draw_rectangle(_x1, _ky, _x1 + _ww - 2, _ky + _wh, false);
    if (point_in_rectangle(_mx, _my, _x1, _ky, _x1 + _ww - 2, _ky + _wh)) _hover = _n;
    if (_i == 0) rtm_ui_text(_x1 + _ww / 2, _ky + _wh - 22, rtm_note_name(_n), c_black, fa_center);
}
for (var _o = 0; _o < 2; _o++)
for (var _i = 0; _i < 7; _i++)
{
    if (_i == 2 || _i == 6) continue;
    var _n = base_note + _o * 12 + _white[_i] + 1;
    var _x1 = _kx + (_o * 7 + _i) * _ww + _ww * 0.65;
    draw_set_colour(held[_n] ? RTM_COL_ACCENT : c_black);
    draw_rectangle(_x1, _ky, _x1 + _ww * 0.7, _ky + _wh * 0.6, false);
    if (point_in_rectangle(_mx, _my, _x1, _ky, _x1 + _ww * 0.7, _ky + _wh * 0.6)) _hover = _n;
}
if (_hover >= 0 && mouse_check_button_pressed(mb_left)) { mouse_note = _hover; note(_hover, true); }

// Controls
var _cx = 700;
rtm_ui_panel(_cx - 16, 130, 580, 470);
rtm_ui_text(_cx, 140, $"Channel {channel + 1}", RTM_COL_TEXT);
if (rtm_ui_button(_cx + 120, 136, 40, 28, "-")) channel = (channel + 15) mod 16;
if (rtm_ui_button(_cx + 166, 136, 40, 28, "+")) channel = (channel + 1) mod 16;

rtm_ui_text(_cx, 184, $"Program {program}", RTM_COL_TEXT);
var _p = program;
if (rtm_ui_button(_cx + 120, 180, 40, 28, "-")) program = (program + 127) mod 128;
if (rtm_ui_button(_cx + 166, 180, 40, 28, "+")) program = (program + 1) mod 128;
if (_p != program && out > 0) rtm_check(rtmidi_out_program_change(out, channel, program), "rtmidi_out_program_change");

var _v = round(rtm_ui_slider(_cx, 224, 520, "Modulation (CC 1)", modwheel, 0, 127, 0));
if (_v != modwheel) { modwheel = _v; if (out > 0) rtm_check(rtmidi_out_control_change(out, channel, 1, modwheel), "rtmidi_out_control_change"); }
_v = round(rtm_ui_slider(_cx, 284, 520, "Volume (CC 7)", volume, 0, 127, 0));
if (_v != volume) { volume = _v; if (out > 0) rtm_check(rtmidi_out_control_change(out, channel, 7, volume), "rtmidi_out_control_change"); }
_v = round(rtm_ui_slider(_cx, 344, 520, "Pitch bend", bend, -8192, 8191, 0));
if (!mouse_check_button(mb_left)) _v = 0;   // springs back like a wheel
if (_v != bend) { bend = _v; if (out > 0) rtm_check(rtmidi_out_pitch_bend(out, channel, bend), "rtmidi_out_pitch_bend"); }

if (rtm_ui_button(_cx, 410, 250, 40, "SysEx: GM System On") && out > 0)
    rtm_check(rtm_send_array(out, [0xF0, 0x7E, 0x7F, 0x09, 0x01, 0xF7]), "rtmidi_out_send");
if (rtm_ui_button(_cx + 270, 410, 250, 40, "Chord (C major)") && out > 0)
{
    note(base_note, true); note(base_note + 4, true); note(base_note + 7, true);
    alarm[0] = 30;
}
if (rtm_ui_button(_cx, 466, 520, 40, "PANIC: all notes off (16 channels)") && out > 0)
{
    rtm_check(rtmidi_out_all_notes_off(out), "rtmidi_out_all_notes_off");
    held = array_create(128, false);
}
rtm_ui_text(_cx, 530, $"Messages sent: {sent}", RTM_COL_DIM);
