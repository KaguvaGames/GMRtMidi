// GMRtMidi for HTML5: the same rtmidi_* API on the browser's Web MIDI API.
//
// GameMaker calls these functions by the extension's external names (__EXT_NATIVE__<name>). The functions that take a
// callback come through extgen's GML wrappers: their arguments arrive packed in a buffer (an ArrayBuffer on HTML5),
// and calls back into GML go through the same wire format as the native library (__GMRtMidi_invocation_handler,
// polled each frame by ExtensionCore's dispatcher).
//
// Web MIDI has no virtual ports (Unsupported). Sysex needs the browser's permission: access is requested with sysex
// first and without it if that is refused. Browsers without Web MIDI (Safari) answer Unsupported everywhere.
// Hot-plug comes from the statechange event (no polling): the interval is checked but not used.
(function (global) {
    "use strict";

    var VERSION = "Web MIDI (GMRtMidi 0.1.0)";
    var Err = { Ok: 0, InvalidHandle: -1, InvalidArgument: -2, PortNotFound: -3, DriverError: -4, SystemError: -5,
        Unsupported: -6, Failed: -7 };
    var API_UNSPECIFIED = 0, API_WEBMIDI = 6;
    var DIR_INPUT = 0, DIR_OUTPUT = 1;

    // GameMaker buffer type ids and ExtensionCore wire tags
    var T_U8 = 1, T_S32 = 6, T_F64 = 9, T_BOOL = 10, T_STRING = 11;
    var T_ARRAY = 254, T_TYPED_ARRAY = 250;
    var CMD_CALL = 1, CMD_RELEASE = 2;

    var supported = !!(global.navigator && typeof global.navigator.requestMIDIAccess === "function");
    var access = null;          // MIDIAccess once granted
    var accessState = supported ? "idle" : "unsupported";   // idle | pending | granted | denied | unsupported
    var sysexAllowed = false;
    var lastError = "";

    var ports = {};             // handle -> { id, isInput, port, name, lost, callback (8 bytes), ignore }
    var nextId = 1;
    var hotplug = null;         // { callback (8 bytes), known: {in: [], out: []} }
    var queue = [];             // pending packets: { handle (8 bytes), cmd, args: [[type, value], ...] }
    var pendingData = null;     // the data buffer from __GMRtMidi_queue_buffer (rtmidi_out_send)
    var utf8 = new TextEncoder(), utf8d = new TextDecoder();

    function fail(code, text) { lastError = text; return code; }
    function ok(v) { lastError = ""; return v === undefined ? Err.Ok : v; }

    // ---- access -----------------------------------------------------------------------------------------------------
    function requestAccess() {
        if (accessState !== "idle") return;
        accessState = "pending";
        var nav = global.navigator;
        nav.requestMIDIAccess({ sysex: true }).then(function (a) { sysexAllowed = true; granted(a); }, function () {
            nav.requestMIDIAccess({ sysex: false }).then(function (a) { sysexAllowed = false; granted(a); },
                function (e) { accessState = "denied"; lastError = "MIDI access refused: " + (e && e.message); });
        });
    }

    function granted(a) {
        access = a;
        accessState = "granted";
        a.onstatechange = onStateChange;
        onStateChange();
    }

    // Before access is granted the lists are empty; the call that finds them empty starts the request.
    function ready() {
        if (accessState === "unsupported") return fail(Err.Unsupported, "this browser has no Web MIDI");
        if (accessState === "idle") requestAccess();
        if (accessState === "denied") return fail(Err.DriverError, lastError || "MIDI access refused");
        return Err.Ok;
    }

    function list(input) {
        if (!access) return [];
        var out = [];
        (input ? access.inputs : access.outputs).forEach(function (p) { if (p.state === "connected") out.push(p); });
        return out;
    }

    // ---- wire: reading packed arguments ------------------------------------------------------------------------------
    function Reader(ab, size) { this.v = new DataView(ab, 0, Math.min(size, ab.byteLength)); this.o = 0; }
    Reader.prototype.s32 = function () { var x = this.v.getInt32(this.o, true); this.o += 4; return x; };
    Reader.prototype.u32 = function () { var x = this.v.getUint32(this.o, true); this.o += 4; return x; };
    Reader.prototype.handle = function () {
        var b = new Uint8Array(this.v.buffer, this.v.byteOffset + this.o, 8).slice(); this.o += 8; return b;
    };
    Reader.prototype.str = function () {
        var n = this.u32();
        var s = utf8d.decode(new Uint8Array(this.v.buffer, this.v.byteOffset + this.o, n));
        this.o += n + 1;    // buffer_string writes a terminating 0
        return s;
    };

    // ---- wire: calls back into GML ------------------------------------------------------------------------------------
    function call(handle, args) { if (handle) queue.push({ handle: handle, cmd: CMD_CALL, args: encodeArgs(args) }); }
    function release(handle) { if (handle) queue.push({ handle: handle, cmd: CMD_RELEASE, args: null }); }

    function valueSize(a) {
        switch (a[0]) {
            case T_S32: return 5;
            case T_F64: return 9;
            case T_BOOL: return 2;
            case T_STRING: return 1 + 4 + a[1].length + 1;
            case T_TYPED_ARRAY: return 1 + 2 + 1 + a[1].length;
        }
        return 0;
    }

    function encodeArgs(args) {
        return args.map(function (a) { return a[0] === T_STRING ? [T_STRING, utf8.encode(a[1])] : a; });
    }

    function packetSize(p) {
        var n = 8 + 1;
        if (p.cmd === CMD_CALL) { n += 3; p.args.forEach(function (a) { n += valueSize(a); }); }
        return n;
    }

    function writePackets(ab, cap) {
        var total = 3, i;
        for (i = 0; i < queue.length; i++) total += packetSize(queue[i]);
        if (total > cap) return -total;
        var v = new DataView(ab), u = new Uint8Array(ab), o = 0;
        v.setUint8(o, T_ARRAY); o += 1;
        v.setUint16(o, queue.length, true); o += 2;
        for (i = 0; i < queue.length; i++) {
            var p = queue[i];
            u.set(p.handle, o); o += 8;
            v.setUint8(o, p.cmd); o += 1;
            if (p.cmd !== CMD_CALL) continue;
            v.setUint8(o, T_ARRAY); o += 1;
            v.setUint16(o, p.args.length, true); o += 2;
            p.args.forEach(function (a) {
                v.setUint8(o, a[0]); o += 1;
                switch (a[0]) {
                    case T_S32: v.setInt32(o, a[1], true); o += 4; break;
                    case T_F64: v.setFloat64(o, a[1], true); o += 8; break;
                    case T_BOOL: v.setUint8(o, a[1] ? 1 : 0); o += 1; break;
                    case T_STRING:
                        v.setUint32(o, a[1].length, true); o += 4;
                        u.set(a[1], o); o += a[1].length; v.setUint8(o, 0); o += 1; break;
                    case T_TYPED_ARRAY:
                        v.setUint16(o, a[1].length, true); o += 2;
                        v.setUint8(o, T_U8); o += 1;
                        u.set(a[1], o); o += a[1].length; break;
                }
            });
        }
        queue.length = 0;
        return total;
    }

    // ---- input messages -----------------------------------------------------------------------------------------------
    function onMessage(p, e) {
        var d = e.data;
        if (!d || d.length === 0) return;
        var s = d[0];
        if (p.ignore.sysex && s === 0xF0) return;
        if (p.ignore.timing && (s === 0xF8 || s === 0xF1)) return;
        if (p.ignore.sensing && s === 0xFE) return;
        var t = e.timeStamp / 1000;
        var delta = p.lastTime < 0 ? 0 : Math.max(0, t - p.lastTime);
        p.lastTime = t;
        call(p.callback, [[T_S32, p.id], [T_TYPED_ARRAY, new Uint8Array(d)], [T_F64, delta]]);
    }

    // ---- hot-plug -----------------------------------------------------------------------------------------------------
    function names(input) { return list(input).map(function (p) { return p.name; }); }

    function diff(dir, before, after) {
        var rest = after.slice();
        before.forEach(function (n) {
            var i = rest.indexOf(n);
            if (i >= 0) rest.splice(i, 1); else call(hotplug.callback, [[T_S32, dir], [T_STRING, n], [T_BOOL, false]]);
        });
        rest.forEach(function (n) { call(hotplug.callback, [[T_S32, dir], [T_STRING, n], [T_BOOL, true]]); });
    }

    function onStateChange() {
        // open handles whose device went away stop being open
        Object.keys(ports).forEach(function (k) {
            var p = ports[k];
            if (p.port.state === "disconnected") p.lost = true;
        });
        if (!hotplug) return;
        var nowIn = names(true), nowOut = names(false);
        diff(DIR_INPUT, hotplug.known.in, nowIn);
        diff(DIR_OUTPUT, hotplug.known.out, nowOut);
        hotplug.known = { in: nowIn, out: nowOut };
    }

    // ---- ports --------------------------------------------------------------------------------------------------------
    function findPort(input, part) {
        if (ready() !== Err.Ok) return -1;
        part = String(part).toLowerCase();
        var l = list(input);
        for (var i = 0; i < l.length; i++) if (l[i].name.toLowerCase().indexOf(part) >= 0) return ok(i);
        return ok(-1);
    }

    function portCount(input) { var r = ready(); return r !== Err.Ok ? r : ok(list(input).length); }

    function portName(input, index) {
        if (ready() !== Err.Ok) return "";
        var l = list(input);
        index = Number(index);
        return (index >= 0 && index < l.length) ? ok(l[index].name) : (fail(Err.PortNotFound, "no port " + index), "");
    }

    function getPort(handle, input) {
        var p = ports[Number(handle)];
        return (p && p.isInput === input) ? p : null;
    }

    function openPort(input, index, callback) {
        var r = ready();
        if (r !== Err.Ok) return r;
        var l = list(input);
        index = Number(index);
        if (!(index >= 0 && index < l.length)) return fail(Err.PortNotFound, "no " + (input ? "input" : "output") +
            " port " + index + (accessState === "pending" ? " (waiting for MIDI access)" : ""));
        var p = { id: nextId++, isInput: input, port: l[index], name: l[index].name, lost: false, callback: callback,
            ignore: { sysex: true, timing: true, sensing: true }, lastTime: -1 };
        ports[p.id] = p;
        if (input) p.port.onmidimessage = function (e) { onMessage(p, e); };
        p.port.open().catch(function (e) { p.lost = true; lastError = "could not open " + p.name + ": " + e.message; });
        return ok(p.id);
    }

    function closePort(handle, input) {
        var p = getPort(handle, input);
        if (!p) return fail(Err.InvalidHandle, "not an open " + (input ? "input" : "output") + " handle");
        delete ports[p.id];
        if (input) { p.port.onmidimessage = null; release(p.callback); }
        // close the device only when no other handle uses it
        var shared = Object.keys(ports).some(function (k) { return ports[k].port === p.port; });
        if (!shared) p.port.close().catch(function () {});
        return ok();
    }

    function isOpen(handle, input) {
        var p = getPort(handle, input);
        return !!(p && !p.lost && p.port.state === "connected");
    }

    function checkRange(v, lo, hi, what) {
        v = Number(v);
        if (!(v >= lo && v <= hi) || Math.floor(v) !== v) { fail(Err.InvalidArgument, what + " must be " + lo + ".." + hi); return false; }
        return true;
    }

    function send(handle, bytes) {
        var p = getPort(handle, false);
        if (!p) return fail(Err.InvalidHandle, "not an open output handle");
        if (p.lost || p.port.state !== "connected") return fail(Err.DriverError, "the output device is gone");
        if (bytes.length === 0) return fail(Err.InvalidArgument, "empty message");
        if (bytes[0] < 0x80) return fail(Err.InvalidArgument, "a message starts with a status byte (0x80..0xFF)");
        if (bytes[0] === 0xF0) {
            if (bytes[bytes.length - 1] !== 0xF7) return fail(Err.InvalidArgument, "sysex must end with F7");
            if (!sysexAllowed) return fail(Err.Unsupported, "sysex was not allowed by the browser");
        }
        try { p.port.send(bytes); } catch (e) { return fail(Err.DriverError, "send failed: " + e.message); }
        return ok();
    }

    function channelMessage(handle, status, ch, a, b) {
        if (!checkRange(ch, 0, 15, "channel")) return Err.InvalidArgument;
        if (!checkRange(a, 0, 127, "data")) return Err.InvalidArgument;
        if (b !== undefined && !checkRange(b, 0, 127, "data")) return Err.InvalidArgument;
        var m = [status | Number(ch), Number(a)];
        if (b !== undefined) m.push(Number(b));
        return send(handle, m);
    }

    function shutdown() {
        Object.keys(ports).forEach(function (k) { var p = ports[k]; closePort(p.id, p.isInput); });
        if (hotplug) { release(hotplug.callback); hotplug = null; }
        return Err.Ok;
    }

    // ---- exported functions -------------------------------------------------------------------------------------------
    var X = {
        rtmidi_get_version: function () { return VERSION; },
        rtmidi_get_api: function () { return supported ? API_WEBMIDI : API_UNSPECIFIED; },
        rtmidi_get_api_name: function () { return supported ? "Web MIDI" : "none (no Web MIDI in this browser)"; },
        rtmidi_get_last_error: function () { return lastError; },
        // the browser names the client: the name is only checked
        rtmidi_set_client_name: function (name) {
            if (!supported) return fail(Err.Unsupported, "this browser has no Web MIDI");
            return String(name) === "" ? fail(Err.InvalidArgument, "the client name is empty") : ok();
        },
        rtmidi_shutdown: shutdown,

        rtmidi_in_port_count: function () { return portCount(true); },
        rtmidi_in_port_name: function (i) { return portName(true, i); },
        rtmidi_in_find_port: function (s) { return findPort(true, s); },
        rtmidi_out_port_count: function () { return portCount(false); },
        rtmidi_out_port_name: function (i) { return portName(false, i); },
        rtmidi_out_find_port: function (s) { return findPort(false, s); },

        __rtmidi_in_open: function (ab, size) {
            var r = new Reader(ab, size), index = r.s32(), cb = r.handle();
            var h = openPort(true, index, cb);
            if (h < 0) release(cb);
            return h;
        },
        __rtmidi_in_open_virtual: function (ab, size) {
            var r = new Reader(ab, size); r.str(); release(r.handle());
            return fail(Err.Unsupported, "Web MIDI has no virtual ports");
        },
        rtmidi_in_close: function (h) { return closePort(h, true); },
        rtmidi_in_is_open: function (h) { return isOpen(h, true); },
        rtmidi_in_get_name: function (h) { var p = getPort(h, true); return p ? p.name : ""; },
        rtmidi_in_ignore_types: function (h, sysex, timing, sensing) {
            var p = getPort(h, true);
            if (!p) return fail(Err.InvalidHandle, "not an open input handle");
            p.ignore = { sysex: !!sysex, timing: !!timing, sensing: !!sensing };
            return ok();
        },
        __rtmidi_in_set_callback: function (ab, size) {
            var r = new Reader(ab, size), h = r.s32(), cb = r.handle();
            var p = getPort(h, true);
            if (!p) { release(cb); return fail(Err.InvalidHandle, "not an open input handle"); }
            release(p.callback);
            p.callback = cb;
            return ok();
        },

        rtmidi_out_open: function (i) { return openPort(false, i, null); },
        rtmidi_out_open_virtual: function () { return fail(Err.Unsupported, "Web MIDI has no virtual ports"); },
        rtmidi_out_close: function (h) { return closePort(h, false); },
        rtmidi_out_is_open: function (h) { return isOpen(h, false); },
        rtmidi_out_get_name: function (h) { var p = getPort(h, false); return p ? p.name : ""; },
        __GMRtMidi_queue_buffer: function (ab, size) { pendingData = { ab: ab, size: Number(size) }; return 0; },
        __rtmidi_out_send: function (ab, size) {
            var r = new Reader(ab, size), h = r.s32(), offset = r.s32(), n = r.s32();
            var d = pendingData; pendingData = null;
            if (!d || !(d.ab instanceof ArrayBuffer)) return fail(Err.InvalidArgument, "no data buffer");
            if (n <= 0 || n > 65535) return fail(Err.InvalidArgument, "size must be 1..65535");
            if (offset < 0 || offset + n > Math.min(d.size, d.ab.byteLength)) return fail(Err.InvalidArgument, "offset + size is past the buffer end");
            return send(h, new Uint8Array(d.ab, offset, n).slice());
        },
        rtmidi_out_note_on: function (h, ch, note, vel) { return channelMessage(h, 0x90, ch, note, vel); },
        rtmidi_out_note_off: function (h, ch, note, vel) { return channelMessage(h, 0x80, ch, note, vel); },
        rtmidi_out_control_change: function (h, ch, c, v) { return channelMessage(h, 0xB0, ch, c, v); },
        rtmidi_out_program_change: function (h, ch, prog) { return channelMessage(h, 0xC0, ch, prog); },
        rtmidi_out_channel_pressure: function (h, ch, v) { return channelMessage(h, 0xD0, ch, v); },
        rtmidi_out_pitch_bend: function (h, ch, value) {
            if (!checkRange(value, -8192, 8191, "pitch bend")) return Err.InvalidArgument;
            var v = Number(value) + 8192;
            return channelMessage(h, 0xE0, ch, v & 0x7F, (v >> 7) & 0x7F);
        },
        rtmidi_out_all_notes_off: function (h) {
            var p = getPort(h, false);
            if (!p) return fail(Err.InvalidHandle, "not an open output handle");
            for (var ch = 0; ch < 16; ch++) {
                var r = send(h, [0xB0 | ch, 123, 0]);
                if (r !== Err.Ok) return r;
                send(h, [0xB0 | ch, 120, 0]);
                send(h, [0xB0 | ch, 121, 0]);
            }
            return ok();
        },

        __rtmidi_hotplug_set_callback: function (ab, size) {
            var r = new Reader(ab, size), cb = r.handle(), interval = r.s32();
            if (!(interval >= 100 && interval <= 10000)) { release(cb); return fail(Err.InvalidArgument, "interval_ms must be 100..10000"); }
            var s = ready();
            if (s !== Err.Ok) { release(cb); return s; }
            if (hotplug) release(hotplug.callback);
            // ports already listed are the baseline; ports that arrive with the access grant are reported
            hotplug = { callback: cb, known: { in: names(true), out: names(false) } };
            return ok();
        },
        rtmidi_hotplug_stop: function () {
            if (hotplug) { release(hotplug.callback); hotplug = null; }
            return ok();
        },

        __GMRtMidi_invocation_handler: function (ab, size) {
            if (queue.length === 0) return 0;
            if (!(ab instanceof ArrayBuffer)) return 0;
            return writePackets(ab, Math.min(Number(size), ab.byteLength));
        }
    };

    Object.keys(X).forEach(function (k) {
        var name = k.indexOf("__") === 0 ? k.substring(2) : k;   // __rtmidi_in_open -> __EXT_NATIVE__rtmidi_in_open
        global["__EXT_NATIVE__" + name] = X[k];
    });
})(typeof window !== "undefined" ? window : this);
