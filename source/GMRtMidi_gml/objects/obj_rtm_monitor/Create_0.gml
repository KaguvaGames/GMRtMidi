/// Input monitor: pick an input and see every message (rtmidi_in_open's callback runs once per message, at the
/// start of the next frame).
inputs = rtm_list_inputs();
hin = -1;
in_index = -1;
ignore_sysex = false;
lines = [];         // newest first
count = 0;

add_message = function(_bytes, _delta)
{
    count++;
    array_insert(lines, 0, [string_format(_delta, 1, 3) + " s", rtm_hex(_bytes, 12), rtm_describe(_bytes)]);
    if (array_length(lines) > 22) array_resize(lines, 22);
};

on_message = function(_handle, _bytes, _delta)
{
    if (_handle == hin) add_message(_bytes, _delta);
};

apply_mode = function()
{
    if (hin <= 0) return;
    rtm_check(rtmidi_in_ignore_types(hin, ignore_sysex, true, true), "rtmidi_in_ignore_types");
};

select_input = function(_i)
{
    if (hin > 0) rtmidi_in_close(hin);
    hin = -1;
    in_index = _i;
    var _h = rtm_check(rtmidi_in_open(_i, on_message), "rtmidi_in_open");
    if (_h > 0)
    {
        hin = _h;
        rtm_log("opened input " + rtmidi_in_get_name(hin));
        apply_mode();
    }
};

if (array_length(inputs) > 0) select_input(0);
