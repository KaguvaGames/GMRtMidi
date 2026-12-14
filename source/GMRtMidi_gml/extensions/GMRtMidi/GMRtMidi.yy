{
  "$GMExtension": "",
  "%Name": "GMRtMidi",
  "androidactivityinject": null,
  "androidclassname": "",
  "androidcodeinjection": "",
  "androidinject": null,
  "androidmanifestinject": null,
  "androidPermissions": [],
  "androidProps": true,
  "androidsourcedir": "",
  "author": "",
  "classname": "GMRtMidi",
  "copyToTargets": 3035426161732616430,
  "description": "MIDI input and output (ports, messages, virtual ports, hot-plug) powered by RtMidi",
  "exportToGame": true,
  "extensionVersion": "0.1.0",
  "files": [
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": -1,
      "filename": "GMRtMidi.ext",
      "final": "rtmidi_shutdown",
      "functions": [
        {
          "$GMExtensionFunction": "",
          "%Name": "rtmidi_get_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__rtmidi_get_version",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rtmidi_get_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rtmidi_get_api",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__rtmidi_get_api",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rtmidi_get_api",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rtmidi_get_api_name",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__rtmidi_get_api_name",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rtmidi_get_api_name",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rtmidi_get_last_error",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__rtmidi_get_last_error",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rtmidi_get_last_error",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rtmidi_set_client_name",
          "argCount": 1,
          "args": [
            1
          ],
          "documentation": "@param {String} name\n@returns {Real}",
          "externalName": "__EXT_NATIVE__rtmidi_set_client_name",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rtmidi_set_client_name",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rtmidi_shutdown",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__rtmidi_shutdown",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rtmidi_shutdown",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rtmidi_in_port_count",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__rtmidi_in_port_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rtmidi_in_port_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rtmidi_in_port_name",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} index\n@returns {String}",
          "externalName": "__EXT_NATIVE__rtmidi_in_port_name",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rtmidi_in_port_name",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rtmidi_in_find_port",
          "argCount": 1,
          "args": [
            1
          ],
          "documentation": "@param {String} name_part\n@returns {Real}",
          "externalName": "__EXT_NATIVE__rtmidi_in_find_port",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rtmidi_in_find_port",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rtmidi_out_port_count",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__rtmidi_out_port_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rtmidi_out_port_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rtmidi_out_port_name",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} index\n@returns {String}",
          "externalName": "__EXT_NATIVE__rtmidi_out_port_name",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rtmidi_out_port_name",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rtmidi_out_find_port",
          "argCount": 1,
          "args": [
            1
          ],
          "documentation": "@param {String} name_part\n@returns {Real}",
          "externalName": "__EXT_NATIVE__rtmidi_out_find_port",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rtmidi_out_find_port",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__rtmidi_in_open",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__rtmidi_in_open",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__rtmidi_in_open",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__rtmidi_in_open_virtual",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__rtmidi_in_open_virtual",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__rtmidi_in_open_virtual",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rtmidi_in_close",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} handle\n@returns {Real}",
          "externalName": "__EXT_NATIVE__rtmidi_in_close",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rtmidi_in_close",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rtmidi_in_is_open",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} handle\n@returns {Real}",
          "externalName": "__EXT_NATIVE__rtmidi_in_is_open",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rtmidi_in_is_open",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rtmidi_in_get_name",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} handle\n@returns {String}",
          "externalName": "__EXT_NATIVE__rtmidi_in_get_name",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rtmidi_in_get_name",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rtmidi_in_ignore_types",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} handle\n@param {Real} sysex\n@param {Real} timing\n@param {Real} active_sensing\n@returns {Real}",
          "externalName": "__EXT_NATIVE__rtmidi_in_ignore_types",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rtmidi_in_ignore_types",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__rtmidi_in_set_callback",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__rtmidi_in_set_callback",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__rtmidi_in_set_callback",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rtmidi_out_open",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} index\n@returns {Real}",
          "externalName": "__EXT_NATIVE__rtmidi_out_open",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rtmidi_out_open",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rtmidi_out_open_virtual",
          "argCount": 1,
          "args": [
            1
          ],
          "documentation": "@param {String} port_name\n@returns {Real}",
          "externalName": "__EXT_NATIVE__rtmidi_out_open_virtual",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rtmidi_out_open_virtual",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rtmidi_out_close",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} handle\n@returns {Real}",
          "externalName": "__EXT_NATIVE__rtmidi_out_close",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rtmidi_out_close",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rtmidi_out_is_open",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} handle\n@returns {Real}",
          "externalName": "__EXT_NATIVE__rtmidi_out_is_open",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rtmidi_out_is_open",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rtmidi_out_get_name",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} handle\n@returns {String}",
          "externalName": "__EXT_NATIVE__rtmidi_out_get_name",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rtmidi_out_get_name",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__rtmidi_out_send",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__rtmidi_out_send",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__rtmidi_out_send",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rtmidi_out_note_on",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} handle\n@param {Real} channel\n@param {Real} note\n@param {Real} velocity\n@returns {Real}",
          "externalName": "__EXT_NATIVE__rtmidi_out_note_on",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rtmidi_out_note_on",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rtmidi_out_note_off",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} handle\n@param {Real} channel\n@param {Real} note\n@param {Real} velocity\n@returns {Real}",
          "externalName": "__EXT_NATIVE__rtmidi_out_note_off",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rtmidi_out_note_off",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rtmidi_out_control_change",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} handle\n@param {Real} channel\n@param {Real} controller\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE__rtmidi_out_control_change",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rtmidi_out_control_change",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rtmidi_out_program_change",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} handle\n@param {Real} channel\n@param {Real} program\n@returns {Real}",
          "externalName": "__EXT_NATIVE__rtmidi_out_program_change",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rtmidi_out_program_change",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rtmidi_out_pitch_bend",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} handle\n@param {Real} channel\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE__rtmidi_out_pitch_bend",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rtmidi_out_pitch_bend",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rtmidi_out_channel_pressure",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} handle\n@param {Real} channel\n@param {Real} pressure\n@returns {Real}",
          "externalName": "__EXT_NATIVE__rtmidi_out_channel_pressure",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rtmidi_out_channel_pressure",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rtmidi_out_all_notes_off",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} handle\n@returns {Real}",
          "externalName": "__EXT_NATIVE__rtmidi_out_all_notes_off",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rtmidi_out_all_notes_off",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__rtmidi_hotplug_set_callback",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__rtmidi_hotplug_set_callback",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__rtmidi_hotplug_set_callback",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rtmidi_hotplug_stop",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__rtmidi_hotplug_stop",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rtmidi_hotplug_stop",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMRtMidi_invocation_handler",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMRtMidi_invocation_handler",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMRtMidi_invocation_handler",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMRtMidi_queue_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMRtMidi_queue_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMRtMidi_queue_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        }
      ],
      "init": "",
      "kind": 4,
      "name": "",
      "origname": "",
      "ProxyFiles": [
        {
          "$GMProxyFile": "",
          "%Name": "GMRtMidi.dll",
          "name": "GMRtMidi.dll",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 6
        },
        {
          "$GMProxyFile": "",
          "%Name": "GMRtMidi.js",
          "name": "GMRtMidi.js",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 5
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMRtMidi.dylib",
          "name": "libGMRtMidi.dylib",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 1
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMRtMidi.so",
          "name": "libGMRtMidi.so",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 7
        }
      ],
      "resourceType": "GMExtensionFile",
      "resourceVersion": "2.0",
      "uncompress": false,
      "usesRunnerInterface": false
    }
  ],
  "gradleinject": null,
  "hasConvertedCodeInjection": true,
  "helpfile": "",
  "HTML5CodeInjection": "",
  "html5Props": false,
  "IncludedResources": [],
  "installdir": "",
  "iosCocoaPodDependencies": "",
  "iosCocoaPods": "",
  "ioscodeinjection": "",
  "iosdelegatename": "",
  "iosplistinject": "",
  "iosProps": true,
  "iosSystemFrameworkEntries": [
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "CoreMIDI.framework",
      "embed": 0,
      "name": "CoreMIDI.framework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "iosThirdPartyFrameworkEntries": [
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "GMRtMidi.xcframework",
      "embed": 0,
      "name": "GMRtMidi.xcframework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "license": "MIT",
  "maccompilerflags": "",
  "maclinkerflags": "-ObjC",
  "macsourcedir": "",
  "name": "GMRtMidi",
  "options": [],
  "optionsFile": "options.json",
  "packageId": "",
  "parent": {
    "name": "GMRtMidi",
    "path": "folders/GMRtMidi.yy"
  },
  "productId": "",
  "resourceType": "GMExtension",
  "resourceVersion": "2.0",
  "sourcedir": "",
  "supportedTargets": -1,
  "tvosclassname": null,
  "tvosCocoaPodDependencies": "",
  "tvosCocoaPods": "",
  "tvoscodeinjection": "",
  "tvosdelegatename": null,
  "tvosmaccompilerflags": "",
  "tvosmaclinkerflags": "",
  "tvosplistinject": null,
  "tvosProps": false,
  "tvosSystemFrameworkEntries": [],
  "tvosThirdPartyFrameworkEntries": []
}