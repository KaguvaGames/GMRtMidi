/// Output page: pick a port, play notes, send controllers, program changes, pitch bend and sysex
outputs = rtm_list_outputs();
out = -1;           // handle from rtmidi_out_open
out_index = -1;
channel = 0;
program = 0;
modwheel = 0;
volume = 100;
bend = 0;
base_note = 60;     // C4 at the left of the keyboard
held = array_create(128, false);   // notes sent as on
mouse_note = -1;
sent = 0;

/// Opens output port _i (closing the current one first)
select_output = function(_i)
{
    if (out > 0)
    {
        rtmidi_out_all_notes_off(out);
        rtmidi_out_close(out);
        out = -1;
    }
    out_index = _i;
    var _h = rtm_check(rtmidi_out_open(_i), "rtmidi_out_open");
    if (_h > 0)
    {
        out = _h;
        rtm_log("opened output " + rtmidi_out_get_name(out));
        rtmidi_out_program_change(out, channel, program);
    }
};

note = function(_n, _on)
{
    if (out <= 0 || _n < 0 || _n > 127 || held[_n] == _on) return;
    held[_n] = _on;
    if (_on) rtm_check(rtmidi_out_note_on(out, channel, _n, 100), "rtmidi_out_note_on");
    else rtm_check(rtmidi_out_note_off(out, channel, _n, 0), "rtmidi_out_note_off");
    sent++;
};

// Computer keys: A W S E D F T G Y H U J K = one octave from base_note
keymap = [ord("A"), ord("W"), ord("S"), ord("E"), ord("D"), ord("F"), ord("T"), ord("G"), ord("Y"), ord("H"), ord("U"), ord("J"), ord("K")];

// Open the first output by itself (Windows: Microsoft GS Wavetable Synth, which plays sound)
if (array_length(outputs) > 0)
{
    var _gs = rtmidi_out_find_port("wavetable");
    select_output(_gs >= 0 ? _gs : 0);
}
