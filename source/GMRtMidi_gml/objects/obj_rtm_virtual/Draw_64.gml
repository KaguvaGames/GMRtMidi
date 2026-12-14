rtm_draw_header("Virtual ports", "rtmidi_out_open_virtual / rtmidi_in_open_virtual: other apps see these ports and connect to them.");
var _w = display_get_gui_width();
if (!supported) rtm_ui_text(24, 76, "Windows (WinMM) and browsers (Web MIDI) have no virtual MIDI ports: both calls return RtMidiError.Unsupported. On Windows use a loopback driver such as loopMIDI.", c_red);

// Output
if (rtm_ui_button(24, 110, 360, 40, vout > 0 ? "Close virtual output" : "Create virtual output \"GameMaker Out\"", vout > 0))
{
    if (vout > 0) { arp = false; rtmidi_out_all_notes_off(vout); rtmidi_out_close(vout); vout = -1; }
    else vout = rtm_check(rtmidi_out_open_virtual("GameMaker Out"), "rtmidi_out_open_virtual");
}
if (vout > 0)
{
    if (rtm_ui_button(400, 110, 200, 40, arp ? "Arpeggio: on" : "Arpeggio: off", arp)) { arp = !arp; if (!arp) rtmidi_out_all_notes_off(vout); }
    if (rtm_ui_button(616, 110, 300, 40, loop_in > 0 ? "Loop test: on" : "Loop test: listen to it here", loop_in > 0))
    {
        if (loop_in > 0) { rtmidi_in_close(loop_in); loop_in = -1; }
        else
        {
            var _i = rtmidi_in_find_port("GameMaker Out");
            if (_i < 0) global.rtm_last_message = "\"GameMaker Out\" is not in the input list yet";
            else
            {
                loop_in = rtm_check(rtmidi_in_open(_i, on_loop), "rtmidi_in_open");
            }
        }
    }
}

// Input
if (rtm_ui_button(24, 166, 360, 40, vin > 0 ? "Close virtual input" : "Create virtual input \"GameMaker In\"", vin > 0))
{
    if (vin > 0) { rtmidi_in_close(vin); vin = -1; }
    else
    {
        vin = rtm_check(rtmidi_in_open_virtual("GameMaker In", on_vin), "rtmidi_in_open_virtual");
        if (vin > 0) rtmidi_in_ignore_types(vin, false, true, true);
    }
}
if (vin > 0) rtm_ui_text(400, 176, "Other apps now see \"GameMaker In\" as an output: what they send shows below.", RTM_COL_DIM);

rtm_ui_panel(24, 226, _w - 48, 400);
rtm_ui_text(40, 236, "Received", RTM_COL_ACCENT);
for (var _i = 0; _i < array_length(lines); _i++) rtm_ui_text(40, 262 + _i * 21, lines[_i], _i == 0 ? RTM_COL_TEXT : RTM_COL_DIM);
