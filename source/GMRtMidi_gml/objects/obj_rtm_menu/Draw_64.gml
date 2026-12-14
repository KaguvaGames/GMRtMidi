var _w = display_get_gui_width();
rtm_ui_text(_w / 2, 60, "RtMidi for GameMaker", RTM_COL_ACCENT, fa_center);
rtm_ui_text(_w / 2, 88, rtmidi_get_version() + "  -  " + rtmidi_get_api_name(), RTM_COL_DIM, fa_center);

var _y = 170;
for (var _i = 0; _i < array_length(pages); _i++)
{
    var _p = pages[_i];
    if (rtm_ui_button(_w / 2 - 330, _y, 280, 52, string(_i + 1) + ".  " + _p[0])) room_goto(_p[1]);
    draw_set_colour(RTM_COL_DIM);
    draw_text_ext(_w / 2 - 30, _y + 4, _p[2], 20, 600);
    _y += 80;
}
rtm_ui_text(_w / 2, _y + 20, "ESC quits.  RtMidi (c) Gary P. Scavone, MIT-style licence.", RTM_COL_DIM, fa_center);
