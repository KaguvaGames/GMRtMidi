/// RtMidi demo app: persistent, lives across every page. Starts hot-plug, draws the footer, starts the autotest.

// The menu room places it again each time it is entered: keep the first one
if (instance_number(obj_rtm_app) > 1) { instance_destroy(); exit; }

global.rtm_last_message = "";
global.rtm_events = [];
window_set_caption("RtMidi demo");

rtm_log(rtmidi_get_version() + "  |  backend: " + rtmidi_get_api_name());

// Hot-plug: one callback for the whole game (the ports page shows the log)
rtm_check(rtmidi_hotplug_set_callback(function(_direction, _name, _connected)
{
    rtm_log((_connected ? "+ plugged   " : "- unplugged ") + (_direction == RtMidiDirection.Input ? "input  " : "output ") + _name);
    with (obj_rtm_autotest) on_hotplug(_direction, _name, _connected);
}, 500), "rtmidi_hotplug_set_callback");

// Unattended run (test machines): RTMIDI_AUTOTEST=1 (or the command-line argument --rtmidi-autotest, for the macOS
// runner started with "open") runs every check, saves screenshots, writes <save folder>/autotest_log.txt and quits.
var _autotest = environment_get_variable("RTMIDI_AUTOTEST") != "";
// native: --rtmidi-autotest; HTML5: the page URL has ?rtmidi-autotest=1 (URL parameters are the parameters there; one without = is dropped)
for (var _i = 0; _i <= parameter_count(); _i++) if (string_pos("rtmidi-autotest", parameter_string(_i)) > 0) _autotest = true;
if (_autotest) instance_create_depth(0, 0, 0, obj_rtm_autotest);
