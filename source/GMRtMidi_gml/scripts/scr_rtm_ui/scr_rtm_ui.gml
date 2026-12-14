// RtMidi demo: small immediate-mode UI (Draw GUI only), shared by every demo page.

#macro RTM_COL_BG       make_colour_rgb(24, 26, 32)
#macro RTM_COL_PANEL    make_colour_rgb(36, 40, 50)
#macro RTM_COL_BTN      make_colour_rgb(52, 58, 72)
#macro RTM_COL_BTN_HOT  make_colour_rgb(70, 80, 100)
#macro RTM_COL_ACCENT   make_colour_rgb(255, 170, 60)
#macro RTM_COL_TEXT     make_colour_rgb(230, 232, 238)
#macro RTM_COL_DIM      make_colour_rgb(140, 146, 160)

function rtm_ui_text(_x, _y, _text, _col = RTM_COL_TEXT, _halign = fa_left)
{
    draw_set_halign(_halign);
    draw_set_valign(fa_top);
    draw_set_colour(_col);
    draw_text(_x, _y, _text);
    draw_set_halign(fa_left);
}

function rtm_ui_panel(_x, _y, _w, _h)
{
    draw_set_colour(RTM_COL_PANEL);
    draw_set_alpha(0.92);
    draw_rectangle(_x, _y, _x + _w, _y + _h, false);
    draw_set_alpha(1);
}

/// A button; returns true on the frame it is clicked. `_on` draws it highlighted (a selected option).
function rtm_ui_button(_x, _y, _w, _h, _label, _on = false)
{
    var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
    var _hot = point_in_rectangle(_mx, _my, _x, _y, _x + _w, _y + _h);
    draw_set_colour(_on ? RTM_COL_ACCENT : (_hot ? RTM_COL_BTN_HOT : RTM_COL_BTN));
    draw_roundrect_ext(_x, _y, _x + _w, _y + _h, 8, 8, false);
    rtm_ui_text(_x + _w / 2, _y + (_h - string_height("A")) / 2, _label, _on ? c_black : RTM_COL_TEXT, fa_center);
    return _hot && mouse_check_button_pressed(mb_left);
}

/// A horizontal slider; returns the (possibly changed) value. `_fmt`: decimals shown.
function rtm_ui_slider(_x, _y, _w, _label, _value, _min, _max, _fmt = 2)
{
    static __drag = "";
    var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
    var _key = _label + "@" + string(_x) + "," + string(_y);
    var _ty = _y + 26;
    if (mouse_check_button_pressed(mb_left) && point_in_rectangle(_mx, _my, _x - 6, _ty - 10, _x + _w + 6, _ty + 10)) __drag = _key;
    if (!mouse_check_button(mb_left) && __drag == _key) __drag = "";
    if (__drag == _key) _value = lerp(_min, _max, clamp((_mx - _x) / _w, 0, 1));

    rtm_ui_text(_x, _y, _label + ": " + string_format(_value, 1, _fmt), RTM_COL_TEXT);
    draw_set_colour(RTM_COL_BTN);
    draw_rectangle(_x, _ty - 3, _x + _w, _ty + 3, false);
    var _k = _x + _w * clamp((_value - _min) / (_max - _min), 0, 1);
    draw_set_colour(RTM_COL_ACCENT);
    draw_rectangle(_x, _ty - 3, _k, _ty + 3, false);
    draw_circle(_k, _ty, 8, false);
    return _value;
}

/// A meter bar (0..1) with a label
function rtm_ui_meter(_x, _y, _w, _label, _value, _col = RTM_COL_ACCENT)
{
    rtm_ui_text(_x, _y, _label + ": " + string_format(_value, 1, 3), RTM_COL_DIM);
    draw_set_colour(RTM_COL_BTN);
    draw_rectangle(_x, _y + 22, _x + _w, _y + 30, false);
    draw_set_colour(_col);
    draw_rectangle(_x, _y + 22, _x + _w * clamp(_value, 0, 1), _y + 30, false);
}

/// True when the mouse is inside the GUI rectangle (so world clicks can ignore the panels)
function rtm_ui_mouse_in(_x1, _y1, _x2, _y2)
{
    return point_in_rectangle(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0), _x1, _y1, _x2, _y2);
}

/// Title and help line, common to every demo page
function rtm_draw_header(_title, _help)
{
    rtm_ui_text(24, 14, _title, RTM_COL_ACCENT);
    rtm_ui_text(24, 38, _help, RTM_COL_DIM);
    var _phone = os_type == os_ios || os_type == os_android;     // no ESC key there
    var _w = display_get_gui_width();
    rtm_ui_text(_w - 24, 14, _phone ? "TAP HERE: back to the menu" : "ESC: back to the menu", RTM_COL_DIM, fa_right);
    if (_phone && mouse_check_button_pressed(mb_left) && point_in_rectangle(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0), _w - 280, 0, _w, 50)) room_goto(rm_rtm_menu);
}

