// RtMidi on macOS / iOS, its source unmodified. RtMidi hands the names we give (UTF-8) to CoreMIDI as ASCII, so "Señal"
// showed up in other apps as "SeÃ±al". Every use in RtMidi.cpp is a client or port name, so read them all as UTF-8.
#include <CoreFoundation/CoreFoundation.h>
#include <CoreMIDI/CoreMIDI.h>
#define kCFStringEncodingASCII kCFStringEncodingUTF8
#include "rtmidi/RtMidi.cpp"
