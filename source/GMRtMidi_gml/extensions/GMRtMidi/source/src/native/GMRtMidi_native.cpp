// GMRtMidi: the GML API (generated declarations in code_gen/native/GMRtMidiInternal_native.h).
//
// Threads:
//  - Every rtmidi_* function runs on the game thread. Only the game thread adds or removes ports (g_ports).
//  - RtMidi calls on_midi_message on its own input thread: it forwards the message to the port's GML callback
//    (GMFunction::call is thread-safe and queued; the call reaches GML at the start of the next frame).
//  - The hot-plug thread reads the port lists with its own RtMidi objects and only flags open ports as lost.
#include "GMRtMidi_native.h"

#include "RtMidi.h"

#include <algorithm>
#include <atomic>
#include <cctype>
#include <chrono>
#include <condition_variable>
#include <cstdio>
#include <cstring>
#include <map>
#include <memory>
#include <mutex>
#include <set>
#include <string>
#include <thread>
#include <vector>

#if defined(__LINUX_ALSA__)
#include <alsa/asoundlib.h>
#include <unistd.h>
#endif
#if defined(__APPLE__)
#include <CoreFoundation/CoreFoundation.h>
#include <CoreMIDI/CoreMIDI.h>
#include <TargetConditionals.h>
void RtMidi_setCoreMidiClientSingleton(MIDIClientRef client);   // in RtMidi.cpp, not in its header
#endif


using gm::wire::GMBuffer;
using gm::wire::GMFunction;
using Err = gm_enums::RtMidiError;

#define RTMIDI_EXT_VERSION "0.1.0"

namespace
{
    constexpr unsigned int kRtMidiQueue = 100;   // RtMidi's own queue (unused: every port has a callback)
    // Sysex dumps larger than this are refused by rtmidi_out_send
#if defined(__LINUX_ALSA__)
    // ALSA delivers a message in one piece and drops it when it doesn't fit: a hardware port holds 4096 bytes, a
    // program's queue about 5 KB. RtMidi doesn't see that, so a 16 KB sysex was lost while the send returned Ok.
    constexpr size_t kMaxMessage = 4096;
#else
    constexpr size_t kMaxMessage = 65535;
#endif
    constexpr size_t kMaxReceived = 65535;   // extgen's callbacks carry a 16-bit array length

    // ---------------------------------------------------------------------------------------------------------------
    // Last error (game thread writes, anyone may read)
    // ---------------------------------------------------------------------------------------------------------------
    std::mutex g_err_mtx;
    std::string g_last_error;

    void set_error(const std::string& s)
    {
        std::lock_guard<std::mutex> lk(g_err_mtx);
        g_last_error = s;
    }

    std::int32_t fail(Err e, const std::string& what)
    {
        set_error(what);
        return (std::int32_t)e;
    }

    std::int32_t ok()
    {
        set_error("");
        return (std::int32_t)Err::Ok;
    }

    // RtMidi reports problems through this callback (set on every RtMidi object we make), so it never throws from
    // a method call and never prints to stderr. Constructors can still throw before the callback is set.
    struct ErrSink
    {
        bool failed = false;
        ::RtMidiError::Type type = ::RtMidiError::UNSPECIFIED;
        std::string text;     // error or warning text of the last call
        void reset() { failed = false; type = ::RtMidiError::UNSPECIFIED; text.clear(); }
    };

    void on_rtmidi_error(::RtMidiError::Type type, const std::string& text, void* user)
    {
        auto* s = static_cast<ErrSink*>(user);
        if (!s) return;
        s->text = text;
        if (type != ::RtMidiError::WARNING && type != ::RtMidiError::DEBUG_WARNING)
        {
            s->failed = true;
            s->type = type;
        }
    }

    Err map_type(::RtMidiError::Type t)
    {
        switch (t)
        {
        case ::RtMidiError::NO_DEVICES_FOUND:
        case ::RtMidiError::INVALID_DEVICE: return Err::PortNotFound;
        case ::RtMidiError::INVALID_PARAMETER:
        case ::RtMidiError::INVALID_USE: return Err::InvalidArgument;
        case ::RtMidiError::DRIVER_ERROR: return Err::DriverError;
        case ::RtMidiError::MEMORY_ERROR:
        case ::RtMidiError::SYSTEM_ERROR:
        case ::RtMidiError::THREAD_ERROR: return Err::SystemError;
        default: return Err::Failed;
        }
    }

    std::string g_client_name = "GameMaker";

    std::string lower(std::string s)
    {
        for (auto& c : s) c = (char)std::tolower((unsigned char)c);
        return s;
    }

    // ---------------------------------------------------------------------------------------------------------------
    // Ports
    // ---------------------------------------------------------------------------------------------------------------
    struct Port
    {
        std::int32_t id = 0;
        bool is_input = true;
        bool is_virtual = false;
        std::string name;
        std::atomic<bool> lost{false};
        ErrSink sink;

        // input only (guarded by mtx: RtMidi's thread reads it, the game thread replaces it)
        std::mutex mtx;
        GMFunction callback;

        std::unique_ptr<RtMidiIn> in;
        std::unique_ptr<RtMidiOut> out;

        ~Port()
        {
            // Stop RtMidi's thread before the members it uses (mtx, callback) go away
            try
            {
                if (in)
                {
                    in->cancelCallback();
                    in->closePort();
                }
                if (out) out->closePort();
            }
            catch (...) {}
            in.reset();
            out.reset();
        }
    };

    std::mutex g_ports_mtx;                                   // game thread writes, hot-plug thread reads
    std::map<std::int32_t, std::unique_ptr<Port>> g_ports;
    std::int32_t g_next_id = 1;

    Port* find(std::int32_t handle, bool input)
    {
        std::lock_guard<std::mutex> lk(g_ports_mtx);
        auto it = g_ports.find(handle);
        if (it == g_ports.end() || it->second->is_input != input) return nullptr;
        return it->second.get();
    }

    // Reserved before the port opens: its first message can arrive at once and carries the handle
    std::int32_t new_id()
    {
        std::lock_guard<std::mutex> lk(g_ports_mtx);
        if (g_next_id <= 0 || g_next_id == INT32_MAX) g_next_id = 1;
        while (g_ports.count(g_next_id)) ++g_next_id;
        return g_next_id++;
    }

    std::int32_t add(std::unique_ptr<Port> p)
    {
        std::lock_guard<std::mutex> lk(g_ports_mtx);
        std::int32_t id = p->id;
        g_ports[id] = std::move(p);
        return id;
    }

    std::unique_ptr<Port> take(std::int32_t handle, bool input)
    {
        std::lock_guard<std::mutex> lk(g_ports_mtx);
        auto it = g_ports.find(handle);
        if (it == g_ports.end() || it->second->is_input != input) return nullptr;
        auto p = std::move(it->second);
        g_ports.erase(it);
        return p;
    }

    void on_midi_message(double delta, std::vector<unsigned char>* message, void* user)
    {
        auto* p = static_cast<Port*>(user);
        if (!p || !message || message->empty() || message->size() > kMaxReceived) return;
        std::vector<std::uint8_t> bytes(message->begin(), message->end());

        GMFunction cb;
        {
            std::lock_guard<std::mutex> lk(p->mtx);
            cb = p->callback;   // copy under the lock, call outside it
        }
        if (cb) cb.call(p->id, bytes, delta);
    }

    // ---------------------------------------------------------------------------------------------------------------
    // ALSA: our own connection ports
    // Opening a port makes RtMidi create an ALSA port of ours and connect the two. ALSA lists it like a device:
    // opening an input would add "GameMaker:GameMaker Input" to the outputs, and a game that opens "the first output"
    // could send to itself. CoreMIDI and WinMM have no such thing, so these ports are left out of our lists (other
    // apps still see them). Virtual ports, other games and other ALSA clients of this process stay listed.
    // ---------------------------------------------------------------------------------------------------------------
    std::string connection_name(bool input) { return g_client_name + (input ? " Input" : " Output"); }

#if defined(__LINUX_ALSA__)
    struct OwnPorts
    {
        std::mutex mtx;
        std::set<std::string> names;   // every name given to a connection port
        snd_seq_t* seq = nullptr;

        void add(const std::string& name)
        {
            std::lock_guard<std::mutex> lk(mtx);
            names.insert(name);
        }

        void close()
        {
            std::lock_guard<std::mutex> lk(mtx);
            if (seq) snd_seq_close(seq);
            seq = nullptr;
            names.clear();
        }

        // listed: RtMidi's "client name:port name client:port"
        bool hides(const std::string& listed)
        {
            {
                std::lock_guard<std::mutex> lk(g_ports_mtx);
                for (auto& kv : g_ports)
                    if (kv.second->is_virtual && listed.find(":" + kv.second->name + " ") != std::string::npos) return false;
            }
            std::lock_guard<std::mutex> lk(mtx);
            if (names.empty()) return false;
            int client = -1, port = -1;
            size_t sp = listed.rfind(' ');
            if (sp == std::string::npos || std::sscanf(listed.c_str() + sp + 1, "%d:%d", &client, &port) != 2) return false;
            if (!seq && snd_seq_open(&seq, "default", SND_SEQ_OPEN_OUTPUT, SND_SEQ_NONBLOCK) < 0)
            {
                seq = nullptr;
                return false;
            }
            snd_seq_client_info_t* ci = nullptr;
            snd_seq_port_info_t* pi = nullptr;
            snd_seq_client_info_alloca(&ci);
            snd_seq_port_info_alloca(&pi);
            if (snd_seq_get_any_client_info(seq, client, ci) < 0 || snd_seq_client_info_get_pid(ci) != (int)getpid()) return false;
            if (snd_seq_get_any_port_info(seq, client, port, pi) < 0) return false;
            return names.count(snd_seq_port_info_get_name(pi)) > 0;
        }
    } g_own;
    void own_add(const std::string& name) { g_own.add(name); }
    bool own_hides(const std::string& listed) { return g_own.hides(listed); }
    void own_close() { g_own.close(); }
#else
    void own_add(const std::string&) {}
    bool own_hides(const std::string&) { return false; }
    void own_close() {}
#endif

    // Probes: RtMidi objects used only to read the port lists on the game thread
    ErrSink g_probe_sink;
    std::unique_ptr<RtMidiIn> g_probe_in;
    std::unique_ptr<RtMidiOut> g_probe_out;

    // No MIDI service (Linux without the ALSA sequencer): RtMidi prints to stderr on every attempt, and games ask for
    // the lists every frame, so a failure is remembered for a second
    std::chrono::steady_clock::time_point g_probe_retry{};
    std::string g_probe_error;

#if defined(__APPLE__)
    // RtMidi makes the app's CoreMIDI client inside a function that may not throw, and throws there when CoreMIDI
    // refuses: that would end the game. So the client is made here, and a refusal is an ordinary error.
    bool ensure_client(std::string& error)
    {
        static bool made = false;
        if (made) return true;
        MIDIClientRef client = 0;
        CFStringRef name = CFStringCreateWithCString(nullptr, g_client_name.c_str(), kCFStringEncodingUTF8);
        OSStatus status = MIDIClientCreate(name ? name : CFSTR("GameMaker"), nullptr, nullptr, &client);
        if (name) CFRelease(name);
        if (status != noErr)
        {
            error = "CoreMIDI is not available (error " + std::to_string((int)status) + ")";
            return false;
        }
        RtMidi_setCoreMidiClientSingleton(client);
        made = true;
        return true;
    }
#else
    bool ensure_client(std::string&) { return true; }
#endif

    bool ensure_probes()
    {
        if (g_probe_in && g_probe_out) return true;
        if (!g_probe_error.empty() && std::chrono::steady_clock::now() < g_probe_retry)
        {
            set_error(g_probe_error);
            return false;
        }
        if (!ensure_client(g_probe_error))
        {
            g_probe_retry = std::chrono::steady_clock::now() + std::chrono::seconds(1);
            set_error(g_probe_error);
            return false;
        }
        try
        {
            if (!g_probe_in)
            {
                g_probe_in = std::make_unique<RtMidiIn>(RtMidi::UNSPECIFIED, g_client_name);
                g_probe_in->setErrorCallback(&on_rtmidi_error, &g_probe_sink);
            }
            if (!g_probe_out)
            {
                g_probe_out = std::make_unique<RtMidiOut>(RtMidi::UNSPECIFIED, g_client_name);
                g_probe_out->setErrorCallback(&on_rtmidi_error, &g_probe_sink);
            }
            g_probe_error.clear();
            return true;
        }
        catch (const ::RtMidiError& e)
        {
            g_probe_error = e.getMessage();
        }
        catch (const std::exception& e)
        {
            g_probe_error = e.what();
        }
        if (g_probe_error.empty()) g_probe_error = "MIDI is not available";
        g_probe_retry = std::chrono::steady_clock::now() + std::chrono::seconds(1);
        set_error(g_probe_error);
        return false;
    }

    // A port in our lists: RtMidi's own index can be higher (hidden ports, see above)
    struct Listed
    {
        unsigned int index;
        std::string name;
    };

    std::vector<Listed> list_ports(RtMidi& r, ErrSink& sink)
    {
        std::vector<Listed> v;
        sink.reset();
        unsigned int n = r.getPortCount();
        for (unsigned int i = 0; i < n; ++i)
        {
            std::string name = r.getPortName(i);
            if (!own_hides(name)) v.push_back({i, std::move(name)});
        }
        return v;
    }

    std::vector<std::string> list_names(RtMidi& r, ErrSink& sink)
    {
        std::vector<std::string> names;
        for (auto& l : list_ports(r, sink)) names.push_back(std::move(l.name));
        return names;
    }

    std::string port_name(RtMidi& r, std::int32_t index)
    {
        auto v = list_ports(r, g_probe_sink);
        return index >= 0 && (size_t)index < v.size() ? v[(size_t)index].name : std::string();
    }

    std::int32_t find_port(RtMidi& r, std::string_view part)
    {
        std::string needle = lower(std::string(part));
        auto v = list_ports(r, g_probe_sink);
        for (size_t i = 0; i < v.size(); ++i)
            if (lower(v[i].name).find(needle) != std::string::npos) return (std::int32_t)i;
        return -1;
    }

    // ---------------------------------------------------------------------------------------------------------------
    // Hot-plug
    // ---------------------------------------------------------------------------------------------------------------
    struct Hotplug
    {
        std::thread thread;
        std::mutex mtx;
        std::condition_variable cv;
        bool stop = false;
        GMFunction callback;
        std::int32_t interval_ms = 1000;
    } g_hp;

    void report_diff(const std::vector<std::string>& before, const std::vector<std::string>& now, std::int32_t dir,
                     const GMFunction& cb)
    {
        // multiset difference: two devices may share a name
        std::map<std::string, int> count;
        for (auto& s : before) --count[s];
        for (auto& s : now) ++count[s];
        for (auto& kv : count)
        {
            for (int i = 0; i < kv.second; ++i) cb.call(dir, kv.first, true);
            for (int i = 0; i < -kv.second; ++i) cb.call(dir, kv.first, false);
        }
    }

    void mark_lost(const std::vector<std::string>& ins, const std::vector<std::string>& outs)
    {
        std::lock_guard<std::mutex> lk(g_ports_mtx);
        for (auto& kv : g_ports)
        {
            Port& p = *kv.second;
            if (p.is_virtual) continue;
            const auto& list = p.is_input ? ins : outs;
            if (std::find(list.begin(), list.end(), p.name) == list.end()) p.lost = true;
        }
    }

    void hotplug_thread()
    {
        ErrSink sink;
        std::unique_ptr<RtMidiIn> in;
        std::unique_ptr<RtMidiOut> out;
        try
        {
            in = std::make_unique<RtMidiIn>(RtMidi::UNSPECIFIED, g_client_name);
            in->setErrorCallback(&on_rtmidi_error, &sink);
            out = std::make_unique<RtMidiOut>(RtMidi::UNSPECIFIED, g_client_name);
            out->setErrorCallback(&on_rtmidi_error, &sink);
        }
        catch (...)
        {
            return;
        }

        std::vector<std::string> ins = list_names(*in, sink), outs = list_names(*out, sink);
        std::unique_lock<std::mutex> lk(g_hp.mtx);
        while (!g_hp.stop)
        {
            g_hp.cv.wait_for(lk, std::chrono::milliseconds(g_hp.interval_ms), [] { return g_hp.stop; });
            if (g_hp.stop) break;
            GMFunction cb = g_hp.callback;
            lk.unlock();

            auto ins_now = list_names(*in, sink);
            auto outs_now = list_names(*out, sink);
            report_diff(ins, ins_now, (std::int32_t)gm_enums::RtMidiDirection::Input, cb);
            report_diff(outs, outs_now, (std::int32_t)gm_enums::RtMidiDirection::Output, cb);
            mark_lost(ins_now, outs_now);
            ins.swap(ins_now);
            outs.swap(outs_now);

            lk.lock();
        }
    }

    void hotplug_stop()
    {
        {
            std::lock_guard<std::mutex> lk(g_hp.mtx);
            g_hp.stop = true;
        }
        g_hp.cv.notify_all();
        if (g_hp.thread.joinable()) g_hp.thread.join();
        std::lock_guard<std::mutex> lk(g_hp.mtx);
        g_hp.stop = false;
        g_hp.callback = nullptr;
    }

    bool chan_ok(std::int32_t v) { return v >= 0 && v <= 15; }
    bool data_ok(std::int32_t v) { return v >= 0 && v <= 127; }

    std::int32_t send_bytes(std::int32_t handle, const unsigned char* data, size_t size)
    {
        Port* p = find(handle, false);
        if (!p) return fail(Err::InvalidHandle, "not an open output handle");
        if (p->lost) return fail(Err::PortNotFound, "the port's device is gone: " + p->name);
        p->sink.reset();
        try
        {
            p->out->sendMessage(data, size);
        }
        catch (const ::RtMidiError& e)
        {
            return fail(map_type(e.getType()), e.getMessage());
        }
        if (p->sink.failed) return fail(map_type(p->sink.type), p->sink.text);
        if (!p->sink.text.empty()) return fail(Err::DriverError, p->sink.text);   // RtMidi only warns when a send fails
        return ok();
    }

    std::int32_t send3(std::int32_t handle, std::uint8_t a, std::uint8_t b, std::uint8_t c, size_t n)
    {
        unsigned char m[3] = {a, b, c};
        return send_bytes(handle, m, n);
    }

#if defined(__APPLE__) && TARGET_OS_IPHONE
    // iOS refuses virtual ports to an app without the audio background mode, and RtMidi's error doesn't say so
    bool has_audio_background()
    {
        CFTypeRef modes = CFBundleGetValueForInfoDictionaryKey(CFBundleGetMainBundle(), CFSTR("UIBackgroundModes"));
        if (!modes || CFGetTypeID(modes) != CFArrayGetTypeID()) return false;
        auto a = (CFArrayRef)modes;
        return CFArrayContainsValue(a, CFRangeMake(0, CFArrayGetCount(a)), CFSTR("audio"));
    }
#endif

    std::int32_t open_port(bool input, std::int32_t index, const std::string* virtual_name, const GMFunction* callback)
    {
        if (input && (!callback || !*callback)) return fail(Err::InvalidArgument, "the callback is not a function");
#if defined(_WIN32)
        if (virtual_name) return fail(Err::Unsupported, "virtual ports are not supported on Windows (WinMM)");
#endif
        Listed wanted{0, ""};
        if (!virtual_name)
        {
            if (!ensure_probes()) return (std::int32_t)Err::SystemError;
            RtMidi& probe = input ? (RtMidi&)*g_probe_in : (RtMidi&)*g_probe_out;
            auto v = list_ports(probe, g_probe_sink);
            if (index < 0 || (size_t)index >= v.size())
                return fail(Err::PortNotFound, "no " + std::string(input ? "input" : "output") + " port at index " +
                                                   std::to_string(index));
            wanted = v[(size_t)index];
        }
        else if (virtual_name->empty())
            return fail(Err::InvalidArgument, "the virtual port needs a name");
        std::string client_error;
        if (!ensure_client(client_error)) return fail(Err::SystemError, client_error);

        auto p = std::make_unique<Port>();
        p->id = new_id();
        p->is_input = input;
        p->is_virtual = virtual_name != nullptr;
        if (input) p->callback = *callback;
        try
        {
            RtMidi* r = nullptr;
            if (input)
            {
                p->in = std::make_unique<RtMidiIn>(RtMidi::UNSPECIFIED, g_client_name, kRtMidiQueue);
                r = p->in.get();
            }
            else
            {
                p->out = std::make_unique<RtMidiOut>(RtMidi::UNSPECIFIED, g_client_name);
                r = p->out.get();
            }
            r->setErrorCallback(&on_rtmidi_error, &p->sink);
            if (input) p->in->setCallback(&on_midi_message, p.get());

            if (virtual_name)
            {
                p->name = *virtual_name;
                r->openVirtualPort(*virtual_name);
            }
            else
            {
                // the list may have moved since it was read (another app's port came or went): go by the name
                unsigned int i = wanted.index, n = r->getPortCount();
                if (i >= n || r->getPortName(i) != wanted.name)
                    for (i = 0; i < n && r->getPortName(i) != wanted.name; ++i) {}
                if (i >= n) return fail(Err::PortNotFound, "the port is gone: " + wanted.name);
                p->name = wanted.name;
                p->sink.reset();
                own_add(connection_name(input));
                r->openPort(i, connection_name(input));
                if (!p->sink.failed && !r->isPortOpen())
                    return fail(Err::DriverError, p->sink.text.empty() ? "could not open " + p->name : p->sink.text);
            }
#if defined(__APPLE__) && TARGET_OS_IPHONE
            if (p->sink.failed && virtual_name && !has_audio_background())
                p->sink.text += " iOS needs \"audio\" in the app's UIBackgroundModes for virtual ports (extension GMRtMidiBackgroundAudio).";
#endif
            if (p->sink.failed) return fail(map_type(p->sink.type), p->sink.text);
        }
        catch (const ::RtMidiError& e)
        {
            return fail(map_type(e.getType()), e.getMessage());
        }
        catch (const std::exception& e)
        {
            return fail(Err::SystemError, e.what());
        }
        set_error("");
        return add(std::move(p));
    }

    bool port_open(std::int32_t handle, bool input)
    {
        Port* p = find(handle, input);
        if (!p || p->lost) return false;
        if (p->is_virtual) return true;
        return input ? p->in->isPortOpen() : p->out->isPortOpen();
    }
}

// =====================================================================================================================
// Library
// =====================================================================================================================

std::string rtmidi_get_version()
{
    return "RtMidi " + RtMidi::getVersion() + " (GMRtMidi " RTMIDI_EXT_VERSION ")";
}

std::int32_t rtmidi_get_api()
{
    if (!ensure_probes()) return (std::int32_t)gm_enums::RtMidiApi::Unspecified;
    return (std::int32_t)g_probe_in->getCurrentApi();
}

std::string rtmidi_get_api_name()
{
    if (!ensure_probes()) return "";
    return RtMidi::getApiDisplayName(g_probe_in->getCurrentApi());
}

std::string rtmidi_get_last_error()
{
    std::lock_guard<std::mutex> lk(g_err_mtx);
    return g_last_error;
}

std::int32_t rtmidi_set_client_name(std::string_view name)
{
    if (name.empty()) return fail(Err::InvalidArgument, "the client name is empty");
    g_client_name = std::string(name);
    // the probes keep the old name; ports opened from now on use the new one (CoreMIDI: the first name used wins)
    g_probe_in.reset();
    g_probe_out.reset();
    return ok();
}

void rtmidi_shutdown()
{
    hotplug_stop();
    std::map<std::int32_t, std::unique_ptr<Port>> ports;
    {
        std::lock_guard<std::mutex> lk(g_ports_mtx);
        ports.swap(g_ports);
    }
    ports.clear();   // closes them (outside the lock: RtMidi joins its threads)
    g_probe_in.reset();
    g_probe_out.reset();
    own_close();
}

// =====================================================================================================================
// Port lists
// =====================================================================================================================

std::int32_t rtmidi_in_port_count()
{
    if (!ensure_probes()) return (std::int32_t)Err::SystemError;
    return (std::int32_t)list_ports(*g_probe_in, g_probe_sink).size();
}

std::string rtmidi_in_port_name(std::int32_t index)
{
    if (index < 0 || !ensure_probes()) return "";
    return port_name(*g_probe_in, index);
}

std::int32_t rtmidi_in_find_port(std::string_view name_part)
{
    if (!ensure_probes()) return -1;
    return find_port(*g_probe_in, name_part);
}

std::int32_t rtmidi_out_port_count()
{
    if (!ensure_probes()) return (std::int32_t)Err::SystemError;
    return (std::int32_t)list_ports(*g_probe_out, g_probe_sink).size();
}

std::string rtmidi_out_port_name(std::int32_t index)
{
    if (index < 0 || !ensure_probes()) return "";
    return port_name(*g_probe_out, index);
}

std::int32_t rtmidi_out_find_port(std::string_view name_part)
{
    if (!ensure_probes()) return -1;
    return find_port(*g_probe_out, name_part);
}

// =====================================================================================================================
// Input
// =====================================================================================================================

std::int32_t rtmidi_in_open(std::int32_t index, const GMFunction& callback)
{
    return open_port(true, index, nullptr, &callback);
}

std::int32_t rtmidi_in_open_virtual(std::string_view port_name, const GMFunction& callback)
{
    std::string n(port_name);
    return open_port(true, 0, &n, &callback);
}

std::int32_t rtmidi_in_close(std::int32_t handle)
{
    auto p = take(handle, true);
    if (!p) return fail(Err::InvalidHandle, "not an open input handle");
    p.reset();
    return ok();
}

bool rtmidi_in_is_open(std::int32_t handle)
{
    return port_open(handle, true);
}

std::string rtmidi_in_get_name(std::int32_t handle)
{
    Port* p = find(handle, true);
    return p ? p->name : "";
}

std::int32_t rtmidi_in_ignore_types(std::int32_t handle, bool sysex, bool timing, bool active_sensing)
{
    Port* p = find(handle, true);
    if (!p) return fail(Err::InvalidHandle, "not an open input handle");
    p->in->ignoreTypes(sysex, timing, active_sensing);
    return ok();
}

std::int32_t rtmidi_in_set_callback(std::int32_t handle, const GMFunction& callback)
{
    Port* p = find(handle, true);
    if (!p) return fail(Err::InvalidHandle, "not an open input handle");
    if (!callback) return fail(Err::InvalidArgument, "the callback is not a function");
    std::lock_guard<std::mutex> lk(p->mtx);
    p->callback = callback;
    return ok();
}

// =====================================================================================================================
// Output
// =====================================================================================================================

std::int32_t rtmidi_out_open(std::int32_t index)
{
    return open_port(false, index, nullptr, nullptr);
}

std::int32_t rtmidi_out_open_virtual(std::string_view port_name)
{
    std::string n(port_name);
    return open_port(false, 0, &n, nullptr);
}

std::int32_t rtmidi_out_close(std::int32_t handle)
{
    auto p = take(handle, false);
    if (!p) return fail(Err::InvalidHandle, "not an open output handle");
    p.reset();
    return ok();
}

bool rtmidi_out_is_open(std::int32_t handle)
{
    return port_open(handle, false);
}

std::string rtmidi_out_get_name(std::int32_t handle)
{
    Port* p = find(handle, false);
    return p ? p->name : "";
}

std::int32_t rtmidi_out_send(std::int32_t handle, GMBuffer data, std::int32_t offset, std::int32_t size)
{
    if (!find(handle, false)) return fail(Err::InvalidHandle, "not an open output handle");
    if (size > 0 && (size_t)size > kMaxMessage)
        return fail(Err::InvalidArgument, "the message is too long: at most " + std::to_string(kMaxMessage) + " bytes here");
    if (!data.data() || offset < 0 || size <= 0 ||
        (std::uint64_t)offset + (std::uint64_t)size > data.length())
        return fail(Err::InvalidArgument, "bad buffer, offset or size");
    const auto* bytes = (const unsigned char*)data.data() + offset;
    if (bytes[0] < 0x80) return fail(Err::InvalidArgument, "a MIDI message starts with a status byte (0x80..0xFF)");
    if (bytes[0] == 0xF0 && bytes[size - 1] != 0xF7) return fail(Err::InvalidArgument, "a sysex message ends with 0xF7");
    return send_bytes(handle, bytes, (size_t)size);
}

std::int32_t rtmidi_out_note_on(std::int32_t handle, std::int32_t channel, std::int32_t note, std::int32_t velocity)
{
    if (!chan_ok(channel) || !data_ok(note) || !data_ok(velocity))
        return fail(Err::InvalidArgument, "channel 0..15, note and velocity 0..127");
    return send3(handle, (std::uint8_t)(0x90 | channel), (std::uint8_t)note, (std::uint8_t)velocity, 3);
}

std::int32_t rtmidi_out_note_off(std::int32_t handle, std::int32_t channel, std::int32_t note, std::int32_t velocity)
{
    if (!chan_ok(channel) || !data_ok(note) || !data_ok(velocity))
        return fail(Err::InvalidArgument, "channel 0..15, note and velocity 0..127");
    return send3(handle, (std::uint8_t)(0x80 | channel), (std::uint8_t)note, (std::uint8_t)velocity, 3);
}

std::int32_t rtmidi_out_control_change(std::int32_t handle, std::int32_t channel, std::int32_t controller,
                                       std::int32_t value)
{
    if (!chan_ok(channel) || !data_ok(controller) || !data_ok(value))
        return fail(Err::InvalidArgument, "channel 0..15, controller and value 0..127");
    return send3(handle, (std::uint8_t)(0xB0 | channel), (std::uint8_t)controller, (std::uint8_t)value, 3);
}

std::int32_t rtmidi_out_program_change(std::int32_t handle, std::int32_t channel, std::int32_t program)
{
    if (!chan_ok(channel) || !data_ok(program)) return fail(Err::InvalidArgument, "channel 0..15, program 0..127");
    return send3(handle, (std::uint8_t)(0xC0 | channel), (std::uint8_t)program, 0, 2);
}

std::int32_t rtmidi_out_pitch_bend(std::int32_t handle, std::int32_t channel, std::int32_t value)
{
    if (!chan_ok(channel) || value < -8192 || value > 8191)
        return fail(Err::InvalidArgument, "channel 0..15, value -8192..8191");
    std::int32_t v = value + 8192;
    return send3(handle, (std::uint8_t)(0xE0 | channel), (std::uint8_t)(v & 0x7F), (std::uint8_t)((v >> 7) & 0x7F), 3);
}

std::int32_t rtmidi_out_channel_pressure(std::int32_t handle, std::int32_t channel, std::int32_t pressure)
{
    if (!chan_ok(channel) || !data_ok(pressure)) return fail(Err::InvalidArgument, "channel 0..15, pressure 0..127");
    return send3(handle, (std::uint8_t)(0xD0 | channel), (std::uint8_t)pressure, 0, 2);
}

std::int32_t rtmidi_out_all_notes_off(std::int32_t handle)
{
    for (std::uint8_t ch = 0; ch < 16; ++ch)
    {
        for (std::uint8_t cc : {(std::uint8_t)123, (std::uint8_t)120, (std::uint8_t)121})
        {
            std::int32_t r = send3(handle, (std::uint8_t)(0xB0 | ch), cc, 0, 3);
            if (r != (std::int32_t)Err::Ok) return r;
        }
    }
    return ok();
}

// =====================================================================================================================
// Hot-plug
// =====================================================================================================================

std::int32_t rtmidi_hotplug_set_callback(const GMFunction& callback, std::int32_t interval_ms)
{
    if (!callback) return fail(Err::InvalidArgument, "the callback is not a function");
    if (interval_ms < 100 || interval_ms > 10000) return fail(Err::InvalidArgument, "interval_ms is 100..10000");
    if (!ensure_probes()) return (std::int32_t)Err::SystemError;   // CoreMIDI: its client lives on the game thread
    {
        std::lock_guard<std::mutex> lk(g_hp.mtx);
        g_hp.callback = callback;
        g_hp.interval_ms = interval_ms;
        if (g_hp.thread.joinable()) return ok();
    }
    try
    {
        g_hp.thread = std::thread(&hotplug_thread);
    }
    catch (const std::exception& e)
    {
        std::lock_guard<std::mutex> lk(g_hp.mtx);
        g_hp.callback = nullptr;
        return fail(Err::SystemError, e.what());
    }
    return ok();
}

std::int32_t rtmidi_hotplug_stop()
{
    hotplug_stop();
    return ok();
}
