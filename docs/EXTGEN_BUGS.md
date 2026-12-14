# extgen bugs on HTML5 (for the user to report)

Found while adding a Web MIDI (HTML5) backend to GMRtMidi, 2026-12-09. extgen has no web target, but an extension can
ship a hand-written `<Ext>.js` that implements the same `__EXT_NATIVE__*` functions and speaks extgen's wire format.
The generated GML then needs three fixes before callbacks (`func` parameters) work in a browser. GMSensors and GMMaps
hit the same bugs; the workarounds below are shared.

Seen with runtime 2024.14.4.268 (HTML5, VM), checked against the GameMaker-HTML5 runner source.

## 1. Every callback gets handle 0, and int64 map keys collide

**Where:** `ExtensionCore_api.gml`, `__ext_core_function_register`: `var _handle = int64(ptr(_callable));`

**What happens:** in the HTML5 runner `ptr()` of a method returns an 8-byte `ArrayBuffer`, and `int64()` of an
ArrayBuffer is `Long.fromBits(undefined, undefined)`, which is 0. Every registered function gets handle 0, so the
reference map keeps only the first one: every callback packet calls the first function ever registered. Separately,
the web `ds_map` does not tell `int64` (Long) keys apart, so unique int64 handles would still collide.

**Symptom:** with two callbacks (an input callback and a hot-plug callback), every MIDI message went to whichever was
registered first.

**Suggested fix in extgen's template:** in a browser use a counter as a plain number for the handle, and turn the
u64 that the dispatcher reads back into a number with `real()`. Native keeps `int64(ptr())`. Workaround until then:
`tools/patch_extcore_web.pl <path to ExtensionCore_api.gml>` after every extgen run. It works on any extension's copy,
does nothing if the file is already patched, and fails if extgen's code changed.

## 2. The dispatcher's handler is undefined ("unable to call function undefined")

**Where:** `<Ext>_API.gml`, `__<Ext>_get_dispatcher`:
`new __GMNativeFunctionDispatcher(__<Ext>_invocation_handler, __<Ext>_get_decoders())`

**What happens:** it passes an extension function as a value. The HTML5 compiler does not know extension functions as
values and compiles the name as a variable lookup on `self` (undefined). The dispatcher's first tick throws
"unable to call function undefined typeof=undefined" and the game stops. VM/YYC are fine.

**Suggested fix:** pass a GML wrapper instead:
`function(_buffer, _size) { return __<Ext>_invocation_handler(_buffer, _size); }` (works on every target).
Workaround: a script with top-level code (here `scripts/GMRtMidi_web`) makes the dispatcher at game start inside a
struct whose field of that name holds such a wrapper.

## 3. Strings in callback arguments read as ""

**Where:** `__ext_core_get_async_buffer` / `__ext_core_get_ret_buffer` (buffers created with `buffer_grow`).

**What happens:** on HTML5, `buffer_read(buffer_string)` stops at the buffer's used size, and bytes written by the
extension's JavaScript into the ArrayBuffer (from `buffer_get_address`) don't move it. Numbers read fine; strings
come back empty (here: the port name in the hot-plug callback).

**Suggested fix:** fill (or `buffer_set_used_size`) the shared buffers when they are created and resized. Workaround:
`scripts/GMRtMidi_web` fills them once at game start (a resize past 8 KB would bring the problem back for strings).

## 4. Arrays of 65,536 elements or more are cut without an error (native platforms)

**Where:** `code_gen/core/GMExtWire.h`, `DataStream& operator<<(const std::vector<T>&)`: it writes
`static_cast<std::uint16_t>(value.size())` and then every element.

**What happens:** the length wraps. A `uint8[]` callback argument of 65,536 bytes arrived in GML as an empty array
(macOS, 2026-12-12). With a few more elements, the reader would take the rest of the data for the next argument.

**Suggested fix:** a 32-bit length, or an error when the array is too long. Workaround here: messages over 65,535 bytes
are refused when sent and dropped when received.

## Also worth knowing

- A URL parameter without `=` (`?flag`) is dropped by the runner's `ParseURL`; `parameter_string` never sees it.
- The HTML5 compiler refuses a chained `a ? b : (c) ? d : e`; the VM compiler accepts it.
- Igor copies the extension's JS as `html5game/tph_<Ext>.js`. A JS file listed as a ProxyFile with TargetMask 5 is
  enough (here the extension's `copyToTargets` also has the HTML5 bit, 32; not tested without it).
