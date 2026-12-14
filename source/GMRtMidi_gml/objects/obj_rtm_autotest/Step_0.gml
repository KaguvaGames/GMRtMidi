if (busy) { nested++; exit; }     // a frame started inside an rtmidi_* call (see "slow_frame")
timer++;
var _next = "";

switch (phase)
{
case "no_midi":
    log("start " + rtmidi_get_version() + ", a run without a MIDI service");
    check("get_api is Unspecified", rtmidi_get_api() == RtMidiApi.Unspecified);
    check("get_api_name is empty", rtmidi_get_api_name() == "");
    check("last error has a text", rtmidi_get_last_error() != "", rtmidi_get_last_error());
    check("port counts are errors", rtmidi_in_port_count() < 0 && rtmidi_out_port_count() < 0, [rtmidi_in_port_count(), rtmidi_out_port_count()]);
    check("port names are empty", rtmidi_in_port_name(0) == "" && rtmidi_out_port_name(0) == "");
    check("find is -1", rtmidi_in_find_port("a") == -1 && rtmidi_out_find_port("a") == -1);
    hin = rtmidi_in_open(0, on_message);
    check("in_open fails", hin < 0, $"{hin} {rtmidi_get_last_error()}");
    hout = rtmidi_out_open(0);
    check("out_open fails", hout < 0, $"{hout} {rtmidi_get_last_error()}");
    vin = rtmidi_in_open_virtual("RtMidi Test In", on_message2);
    check("in_open_virtual fails", vin < 0, $"{vin} {rtmidi_get_last_error()}");
    vout = rtmidi_out_open_virtual("RtMidi Test Loop");
    check("out_open_virtual fails", vout < 0, $"{vout} {rtmidi_get_last_error()}");
    check("send to the failed handle is InvalidHandle", rtmidi_out_note_on(vout, 0, 60, 1) == RtMidiError.InvalidHandle);
    var _h = rtmidi_hotplug_set_callback(on_hotplug, 500);
    check("hotplug_set_callback fails", _h < 0, $"{_h} {rtmidi_get_last_error()}");
    check("hotplug_stop is Ok", rtmidi_hotplug_stop() == RtMidiError.Ok);
    check("set_client_name is Ok", rtmidi_set_client_name("GameMaker") == RtMidiError.Ok);
    _next = "pages";
    break;

case "basics":
    log("start " + rtmidi_get_version() + " on " + rtmidi_get_api_name() + ", loop port '" + loop_name + "'");
    var _ins = rtm_list_inputs(), _outs = rtm_list_outputs();
    log($"     inputs: {_ins}");
    log($"     outputs: {_outs}");
    if (is_web) check("version names Web MIDI", string_pos("Web MIDI", rtmidi_get_version()) == 1, rtmidi_get_version());
    else check("version names RtMidi 6", string_pos("RtMidi 6.", rtmidi_get_version()) == 1, rtmidi_get_version());
    var _api = rtmidi_get_api();
    // (no chained ?: here: the HTML5 compiler refuses it)
    var _want = RtMidiApi.LinuxAlsa;
    if (is_web) _want = RtMidiApi.WebMidi;
    else if (os_type == os_windows) _want = RtMidiApi.WindowsMM;
    else if (os_type == os_macosx || os_type == os_ios) _want = RtMidiApi.MacOSXCore;
    check("backend matches the platform", _api == _want, _api);
    check("backend has a name", rtmidi_get_api_name() != "");
    check("port counts are >= 0", rtmidi_in_port_count() >= 0 && rtmidi_out_port_count() >= 0);
    check("port name out of range is empty", rtmidi_in_port_name(100000) == "" && rtmidi_out_port_name(-1) == "");
    check("find of a missing port is -1", rtmidi_in_find_port("no such port 1234") == -1 && rtmidi_out_find_port("no such port 1234") == -1);
    // (GML evaluates arguments right to left: call first, then read the error)
    var _r = rtmidi_in_open(-1, on_message);
    check("in_open(-1) is PortNotFound", _r == RtMidiError.PortNotFound, rtmidi_get_last_error());
    _r = rtmidi_out_open(100000);
    check("out_open(100000) is PortNotFound", _r == RtMidiError.PortNotFound, rtmidi_get_last_error());
    check("in_close(bad handle) is InvalidHandle", rtmidi_in_close(9999) == RtMidiError.InvalidHandle);
    check("out_note_on(bad handle) is InvalidHandle", rtmidi_out_note_on(9999, 0, 60, 1) == RtMidiError.InvalidHandle);
    check("in_set_callback(bad handle) is InvalidHandle", rtmidi_in_set_callback(9999, on_message) == RtMidiError.InvalidHandle);
    check("is_open(bad handle) is false", !rtmidi_in_is_open(9999) && !rtmidi_out_is_open(9999));
    check("last error is text after a failure", rtmidi_get_last_error() != "");
    check("set_client_name('') is InvalidArgument", rtmidi_set_client_name("") == RtMidiError.InvalidArgument);
    check("hotplug interval out of range is InvalidArgument", rtmidi_hotplug_set_callback(function() {}, 5) == RtMidiError.InvalidArgument);
    if (no_virtual)
    {
        check("in_open_virtual is Unsupported here", rtmidi_in_open_virtual("x", on_message) == RtMidiError.Unsupported);
        check("out_open_virtual is Unsupported here", rtmidi_out_open_virtual("x") == RtMidiError.Unsupported);
    }
    else
    {
        check("out_open_virtual('') is InvalidArgument", rtmidi_out_open_virtual("") == RtMidiError.InvalidArgument);
        vout = rtmidi_out_open_virtual(loop_name);
        var _virtual_error = rtmidi_get_last_error();
        if (os_type != os_ios || vout > 0)
        {
            check("out_open_virtual creates the loop port", vout > 0, _virtual_error);
            check("a virtual output is open", rtmidi_out_is_open(vout));
            check("its name is the one given", rtmidi_out_get_name(vout) == loop_name);
        }
        hout = vout;
        if (os_type == os_ios && vout < 0)
        {
            // The app has no "audio" background mode: iOS refuses virtual ports, and the error must say why
            check("the refusal names the background mode", string_pos("UIBackgroundModes", _virtual_error) > 0, _virtual_error);
            vin = rtmidi_in_open_virtual("RtMidi Test In", on_message2);
            check("in_open_virtual is refused too", vin < 0, rtmidi_get_last_error());
            skip("message checks", "no virtual ports without the audio background mode");
            _next = "close_rest";
            break;
        }
    }
    _next = "slow_frame";
    break;

case "slow_frame":
    // CoreMIDI needs a run loop, and on iOS the game's frames come from the same one: a port call in a slow frame
    // must not start the next frame inside this one
    if (is_web || (os_type != os_macosx && os_type != os_ios)) { _next = "find_loop"; break; }
    busy = true;
    nested = 0;
    for (var _k = 0; _k < 10; _k++)
    {
        var _until = get_timer() + 40000;
        for (var _j = 0; _j < 10000000 && get_timer() < _until; _j++) {}
        rtmidi_in_port_count();
        rtmidi_out_port_name(0);
    }
    busy = false;
    check("no frame runs inside a port call", nested == 0, nested);
    _next = "find_loop";
    break;

case "find_loop":
    // CoreMIDI / ALSA list a new virtual port a moment later; Web MIDI lists nothing until the browser grants access
    var _i = rtmidi_in_find_port(loop_name);
    // macOS / Linux: also wait for hot-plug (500 ms) to report our new port, so the "port went" check later is fair
    if (_i >= 0 && (no_virtual || saw_hotplug(RtMidiDirection.Input, loop_name, true) || timer > 180))
    {
        check("the loop port is in the input list", true, rtmidi_in_port_name(_i));
        outputs_before = rtmidi_out_port_count();
        hin = rtmidi_in_open(_i, on_message);
        check("in_open(loop)", hin > 0, rtmidi_get_last_error());
        if (no_virtual)
        {
            var _o = rtmidi_out_find_port(loop_name);
            check("the loop port is in the output list", _o >= 0);
            hout = rtmidi_out_open(_o);
            check("out_open(loop)", hout > 0, rtmidi_get_last_error());
        }
        if (hin <= 0 || hout <= 0) { _next = "close"; break; }
        check("in_is_open", rtmidi_in_is_open(hin));
        check("in_get_name names the loop", string_pos(string_lower(loop_name), string_lower(rtmidi_in_get_name(hin))) > 0, rtmidi_in_get_name(hin));
        check("in handle refused by output calls", rtmidi_out_note_on(hin, 0, 60, 1) == RtMidiError.InvalidHandle);
        check("out handle refused by input calls", rtmidi_in_ignore_types(hout, true, true, true) == RtMidiError.InvalidHandle);
        check("in_ignore_types (keep sysex)", rtmidi_in_ignore_types(hin, false, true, true) == RtMidiError.Ok);

        var _r = [];
        array_push(_r, rtmidi_out_note_on(hout, 0, 60, 100));
        array_push(_r, rtmidi_out_note_off(hout, 0, 60, 0));
        array_push(_r, rtmidi_out_control_change(hout, 1, 7, 99));
        array_push(_r, rtmidi_out_program_change(hout, 2, 5));
        array_push(_r, rtmidi_out_pitch_bend(hout, 3, -8192));
        array_push(_r, rtmidi_out_pitch_bend(hout, 3, 8191));
        array_push(_r, rtmidi_out_pitch_bend(hout, 3, 0));
        array_push(_r, rtmidi_out_channel_pressure(hout, 4, 64));
        array_push(_r, send(hout, [0x90, 64, 1]));
        array_push(_r, send(hout, [0xF0, 0x7D, 0x01, 0x02, 0x03, 0xF7]));
        var _all = true;
        for (var _k = 0; _k < array_length(_r); _k++) if (_r[_k] != RtMidiError.Ok) _all = false;
        check("10 sends return Ok", _all, _r);
        _next = "callback_wait";
    }
    else if (_i < 0 && timer > (is_web ? 900 : 120))
    {
        skip("message checks", "no '" + loop_name + "' input port (Windows: run tools/windows/loopback_port.ps1)");
        _next = "virtual_in";
    }
    break;

case "callback_wait":
    if (array_length(received) >= array_length(expected) || timer > 180)
    {
        // ALSA makes a port of ours for every connection: it must not show up as a device
        if (!no_virtual) check("opening an input adds no output port", rtmidi_out_port_count() == outputs_before && rtmidi_out_find_port("GameMaker Input") == -1, rtm_list_outputs());
        check("callback got every message", array_length(received) == array_length(expected), $"{array_length(received)} of {array_length(expected)}");
        for (var _k = 0; _k < min(array_length(received), array_length(expected)); _k++)
        {
            var _m = received[_k];
            check($"callback message {_k + 1} = {rtm_hex(expected[_k])}", array_equals(_m[0], expected[_k]), rtm_hex(_m[0]));
        }
        if (array_length(received) > 0)
        {
            var _m = received[0];
            check("callback handle and delta", _m[2] == hin && is_numeric(_m[1]) && _m[1] >= 0, $"handle {_m[2]} delta {_m[1]}");
        }
        // Replacing the callback
        check("in_set_callback replaces it", rtmidi_in_set_callback(hin, on_message3) == RtMidiError.Ok);
        rtmidi_out_note_on(hout, 5, 70, 80);
        rtmidi_out_note_on(hout, 5, 71, 81);
        rtmidi_out_note_on(hout, 5, 72, 82);
        send(hout, second_expected[3]);
        _next = "second_wait";
    }
    break;

case "second_wait":
    if (array_length(received3) >= array_length(second_expected) || timer > 180)
    {
        check("the new callback got 4 messages", array_length(received3) == 4, array_length(received3));
        check("the old callback got none", array_length(received) == array_length(expected), array_length(received));
        for (var _k = 0; _k < min(4, array_length(received3)); _k++)
            check($"new callback message {_k + 1}", array_equals(received3[_k][0], second_expected[_k]), rtm_hex(received3[_k][0]));

        // Argument checks on a good handle
        check("channel 16 is InvalidArgument", rtmidi_out_note_on(hout, 16, 60, 1) == RtMidiError.InvalidArgument);
        check("note 128 is InvalidArgument", rtmidi_out_note_on(hout, 0, 128, 1) == RtMidiError.InvalidArgument);
        check("pitch bend 8192 is InvalidArgument", rtmidi_out_pitch_bend(hout, 0, 8192) == RtMidiError.InvalidArgument);
        check("data byte first is InvalidArgument", send(hout, [0x10, 0x20]) == RtMidiError.InvalidArgument);
        check("sysex without F7 is InvalidArgument", send(hout, [0xF0, 0x7D, 0x01]) == RtMidiError.InvalidArgument);
        check("size 0 is InvalidArgument", rtmidi_out_send(hout, buf, 0, 0) == RtMidiError.InvalidArgument);
        check("past the buffer end is InvalidArgument", rtmidi_out_send(hout, buf, 1020, 8) == RtMidiError.InvalidArgument);
        received3 = [];
        check("all_notes_off", rtmidi_out_all_notes_off(hout) == RtMidiError.Ok);
        _next = "drain";
    }
    break;

case "drain":
    if (array_length(received3) >= 48 || timer > 120)
    {
        check("all_notes_off arrived (48 messages)", array_length(received3) == 48, array_length(received3));
        received3 = [];
        big = 0;
        _next = no_virtual ? "virtual_in" : "big_sysex";
    }
    break;

case "big_sysex":
    // A long sysex arrives whole, or the send says it failed: never a silent loss
    if (timer == 1)
    {
        var _size = big_sizes[big];
        var _b = buffer_create(_size, buffer_fixed, 1);
        for (var _k = 0; _k < _size; _k++) buffer_write(_b, buffer_u8, _k mod 128);
        buffer_poke(_b, 0, buffer_u8, 0xF0);
        buffer_poke(_b, _size - 1, buffer_u8, 0xF7);
        received3 = [];
        big_result = rtmidi_out_send(hout, _b, 0, _size);
        big_error = rtmidi_get_last_error();
        buffer_delete(_b);
    }
    if (array_length(received3) >= 1 || timer > 90 || big_result != RtMidiError.Ok)
    {
        var _size = big_sizes[big];
        var _ok = false, _got = "nothing";
        if (array_length(received3) >= 1)
        {
            var _m = received3[0][0];
            _got = $"{array_length(_m)} bytes in {array_length(received3)} message(s)";
            _ok = array_length(received3) == 1 && array_length(_m) == _size;
            for (var _k = 1; _ok && _k < _size - 1; _k++) if (_m[_k] != _k mod 128) _ok = false;
        }
        if (_size > big_max) check($"sysex of {_size} bytes is InvalidArgument", big_result == RtMidiError.InvalidArgument, big_error);
        else check($"sysex of {_size} bytes arrives whole", _ok, $"send {big_result} '{big_error}', got {_got}");
        big++;
        if (big >= array_length(big_sizes)) _next = "virtual_in";
        else timer = 0;
    }
    break;

case "virtual_in":
    if (no_virtual) { _next = "unplug"; break; }
    vin = rtmidi_in_open_virtual("RtMidi Test In Señal", on_message2);     // (RtMidi garbled letters outside ASCII on CoreMIDI)
    check("in_open_virtual", vin > 0, rtmidi_get_last_error());
    if (vin > 0)
    {
        _next = "virtual_in_find";
    }
    else _next = "close";
    break;

case "virtual_in_find":
    var _o = rtmidi_out_find_port("RtMidi Test In");
    if (_o >= 0)
    {
        check("the accent in its name is kept", string_pos("Señal", rtmidi_out_port_name(_o)) > 0, rtmidi_out_port_name(_o));
        check("set_client_name with an accent", rtmidi_set_client_name("Músico") == RtMidiError.Ok);     // names the connection port
        hout2 = rtmidi_out_open(_o);
        check("out_open(our virtual input)", hout2 > 0, rtmidi_get_last_error());
        check("send to it", rtmidi_out_note_on(hout2, 9, 36, 127) == RtMidiError.Ok);
        check("opening an output adds no input port", rtmidi_in_find_port("Músico Output") == -1, rtm_list_inputs());
        _next = "virtual_in_wait";
    }
    else if (timer > 120)
    {
        check("our virtual input is in the output list", false);
        _next = "close";
    }
    break;

case "virtual_in_wait":
    if (array_length(received2) >= 1 || timer > 120)
    {
        check("virtual input got the note", array_length(received2) == 1 && array_equals(received2[0][0], [0x99, 36, 127]),
              array_length(received2) > 0 ? rtm_hex(received2[0][0]) : "nothing");
        _next = "close";
    }
    break;

case "unplug":
    // Windows: ask the test script to plug a second loopback port in ("RtMidi Plug"), then take it away.
    // WinMM keeps its device list per process. Inside the GameMaker runner a port added after start was never
    // listed in our tests (a plain process sees it ~2 s later), and a removed teVirtualMIDI port stays listed
    // until restart. So on Windows both checks pass when seen and are skipped (known limit) when not.
    if (timer == 1)
    {
        var _f = file_text_open_write(game_save_id + "autotest_plug_request");
        file_text_write_string(_f, "RtMidi Plug");
        file_text_close(_f);
        log("plug request: RtMidi Plug");     // the web test script watches the console for this line
    }
    if (saw_hotplug(RtMidiDirection.Input, "RtMidi Plug", true) || saw_hotplug(RtMidiDirection.Output, "RtMidi Plug", true) || timer > 900)
    {
        var _why = "WinMM in the GameMaker runner does not list devices added after start; restart the game";
        // Web MIDI reports devices both ways (statechange): there a miss is a failure
        if (saw_hotplug(RtMidiDirection.Input, "RtMidi Plug", true) || is_web) check("hot-plug saw a new input port", saw_hotplug(RtMidiDirection.Input, "RtMidi Plug", true));
        else skip("hot-plug saw a new input port", _why);
        if (saw_hotplug(RtMidiDirection.Output, "RtMidi Plug", true) || is_web) check("hot-plug saw a new output port", saw_hotplug(RtMidiDirection.Output, "RtMidi Plug", true));
        else skip("hot-plug saw a new output port", _why);
        _next = saw_hotplug(RtMidiDirection.Input, "RtMidi Plug", true) ? "unplug_wait" : "close";
    }
    break;

case "unplug_wait":
    // the script closes "RtMidi Plug" 25 s after it opened (web: 8 s)
    if (saw_hotplug(RtMidiDirection.Input, "RtMidi Plug", false) || current_time - phase_start > (is_web ? 15000 : 32000))
    {
        // Windows keeps a removed teVirtualMIDI port listed in a running process: in the runner (WinMM) and in Chrome /
        // Edge on Windows too (seen 2026-12-09, Edge 158). Elsewhere (macOS browsers, real devices) a miss is a failure.
        if (saw_hotplug(RtMidiDirection.Input, "RtMidi Plug", false) || (is_web && os_type != os_windows)) check("hot-plug saw the port go", saw_hotplug(RtMidiDirection.Input, "RtMidi Plug", false));
        else skip("hot-plug saw the port go", "Windows keeps a removed teVirtualMIDI port listed in a running process (WinMM, and the browser)");
        _next = "close";
    }
    break;

case "close":
    if (vout > 0)
    {
        // macOS / Linux: closing our virtual output takes away the source hin reads: hin must turn "lost"
        check("out_close(virtual)", rtmidi_out_close(vout) == RtMidiError.Ok);
        check("second out_close is InvalidHandle", rtmidi_out_close(vout) == RtMidiError.InvalidHandle);
        _next = "hotplug_wait";
        break;
    }
    _next = "close_rest";
    break;

case "hotplug_wait":
    if (saw_hotplug(RtMidiDirection.Input, loop_name, false) || timer > 180)
    {
        check("hot-plug saw the virtual port come", saw_hotplug(RtMidiDirection.Input, loop_name, true));
        check("hot-plug saw the virtual port go", saw_hotplug(RtMidiDirection.Input, loop_name, false));
        if (hin > 0) check("an input whose source went away is not open", !rtmidi_in_is_open(hin));
        _next = "close_rest";
    }
    break;

case "close_rest":
    if (hin > 0)
    {
        check("in_close", rtmidi_in_close(hin) == RtMidiError.Ok);
        check("closed input is not open", !rtmidi_in_is_open(hin));
        check("second in_close is InvalidHandle", rtmidi_in_close(hin) == RtMidiError.InvalidHandle);
    }
    if (hout > 0 && hout != vout) check("out_close", rtmidi_out_close(hout) == RtMidiError.Ok);
    if (hout2 > 0) check("out_close(to virtual input)", rtmidi_out_close(hout2) == RtMidiError.Ok);
    if (vin > 0) check("in_close(virtual)", rtmidi_in_close(vin) == RtMidiError.Ok);
    _next = "pages";
    break;

case "pages":
    // Screenshot of every page
    if (timer == 1)
    {
        page++;
        if (page >= array_length(pages)) { _next = "done"; break; }
        log("     page " + room_get_name(pages[page]));
        room_goto(pages[page]);
    }
    if (timer == 45)
    {
        if (!is_web) screen_save(game_save_id + "autotest_" + room_get_name(room) + ".png");   // web: the script screenshots
        timer = 0;
    }
    break;

case "done":
    log($"done pass={pass} fail={fail} skip={skipped}");
    buffer_delete(buf);
    game_end();
    _next = "ended";
    break;
}

if (_next != "")
{
    phase = _next;
    timer = 0;
    phase_start = current_time;
}
