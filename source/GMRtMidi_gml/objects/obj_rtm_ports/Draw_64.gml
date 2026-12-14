rtm_draw_header("Ports & hot-plug", "rtmidi_in_port_count / rtmidi_in_port_name and the output twins, read again on every call. Indexes move when devices come and go: open by name.");
var _w = display_get_gui_width();

rtm_ui_panel(24, 80, 600, 300);
rtm_ui_text(40, 92, $"Inputs ({array_length(inputs)})  -  sources this game can read", RTM_COL_ACCENT);
for (var _i = 0; _i < array_length(inputs); _i++) rtm_ui_text(40, 124 + _i * 24, string(_i) + ":  " + inputs[_i]);
if (array_length(inputs) == 0) rtm_ui_text(40, 124, "(none)", RTM_COL_DIM);

rtm_ui_panel(_w - 624, 80, 600, 300);
rtm_ui_text(_w - 608, 92, $"Outputs ({array_length(outputs)})  -  destinations this game can play to", RTM_COL_ACCENT);
for (var _i = 0; _i < array_length(outputs); _i++) rtm_ui_text(_w - 608, 124 + _i * 24, string(_i) + ":  " + outputs[_i]);
if (array_length(outputs) == 0) rtm_ui_text(_w - 608, 124, "(none)", RTM_COL_DIM);

rtm_ui_panel(24, 400, _w - 48, 270);
rtm_ui_text(40, 410, "Log (rtmidi_hotplug_set_callback, checked every 500 ms)", RTM_COL_ACCENT);
for (var _i = 0; _i < array_length(global.rtm_events); _i++) rtm_ui_text(40, 438 + _i * 16, global.rtm_events[_i], _i == 0 ? RTM_COL_TEXT : RTM_COL_DIM);
