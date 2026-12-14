// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMRtMidiInternal_native.h"
#include "GMRtMidiInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static gm::runtime::DispatchQueue __dispatch_queue;

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMRtMidi_invocation_handler(char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferWriter __bw{ __ret_buffer, static_cast<size_t>(__ret_buffer_length) };
    return __dispatch_queue.fetch(__bw);
}

static std::queue<gm::wire::GMBuffer> __buffer_queue;

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMRtMidi_queue_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::wire::GMBuffer __buff{__arg_buffer, static_cast<uint64_t>(__arg_buffer_length)};
    __buffer_queue.push(__buff);

    return 1.0;
}

GMEXPORT char* __EXT_NATIVE__rtmidi_get_version()
{
    static std::string __result;
    __result = rtmidi_get_version();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__rtmidi_get_api()
{
    auto&& __result = rtmidi_get_api();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__rtmidi_get_api_name()
{
    static std::string __result;
    __result = rtmidi_get_api_name();
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__rtmidi_get_last_error()
{
    static std::string __result;
    __result = rtmidi_get_last_error();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__rtmidi_set_client_name(char* name)
{
    auto&& __result = rtmidi_set_client_name(name);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__rtmidi_shutdown()
{
    rtmidi_shutdown();
    return 0;
}

GMEXPORT double __EXT_NATIVE__rtmidi_in_port_count()
{
    auto&& __result = rtmidi_in_port_count();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__rtmidi_in_port_name(double index)
{
    static std::string __result;
    __result = rtmidi_in_port_name(static_cast<std::int32_t>(index));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__rtmidi_in_find_port(char* name_part)
{
    auto&& __result = rtmidi_in_find_port(name_part);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__rtmidi_out_port_count()
{
    auto&& __result = rtmidi_out_port_count();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__rtmidi_out_port_name(double index)
{
    static std::string __result;
    __result = rtmidi_out_port_name(static_cast<std::int32_t>(index));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__rtmidi_out_find_port(char* name_part)
{
    auto&& __result = rtmidi_out_find_port(name_part);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__rtmidi_in_open(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: index, type: Int32
    std::int32_t index = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = rtmidi_in_open(index, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__rtmidi_in_open_virtual(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: port_name, type: String
    std::string_view port_name = gm::wire::codec::readValue<std::string_view>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = rtmidi_in_open_virtual(port_name, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__rtmidi_in_close(double handle)
{
    auto&& __result = rtmidi_in_close(static_cast<std::int32_t>(handle));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__rtmidi_in_is_open(double handle)
{
    auto&& __result = rtmidi_in_is_open(static_cast<std::int32_t>(handle));
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__rtmidi_in_get_name(double handle)
{
    static std::string __result;
    __result = rtmidi_in_get_name(static_cast<std::int32_t>(handle));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__rtmidi_in_ignore_types(double handle, double sysex, double timing, double active_sensing)
{
    auto&& __result = rtmidi_in_ignore_types(static_cast<std::int32_t>(handle), static_cast<bool>(sysex), static_cast<bool>(timing), static_cast<bool>(active_sensing));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__rtmidi_in_set_callback(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: handle, type: Int32
    std::int32_t handle = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = rtmidi_in_set_callback(handle, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__rtmidi_out_open(double index)
{
    auto&& __result = rtmidi_out_open(static_cast<std::int32_t>(index));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__rtmidi_out_open_virtual(char* port_name)
{
    auto&& __result = rtmidi_out_open_virtual(port_name);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__rtmidi_out_close(double handle)
{
    auto&& __result = rtmidi_out_close(static_cast<std::int32_t>(handle));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__rtmidi_out_is_open(double handle)
{
    auto&& __result = rtmidi_out_is_open(static_cast<std::int32_t>(handle));
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__rtmidi_out_get_name(double handle)
{
    static std::string __result;
    __result = rtmidi_out_get_name(static_cast<std::int32_t>(handle));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__rtmidi_out_send(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: handle, type: Int32
    std::int32_t handle = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: data, type: Buffer
    gm::wire::GMBuffer data = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = rtmidi_out_send(handle, data, offset, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__rtmidi_out_note_on(double handle, double channel, double note, double velocity)
{
    auto&& __result = rtmidi_out_note_on(static_cast<std::int32_t>(handle), static_cast<std::int32_t>(channel), static_cast<std::int32_t>(note), static_cast<std::int32_t>(velocity));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__rtmidi_out_note_off(double handle, double channel, double note, double velocity)
{
    auto&& __result = rtmidi_out_note_off(static_cast<std::int32_t>(handle), static_cast<std::int32_t>(channel), static_cast<std::int32_t>(note), static_cast<std::int32_t>(velocity));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__rtmidi_out_control_change(double handle, double channel, double controller, double value)
{
    auto&& __result = rtmidi_out_control_change(static_cast<std::int32_t>(handle), static_cast<std::int32_t>(channel), static_cast<std::int32_t>(controller), static_cast<std::int32_t>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__rtmidi_out_program_change(double handle, double channel, double program)
{
    auto&& __result = rtmidi_out_program_change(static_cast<std::int32_t>(handle), static_cast<std::int32_t>(channel), static_cast<std::int32_t>(program));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__rtmidi_out_pitch_bend(double handle, double channel, double value)
{
    auto&& __result = rtmidi_out_pitch_bend(static_cast<std::int32_t>(handle), static_cast<std::int32_t>(channel), static_cast<std::int32_t>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__rtmidi_out_channel_pressure(double handle, double channel, double pressure)
{
    auto&& __result = rtmidi_out_channel_pressure(static_cast<std::int32_t>(handle), static_cast<std::int32_t>(channel), static_cast<std::int32_t>(pressure));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__rtmidi_out_all_notes_off(double handle)
{
    auto&& __result = rtmidi_out_all_notes_off(static_cast<std::int32_t>(handle));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__rtmidi_hotplug_set_callback(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    // field: interval_ms, type: Int32
    std::int32_t interval_ms = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = rtmidi_hotplug_set_callback(callback, interval_ms);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__rtmidi_hotplug_stop()
{
    auto&& __result = rtmidi_hotplug_stop();
    return static_cast<double>(__result);
}

