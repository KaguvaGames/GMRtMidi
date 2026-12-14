// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class RtMidiError : std::int32_t
    {
        Ok = 0,
        InvalidHandle = -1,
        InvalidArgument = -2,
        PortNotFound = -3,
        DriverError = -4,
        SystemError = -5,
        Unsupported = -6,
        Failed = -7
    };

    enum class RtMidiApi : std::int32_t
    {
        Unspecified = 0,
        MacOSXCore = 1,
        LinuxAlsa = 2,
        UnixJack = 3,
        WindowsMM = 4,
        Dummy = 5,
        WebMidi = 6,
        WindowsUWP = 7,
        AndroidAMidi = 8
    };

    enum class RtMidiDirection : std::int32_t
    {
        Input = 0,
        Output = 1
    };

}


namespace gm_structs
{

}

namespace gm::wire::codec
{
}

namespace gm::wire::details
{
}

std::string rtmidi_get_version();
std::int32_t rtmidi_get_api();
std::string rtmidi_get_api_name();
std::string rtmidi_get_last_error();
std::int32_t rtmidi_set_client_name(std::string_view name);
void rtmidi_shutdown();
std::int32_t rtmidi_in_port_count();
std::string rtmidi_in_port_name(std::int32_t index);
std::int32_t rtmidi_in_find_port(std::string_view name_part);
std::int32_t rtmidi_out_port_count();
std::string rtmidi_out_port_name(std::int32_t index);
std::int32_t rtmidi_out_find_port(std::string_view name_part);
std::int32_t rtmidi_in_open(std::int32_t index, const gm::wire::GMFunction& callback);
std::int32_t rtmidi_in_open_virtual(std::string_view port_name, const gm::wire::GMFunction& callback);
std::int32_t rtmidi_in_close(std::int32_t handle);
bool rtmidi_in_is_open(std::int32_t handle);
std::string rtmidi_in_get_name(std::int32_t handle);
std::int32_t rtmidi_in_ignore_types(std::int32_t handle, bool sysex, bool timing, bool active_sensing);
std::int32_t rtmidi_in_set_callback(std::int32_t handle, const gm::wire::GMFunction& callback);
std::int32_t rtmidi_out_open(std::int32_t index);
std::int32_t rtmidi_out_open_virtual(std::string_view port_name);
std::int32_t rtmidi_out_close(std::int32_t handle);
bool rtmidi_out_is_open(std::int32_t handle);
std::string rtmidi_out_get_name(std::int32_t handle);
std::int32_t rtmidi_out_send(std::int32_t handle, gm::wire::GMBuffer data, std::int32_t offset, std::int32_t size);
std::int32_t rtmidi_out_note_on(std::int32_t handle, std::int32_t channel, std::int32_t note, std::int32_t velocity);
std::int32_t rtmidi_out_note_off(std::int32_t handle, std::int32_t channel, std::int32_t note, std::int32_t velocity);
std::int32_t rtmidi_out_control_change(std::int32_t handle, std::int32_t channel, std::int32_t controller, std::int32_t value);
std::int32_t rtmidi_out_program_change(std::int32_t handle, std::int32_t channel, std::int32_t program);
std::int32_t rtmidi_out_pitch_bend(std::int32_t handle, std::int32_t channel, std::int32_t value);
std::int32_t rtmidi_out_channel_pressure(std::int32_t handle, std::int32_t channel, std::int32_t pressure);
std::int32_t rtmidi_out_all_notes_off(std::int32_t handle);
std::int32_t rtmidi_hotplug_set_callback(const gm::wire::GMFunction& callback, std::int32_t interval_ms);
std::int32_t rtmidi_hotplug_stop();
