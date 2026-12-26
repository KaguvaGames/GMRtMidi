# GMRtMidi

MIDI input and output for GameMaker, built on [RtMidi](https://github.com/thestk/rtmidi) 6.0.0 (vendored, unmodified).
List ports, open them, send notes / controllers / sysex, receive messages through a callback, create virtual ports and
get told when devices are plugged in or out. On HTML5 the same API runs on the browser's Web MIDI API.

SoundFont playback (FluidSynth) is a separate extension.

## When to use it

**A good choice for:**

- Games played with a real MIDI keyboard or pads, and tools that send notes to synthesizers.
- Music programs that talk to other apps on the same computer through virtual MIDI ports (macOS, Linux and iOS).

**Better with something else:**

- Playing .mid files or instrument sounds in the game: use GMFluidSynth, because this one only sends and receives MIDI messages.
- Android games and web games in Safari: it does nothing there, so offer the computer keyboard or touch.
- Windows games where players plug a keyboard in during play: Windows may not show it until the game restarts.

## Platforms

| Platform | Backend | Status |
|---|---|---|
| Windows x64 | WinMM | Built and autotested (0 failures; 59 pass with 2 skips, or 61 with 1 when WinMM lists the port plugged in while it runs, see below) |
| macOS (arm64 + x86_64) | CoreMIDI | Built and autotested (79/79 pass) |
| iOS (device + simulator) | CoreMIDI | Built and autotested in an iOS 27.2 simulator (79/79 pass; 18/18 without the audio background mode, where virtual ports are refused). Not run on a real iPhone yet |
| Linux x64 (Ubuntu 22.04 or newer) | ALSA | Built on 22.04, autotested on 24.04 (78/78 pass; 14/14 without an ALSA sequencer). No real MIDI device tested |
| HTML5 (Chrome, Edge, Firefox) | Web MIDI (`GMRtMidi.js`) | Autotested in headless Edge 159 on Windows with loopMIDI ports (61 pass, 1 skipped: port removal, see below) |
| HTML5 in Safari | none | Safari has no Web MIDI: calls answer `Unsupported` (tested with the API missing, not in Safari itself) |
| Android, consoles | none | Every call returns `undefined` and does nothing |

Android: RtMidi 6 has an experimental AMidi backend (Android 10+), but it needs a Java listener class and has not
been wired into this extension.

## Using it

Copy `source/GMRtMidi_gml/extensions/GMRtMidi` and `ExtensionCore`, plus the scripts `GMRtMidi_API`, `GMRtMidi_web`,
`ExtensionCore_api` and `ExtensionCore_exports`, into your project (or import them from the demo project).

```gml
// List and open by name: indexes change when devices come and go
var _i = rtmidi_in_find_port("keyboard");
if (_i >= 0) {
    midi_in = rtmidi_in_open(_i, function(_handle, _bytes, _delta) {
        // runs on the game thread at the start of the next frame; _bytes is an array of 0..255
        if ((_bytes[0] & 0xF0) == 0x90 && _bytes[2] > 0) show_debug_message($"note on {_bytes[1]}");
    });
}

var _o = rtmidi_out_find_port("wavetable");   // "Microsoft GS Wavetable Synth" on Windows
midi_out = rtmidi_out_open(max(_o, 0));
rtmidi_out_program_change(midi_out, 0, 19);   // church organ
rtmidi_out_note_on(midi_out, 0, 60, 100);

rtmidi_hotplug_set_callback(function(_dir, _name, _connected) {
    show_debug_message($"{_dir == RtMidiDirection.Input ? "in" : "out"} {_name} {_connected ? "+" : "-"}");
}, 500);
```

- Open calls return a handle > 0 or a negative `RtMidiError`. Other calls return an `RtMidiError` (`Ok` = 0);
  `rtmidi_get_last_error()` has the text.
- Callbacks are the queue: messages and hot-plug events arrive as callbacks on the game thread. There is nothing to poll.
- Inputs ignore sysex, timing clock and active sensing by default: `rtmidi_in_ignore_types(handle, sysex, timing, sensing)`.
- `rtmidi_out_send(handle, buffer, offset, size)` sends any one message, including a whole sysex `F0 ... F7`
  (up to 65,535 bytes; 4,096 on Linux, see below). Longer messages are refused with `InvalidArgument`. Helpers: `note_on`, `note_off`, `control_change`, `program_change`, `pitch_bend` (-8192..8191),
  `channel_pressure`, `all_notes_off` (panic on all 16 channels).
- Virtual ports (`rtmidi_in_open_virtual`, `rtmidi_out_open_virtual`) let other apps connect to the game. macOS,
  iOS (see below) and Linux only; on Windows they return `Unsupported` (use loopMIDI ports instead).
- When a device is unplugged, its handles stop being open (`rtmidi_in_is_open` returns false): close them and open
  the port again when hot-plug reports it back.
- `rtmidi_shutdown()` runs by itself at game end.

The whole API with comments is in [spec.gmidl](source/GMRtMidi_gml/extensions/GMRtMidi/source/spec.gmidl).

### HTML5 (Web MIDI)

`extensions/GMRtMidi/GMRtMidi.js` implements the same functions for the browser. Differences from native:

- The page needs a secure context (https, or localhost) and the visitor's permission. The first `rtmidi_*` call asks
  for MIDI access with sysex; if the visitor refuses sysex it asks again without it, and sending a sysex then
  returns `Unsupported`. Until access is granted the port lists are empty. Ports found when access arrives are reported
  through the hot-plug callback as plugged in, so set a hot-plug callback early and open ports from it.
- No virtual ports (`Unsupported`), and `rtmidi_set_client_name` only checks its argument (the browser names the client).
- Hot-plug comes from the browser's `statechange` event straight away; the interval is checked but not used.
- Safari has no Web MIDI: `rtmidi_get_api()` is `RtMidiApi.Unspecified` and the other calls answer `Unsupported`.
- extgen has no web target, so the web build needs three fixes to extgen's generated GML. `scripts/GMRtMidi_web` does
  two at game start (the callback dispatcher and the shared buffers), and `tools/patch_extcore_web.pl` patches
  `ExtensionCore_api` (unique callback handles in a browser; native is unchanged). **Run it again after every extgen
  run**: `perl tools/patch_extcore_web.pl source/GMRtMidi_gml/scripts/ExtensionCore_api/ExtensionCore_api.gml`.
  The same fixes are in GMSensors and GMMaps; they belong in extgen's templates.

### iOS (CoreMIDI)

- Minimum iOS 15, GameMaker's own. Reading and playing MIDI devices needs no permission and nothing in Info.plist.
- **Virtual ports need the `audio` background mode.** Without it iOS refuses them: the open calls return `DriverError` and
  `rtmidi_get_last_error()` says why. The optional extension `GMRtMidiBackgroundAudio` holds only that Info.plist entry
  (`UIBackgroundModes` = `audio`). Copy it only if the game makes virtual ports: Apple's review asks what an app with a
  background mode uses it for. If another extension already adds `UIBackgroundModes`, put `audio` in that one's list
  instead, since the key can exist only once.
- Bluetooth MIDI devices are out of scope: the extension has no pairing screen.

### Linux (ALSA)

- Needs `libasound.so.2` (on every desktop distribution) and the kernel's sequencer (`/dev/snd/seq`). Without the
  sequencer nothing crashes: port counts and open calls return a negative `RtMidiError`, `rtmidi_get_api()` is
  `Unspecified` and `rtmidi_get_last_error()` has the reason. The game asks again at most once a second.
  `rtmidi_hotplug_set_callback` fails too: call it again if MIDI appears later.
- Port names are ALSA's: `client:port name 132:0`. The numbers can change between runs: open by a part of the name.
- ALSA makes a port of ours for each connection. The extension leaves the game's own ones out of its lists; other programs
  still see them ("GameMaker Input", "GameMaker Output").
- A message can be 4,096 bytes at most. ALSA delivers it in one piece and drops it when it doesn't fit the
  receiver's buffer, and RtMidi can't tell. Leave time between long sysex messages for the same reason.

### Windows hot-plug limit

WinMM keeps one device list per process. Inside the GameMaker runner, a device added after the game started was
sometimes never listed in our tests (missed on 2026-12-09, seen on 2026-12-12), and a removed loopMIDI port stayed listed.
A device that doesn't show up appears after a restart of the game. macOS (CoreMIDI) reports both ways while running.
Edge on Windows (Web MIDI) does see a loopMIDI port plugged in while the page runs, but it also keeps a removed one listed.
Tried without effect: a dedicated WinMM thread pumping messages, with and without COM initialised.

## Demo

`source/GMRtMidi_gml/GMRtMidi.yyp` opens on a menu with four rooms:

- **Ports**: the input and output lists, refreshed live, with the hot-plug log.
- **Output**: pick a port, play a two-octave keyboard (mouse or A W S E D F T G Y H U J K, Z / X octave), channel,
  program, mod wheel and volume sliders, pitch bend, a chord, GM System On (sysex) and panic.
- **Monitor**: open an input and see every message decoded, with a sysex on/off switch.
- **Virtual**: creates "GameMaker Out" / "GameMaker In" (not on Windows or HTML5), plays an arpeggio and loops it back.

### Autotest

Start the game with `--rtmidi-autotest` (or the environment variable `RTMIDI_AUTOTEST=1`). It checks the API
against a loopback port, writes `autotest_log.txt` to the save folder, screenshots each room and quits.

- macOS: needs nothing; it loops a virtual output back into itself. `tools/mac/rtm_run_mac.sh` builds the dylib
  and the game with Igor and runs it.
- iOS: `tools/mac/rtm_ios.sh build`, then `tools/mac/rtm_ios.sh run` (simulator `gmrtmidi_autotest_sim`, never a real
  device). It loops virtual ports like macOS. `run noaudio` takes the background mode out and checks the refusal. On a real
  phone start the app with the environment variable `RTMIDI_AUTOTEST=1`.
- Linux: needs nothing either. Put `libGMRtMidi.so` in the extension folder before you build the game.
  `tools/linux/no_sequencer.sh <command>` runs a command with `/dev/snd` hidden from it alone (needs sudo); with
  `RTMIDI_NO_MIDI=1` as well, the autotest checks that every call fails cleanly.
- Windows: needs a loopback port named "RtMidi Loop". `tools/windows/loopback_port.ps1` creates one with
  teVirtualMIDI (installed with [loopMIDI](https://www.tobias-erichsen.de/software/loopmidi.html)).
  `tools/windows/rtm_run.ps1` builds with Igor, creates the ports and runs the test; `rtm_task.ps1` runs it in the
  desktop session when started over SSH.
- HTML5: open the page with `?rtmidi-autotest=1` (GameMaker drops a URL parameter without `=`) and allow MIDI with
  sysex. The log goes to the browser console. `tools/windows/rtm_web_run.ps1` builds the HTML5 export with Igor,
  serves it on localhost:18765 (`web_serve.ps1`), opens headless Edge with MIDI and sysex granted through the
  DevTools protocol, creates the loopMIDI ports and prints the log (`rtm_task.ps1 -Script rtm_web_run.ps1` over SSH).
  It needs only PowerShell 5.1 and Edge. A real permission prompt was not tested (the script grants it).
- `RTMIDI_LOOP_PORT` picks a different loopback port name.

## Building the native libraries

Generated with extgen: edit only `spec.gmidl` and `src/` (plus `third_party/`), then regenerate with
`extgen --config config.json` in `source/GMRtMidi_gml/extensions/GMRtMidi/source`.

```
cmake --preset win-x64-release && cmake --build --preset win-x64-release     # Windows (Visual Studio 2022)
cmake --preset macos-release && cmake --build --preset macos-release         # macOS universal
cmake --preset linux-clang-x64-release && cmake --build --preset linux-clang-x64-release   # Linux, libasound2-dev
cmake --preset ios-xcframework-native-release
cmake --build out/build/ios-xcframework-native-release --config Release --target package_ios_xcframework
```

extgen sets no minimum iOS version, so run `perl tools/patch_ios_min.pl <source>/cmake/apple_mobile/extgen_xcframework_package.cmake`
after every extgen run (`rtm_ios.sh build` does it).

The post-build steps copy `GMRtMidi.dll`, `libGMRtMidi.dylib`, `libGMRtMidi.so` into the extension folder and the
iOS zip into `iOSSourceFromMac/`. RtMidi is compiled as an object library inside `GMRtMidi`, so the iOS static
library carries it; the extension links `CoreMIDI.framework` on iOS.

## Support

GMRtMidi is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva Games
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licence

GMRtMidi: free to use, also in games you sell. Your game's credits must say "Uses GMRtMidi by Kaguva Games". See [LICENSE](LICENSE).
RtMidi: its own MIT-style licence, in
[third_party/rtmidi/LICENSE](source/GMRtMidi_gml/extensions/GMRtMidi/source/third_party/rtmidi/LICENSE).
