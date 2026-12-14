/// Unattended test of the whole API (RTMIDI_AUTOTEST=1). Writes <save folder>/autotest_log.txt, one line per check
/// (PASS / FAIL / SKIP), saves a screenshot of every page and quits. Needs a loopback port to test messages:
///  - macOS / Linux: the test makes one with a virtual output (and a virtual input).
///  - HTML5 (Web MIDI, Chrome / Edge): like Windows, a port named "RtMidi Loop"; start the page with ?rtmidi-autotest=1
///    and allow MIDI with sysex. The log goes to the console. tools/windows/rtm_web_run.ps1 does all of it.
///  - Windows: a port named "RtMidi Loop" that echoes what it receives (tools/windows/loopback_port.ps1, through the
///    teVirtualMIDI driver that loopMIDI installs). RTMIDI_LOOP_PORT changes the name. Without one, the message
///    checks are skipped.

if (file_exists(game_save_id + "autotest_log.txt")) file_delete(game_save_id + "autotest_log.txt");
if (file_exists(game_save_id + "autotest_plug_request")) file_delete(game_save_id + "autotest_plug_request");

pass = 0;
fail = 0;
skipped = 0;

log = function(_line)
{
    show_debug_message("[RtMidi autotest] " + _line);
    var _f = file_text_open_append(game_save_id + "autotest_log.txt");
    file_text_write_string(_f, _line);
    file_text_writeln(_f);
    file_text_close(_f);
};

check = function(_name, _ok, _detail = "")
{
    if (_ok) pass++; else fail++;
    log((_ok ? "PASS " : "FAIL ") + _name + (_detail != "" ? "   [" + string(_detail) + "]" : ""));
    return _ok;
};

skip = function(_name, _why)
{
    skipped++;
    log("SKIP " + _name + "   [" + _why + "]");
};

// (in a browser os_type is the visitor's OS: test os_browser first)
is_web = os_browser != browser_not_a_browser;
is_windows = !is_web && os_type == os_windows;
no_virtual = is_windows || is_web;     // WinMM and Web MIDI have no virtual ports
loop_name = environment_get_variable("RTMIDI_LOOP_PORT");
if (loop_name == "") loop_name = no_virtual ? "RtMidi Loop" : "RtMidi Test Loop";

hin = -1;           // input reading the loop
hout = -1;          // output writing to the loop (macOS / Linux: our virtual output itself)
vout = -1;
vin = -1;
hout2 = -1;
received = [];      // [bytes, delta, handle] from the callback
received2 = [];
received3 = [];     // after rtmidi_in_set_callback replaced the callback
hotplug = [];       // [direction, name, connected]
buf = buffer_create(1024, buffer_fixed, 1);

on_message = function(_handle, _bytes, _delta) { array_push(received, [_bytes, _delta, _handle]); };
on_message2 = function(_handle, _bytes, _delta) { array_push(received2, [_bytes, _delta, _handle]); };
on_message3 = function(_handle, _bytes, _delta) { array_push(received3, [_bytes, _delta, _handle]); };
on_hotplug = function(_direction, _name, _connected)
{
    array_push(hotplug, [_direction, _name, _connected]);
    log($"     hot-plug: {_connected ? "+" : "-"} {_direction == RtMidiDirection.Input ? "input" : "output"} '{_name}'");
};

saw_hotplug = function(_direction, _name, _connected)
{
    for (var _i = 0; _i < array_length(hotplug); _i++)
    {
        var _e = hotplug[_i];
        // (ALSA lists "client:port name 132:0": the name is only a part of it)
        if (_e[0] == _direction && string_pos(_name, _e[1]) > 0 && _e[2] == _connected) return true;
    }
    return false;
};

/// Sends a GML array through rtmidi_out_send
send = function(_handle, _bytes)
{
    return rtm_send_array(_handle, _bytes);
};

/// Messages the callback test sends, in order, and what must come back
expected = [
    [0x90, 60, 100],
    [0x80, 60, 0],
    [0xB1, 7, 99],
    [0xC2, 5],
    [0xE3, 0, 0],
    [0xE3, 0x7F, 0x7F],
    [0xE3, 0, 0x40],
    [0xD4, 64],
    [0x90, 64, 1],
    [0xF0, 0x7D, 0x01, 0x02, 0x03, 0xF7],
];
second_expected = [
    [0x95, 70, 80],
    [0x95, 71, 81],
    [0x95, 72, 82],
    [0xF0, 0x7D, 0x10, 0x11, 0x12, 0x13, 0x14, 0xF7],
];

pages = [rm_rtm_menu, rm_rtm_ports, rm_rtm_output, rm_rtm_monitor, rm_rtm_virtual];
page = -1;

// RTMIDI_NO_MIDI=1: this run has no MIDI service (Linux without /dev/snd/seq): every call must fail cleanly
phase = environment_get_variable("RTMIDI_NO_MIDI") != "" ? "no_midi" : "basics";
phase_start = current_time;     // real time: a busy test PC draws few frames
outputs_before = 0;
big = 0;
big_result = 0;
big_error = "";
big_max = os_type == os_linux ? 4096 : 65535;     // the most rtmidi_out_send takes (ALSA drops longer ones)
big_sizes = [300, 4096, 16000, 65535, 65536];
timer = 0;          // frames spent in the current phase
busy = false;       // true inside the "slow frame" check
nested = 0;         // frames that ran inside it
