// Footer: backend + the last error
var _w = display_get_gui_width(), _h = display_get_gui_height();
draw_set_colour(c_black);
draw_set_alpha(0.6);
draw_rectangle(0, _h - 30, _w, _h, false);
draw_set_alpha(1);
var _api = rtmidi_get_api_name();
rtm_ui_text(12, _h - 25, _api == "" ? "MIDI is not available here" : $"{_api}  |  {rtmidi_in_port_count()} inputs, {rtmidi_out_port_count()} outputs", RTM_COL_DIM);
if (global.rtm_last_message != "") rtm_ui_text(_w - 12, _h - 25, global.rtm_last_message, c_red, fa_right);
