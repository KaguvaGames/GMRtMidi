for (var _i = 0; _i < array_length(keymap); _i++)
{
    if (keyboard_check_pressed(keymap[_i])) note(base_note + _i, true);
    if (keyboard_check_released(keymap[_i])) note(base_note + _i, false);
}
if (keyboard_check_pressed(ord("Z"))) base_note = max(0, base_note - 12);
if (keyboard_check_pressed(ord("X"))) base_note = min(96, base_note + 12);
if (mouse_note >= 0 && !mouse_check_button(mb_left))
{
    note(mouse_note, false);
    mouse_note = -1;
}
