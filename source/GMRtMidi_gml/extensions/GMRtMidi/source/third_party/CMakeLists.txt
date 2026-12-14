cmake_minimum_required(VERSION 3.18)

# =============================================================================
# third_party: RtMidi 6.0.0 (vendored, unmodified: rtmidi/RtMidi.h, rtmidi/RtMidi.cpp, LICENSE).
#
# Compiled as an OBJECT library (its own relaxed warning flags) whose objects go straight into the extension: one file
# per platform, and the iOS static library really contains RtMidi (a STATIC library never absorbs the static libraries
# it links).
#  - Windows: WinMM            (__WINDOWS_MM__, winmm)
#  - macOS / iOS: CoreMIDI     (__MACOSX_CORE__, CoreMIDI + CoreAudio + CoreFoundation)
#  - Linux: ALSA sequencer     (__LINUX_ALSA__, libasound: install libasound2-dev to build; players have libasound2)
# =============================================================================

add_library(ext_third_party INTERFACE)

set(_RTMIDI_DIR "${CMAKE_CURRENT_LIST_DIR}/rtmidi")
set(_RTMIDI_DEFS "")
set(_RTMIDI_LIBS "")
set(_RTMIDI_SRC "${_RTMIDI_DIR}/RtMidi.cpp")

if(WIN32)
  set(_RTMIDI_DEFS __WINDOWS_MM__ RTMIDI_DO_NOT_ENSURE_UNIQUE_PORTNAMES)   # stable names: hot-plug compares them
  set(_RTMIDI_LIBS winmm)
elseif(APPLE)
  set(_RTMIDI_DEFS __MACOSX_CORE__)
  set(_RTMIDI_SRC "${CMAKE_CURRENT_LIST_DIR}/rtmidi_apple.cpp")   # includes RtMidi.cpp with UTF-8 names
  set(_RTMIDI_LIBS "-framework CoreMIDI" "-framework CoreAudio" "-framework CoreFoundation")
elseif(ANDROID)
  message(FATAL_ERROR "[third_party] GMRtMidi: Android is not supported yet")
elseif(UNIX)
  find_library(_ASOUND_LIB asound)
  if(NOT _ASOUND_LIB)
    message(FATAL_ERROR "[third_party] RtMidi needs ALSA on Linux: install libasound2-dev (Debian / Ubuntu) "
                        "or alsa-lib-devel (Fedora)")
  endif()
  set(_RTMIDI_DEFS __LINUX_ALSA__)
  set(_RTMIDI_LIBS "${_ASOUND_LIB}" pthread)
endif()

add_library(ext_rtmidi OBJECT "${_RTMIDI_SRC}")
target_include_directories(ext_rtmidi PRIVATE "${_RTMIDI_DIR}")
target_compile_definitions(ext_rtmidi PRIVATE ${_RTMIDI_DEFS})
set_target_properties(ext_rtmidi PROPERTIES POSITION_INDEPENDENT_CODE ON CXX_STANDARD 17 CXX_STANDARD_REQUIRED ON
                                            CXX_VISIBILITY_PRESET hidden VISIBILITY_INLINES_HIDDEN ON)
if(MSVC)
  target_compile_options(ext_rtmidi PRIVATE /W1 /EHsc)
  target_compile_definitions(ext_rtmidi PRIVATE _CRT_SECURE_NO_WARNINGS)
else()
  target_compile_options(ext_rtmidi PRIVATE -w)
endif()

target_sources(${EXT_MAIN_TARGET} PRIVATE $<TARGET_OBJECTS:ext_rtmidi>)

# usage requirements of the extension: headers, the same defines (RtMidi.h reads them), system libraries
target_include_directories(ext_third_party INTERFACE "${_RTMIDI_DIR}")
target_compile_definitions(ext_third_party INTERFACE ${_RTMIDI_DEFS})
target_link_libraries(ext_third_party INTERFACE ${_RTMIDI_LIBS})

set(EXT_TP_RUNTIME_DLLS "" PARENT_SCOPE)
