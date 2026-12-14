/// Virtual ports: ports this game creates, that other apps (a DAW, a synth) connect to.
/// CoreMIDI (macOS / iOS) and ALSA (Linux) have them; Windows' WinMM does not (Unsupported).
vout = -1;          // our virtual output: other apps read from it
vin = -1;           // our virtual input: other apps send to it
loop_in = -1;       // our own input connected to our virtual output (loop test)
arp = false;
arp_step = 0;
arp_time = 0;
arp_notes = [60, 64, 67, 72, 67, 64];
lines = [];
supported = os_type != os_windows && os_browser == browser_not_a_browser;   // WinMM and Web MIDI have none

log_line = function(_s)
{
    array_insert(lines, 0, _s);
    if (array_length(lines) > 16) array_resize(lines, 16);
};

on_vin = function(_handle, _bytes, _delta) { log_line("virtual input  <- " + rtm_describe(_bytes)); };
on_loop = function(_handle, _bytes, _delta) { log_line("loop test      <- " + rtm_describe(_bytes)); };
