{
  "$GMExtension": "",
  "%Name": "GMSteamAudio",
  "androidactivityinject": null,
  "androidclassname": "GMSteamAudio",
  "androidcodeinjection": "",
  "androidinject": null,
  "androidmanifestinject": null,
  "androidPermissions": [],
  "androidProps": true,
  "androidsourcedir": "",
  "author": "",
  "classname": "GMSteamAudio",
  "copyToTargets": 3035426161732616398,
  "description": "Spatial audio powered by Steam Audio",
  "exportToGame": true,
  "extensionVersion": "0.1.0",
  "files": [
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": -1,
      "filename": "GMSteamAudio.ext",
      "final": "steam_audio_shutdown",
      "functions": [
        {
          "$GMExtensionFunction": "",
          "%Name": "__steam_audio_init",
          "argCount": 4,
          "args": [
            1,
            2,
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_init",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__steam_audio_init",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_shutdown",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_shutdown",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_shutdown",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_is_initialized",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_is_initialized",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_is_initialized",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__steam_audio_last_error",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE____steam_audio_last_error",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__steam_audio_last_error",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_get_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__steam_audio_get_version",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_get_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__steam_audio_get_stats",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_get_stats",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__steam_audio_get_stats",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_set_master_volume",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} volume\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_set_master_volume",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_set_master_volume",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_get_master_volume",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_get_master_volume",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_get_master_volume",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_set_paused",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} paused\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_set_paused",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_set_paused",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_set_units",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} meters_per_unit\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_set_units",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_set_units",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_set_left_handed",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} left_handed\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_set_left_handed",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_set_left_handed",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__steam_audio_render",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_render",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__steam_audio_render",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_device_count",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_device_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_device_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_device_name",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} index\n@returns {String}",
          "externalName": "__EXT_NATIVE__steam_audio_device_name",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_device_name",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_device_set",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} index\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_device_set",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_device_set",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_listener_set_position",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} x\n@param {Real} y\n@param {Real} z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_listener_set_position",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_listener_set_position",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_listener_set_orientation",
          "argCount": 6,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} forward_x\n@param {Real} forward_y\n@param {Real} forward_z\n@param {Real} up_x\n@param {Real} up_y\n@param {Real} up_z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_listener_set_orientation",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_listener_set_orientation",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_hrtf_load_sofa",
          "argCount": 3,
          "args": [
            1,
            2,
            2
          ],
          "documentation": "@param {String} path\n@param {Real} volume\n@param {Real} normalize\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_hrtf_load_sofa",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_hrtf_load_sofa",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_hrtf_set",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} hrtf\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_hrtf_set",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_hrtf_set",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_hrtf_get",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_hrtf_get",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_hrtf_get",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_hrtf_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} hrtf\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_hrtf_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_hrtf_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_sound_load",
          "argCount": 1,
          "args": [
            1
          ],
          "documentation": "@param {String} path\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_sound_load",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_sound_load",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__steam_audio_sound_load_async",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_sound_load_async",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__steam_audio_sound_load_async",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__steam_audio_sound_decode",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_sound_decode",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__steam_audio_sound_decode",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__steam_audio_sound_from_pcm",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_sound_from_pcm",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__steam_audio_sound_from_pcm",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_sound_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} sound\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_sound_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_sound_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_sound_get_length",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} sound\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_sound_get_length",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_sound_get_length",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_sound_get_channels",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} sound\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_sound_get_channels",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_sound_get_channels",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_source_create",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} sound\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_source_create",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_source_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_source_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} source\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_source_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_source_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_play_at",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} sound\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@param {Real} volume\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_play_at",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_play_at",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_source_set_sound",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} source\n@param {Real} sound\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_source_set_sound",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_source_set_sound",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_source_play",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} source\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_source_play",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_source_play",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_source_pause",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} source\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_source_pause",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_source_pause",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_source_stop",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} source\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_source_stop",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_source_stop",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_source_get_state",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} source\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_source_get_state",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_source_get_state",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__steam_audio_source_set_end_callback",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_source_set_end_callback",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__steam_audio_source_set_end_callback",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_source_set_position",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} source\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_source_set_position",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_source_set_position",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_source_set_orientation",
          "argCount": 7,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} source\n@param {Real} forward_x\n@param {Real} forward_y\n@param {Real} forward_z\n@param {Real} up_x\n@param {Real} up_y\n@param {Real} up_z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_source_set_orientation",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_source_set_orientation",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_source_set_volume",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} source\n@param {Real} volume\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_source_set_volume",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_source_set_volume",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_source_set_pitch",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} source\n@param {Real} pitch\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_source_set_pitch",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_source_set_pitch",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_source_set_loop",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} source\n@param {Real} loop\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_source_set_loop",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_source_set_loop",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_source_set_time",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} source\n@param {Real} seconds\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_source_set_time",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_source_set_time",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_source_get_time",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} source\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_source_get_time",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_source_get_time",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__steam_audio_source_set_spatialize",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_source_set_spatialize",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__steam_audio_source_set_spatialize",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_source_set_spatial_blend",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} source\n@param {Real} blend\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_source_set_spatial_blend",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_source_set_spatial_blend",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__steam_audio_source_set_hrtf_interpolation",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_source_set_hrtf_interpolation",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__steam_audio_source_set_hrtf_interpolation",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__steam_audio_source_set_distance_model",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_source_set_distance_model",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__steam_audio_source_set_distance_model",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_source_set_air_absorption",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} source\n@param {Real} enabled\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_source_set_air_absorption",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_source_set_air_absorption",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_source_set_air_absorption_coefficients",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} source\n@param {Real} low\n@param {Real} mid\n@param {Real} high\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_source_set_air_absorption_coefficients",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_source_set_air_absorption_coefficients",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_source_set_directivity",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} source\n@param {Real} dipole_weight\n@param {Real} dipole_power\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_source_set_directivity",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_source_set_directivity",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__steam_audio_source_get_info",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} source\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_source_get_info",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__steam_audio_source_get_info",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_material_create",
          "argCount": 7,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} absorption_low\n@param {Real} absorption_mid\n@param {Real} absorption_high\n@param {Real} scattering\n@param {Real} transmission_low\n@param {Real} transmission_mid\n@param {Real} transmission_high\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_material_create",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_material_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_material_set",
          "argCount": 8,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} material\n@param {Real} absorption_low\n@param {Real} absorption_mid\n@param {Real} absorption_high\n@param {Real} scattering\n@param {Real} transmission_low\n@param {Real} transmission_mid\n@param {Real} transmission_high\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_material_set",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_material_set",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_material_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} material\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_material_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_material_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_mesh_create_box",
          "argCount": 7,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} x1\n@param {Real} y1\n@param {Real} z1\n@param {Real} x2\n@param {Real} y2\n@param {Real} z2\n@param {Real} material\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_mesh_create_box",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_mesh_create_box",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__steam_audio_mesh_create_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_mesh_create_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__steam_audio_mesh_create_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_mesh_create_instance",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} mesh\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_mesh_create_instance",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_mesh_create_instance",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_mesh_set_transform",
          "argCount": 10,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} mesh\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@param {Real} xrotation\n@param {Real} yrotation\n@param {Real} zrotation\n@param {Real} xscale\n@param {Real} yscale\n@param {Real} zscale\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_mesh_set_transform",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_mesh_set_transform",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_mesh_set_material",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} mesh\n@param {Real} material\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_mesh_set_material",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_mesh_set_material",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_mesh_set_enabled",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} mesh\n@param {Real} enabled\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_mesh_set_enabled",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_mesh_set_enabled",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_mesh_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} mesh\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_mesh_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_mesh_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_scene_clear",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_scene_clear",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_scene_clear",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_scene_is_ready",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_scene_is_ready",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_scene_is_ready",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__steam_audio_source_set_occlusion",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_source_set_occlusion",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__steam_audio_source_set_occlusion",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__steam_audio_source_set_transmission",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_source_set_transmission",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__steam_audio_source_set_transmission",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__steam_audio_reflections_start",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_reflections_start",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__steam_audio_reflections_start",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_reflections_stop",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_reflections_stop",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_reflections_stop",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_reflections_set_volume",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} volume\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_reflections_set_volume",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_reflections_set_volume",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__steam_audio_reverb_set_mode",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_reverb_set_mode",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__steam_audio_reverb_set_mode",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__steam_audio_reverb_get_info",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_reverb_get_info",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__steam_audio_reverb_get_info",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_source_set_reverb",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} source\n@param {Real} level\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_source_set_reverb",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_source_set_reverb",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__steam_audio_source_set_reflections",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_source_set_reflections",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__steam_audio_source_set_reflections",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_source_set_pathing",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} source\n@param {Real} enabled\n@param {Real} level\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_source_set_pathing",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_source_set_pathing",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_probes_create",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_probes_create",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_probes_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_probes_add",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} probes\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@param {Real} radius\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_probes_add",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_probes_add",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_probes_add_floor",
          "argCount": 12,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} probes\n@param {Real} x1\n@param {Real} y1\n@param {Real} z1\n@param {Real} x2\n@param {Real} y2\n@param {Real} z2\n@param {Real} spacing\n@param {Real} height\n@param {Real} up_x\n@param {Real} up_y\n@param {Real} up_z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_probes_add_floor",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_probes_add_floor",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_probes_add_source_point",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} probes\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@param {Real} radius\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_probes_add_source_point",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_probes_add_source_point",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_probes_get_count",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} probes\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_probes_get_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_probes_get_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__steam_audio_probes_get_position",
          "argCount": 4,
          "args": [
            2,
            2,
            1,
            2
          ],
          "documentation": "@param {Real} probes\n@param {Real} index\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_probes_get_position",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__steam_audio_probes_get_position",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__steam_audio_probes_bake",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_probes_bake",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__steam_audio_probes_bake",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_bake_cancel",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_bake_cancel",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_bake_cancel",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_probes_use",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} probes\n@param {Real} enabled\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_probes_use",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_probes_use",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_probes_save",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} probes\n@param {String} path\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_probes_save",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_probes_save",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_probes_load",
          "argCount": 1,
          "args": [
            1
          ],
          "documentation": "@param {String} path\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_probes_load",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_probes_load",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__steam_audio_probes_load_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_probes_load_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__steam_audio_probes_load_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "steam_audio_probes_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} probes\n@returns {Real}",
          "externalName": "__EXT_NATIVE__steam_audio_probes_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "steam_audio_probes_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__steam_audio_check_library",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE____steam_audio_check_library",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__steam_audio_check_library",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMSteamAudio_invocation_handler",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMSteamAudio_invocation_handler",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMSteamAudio_invocation_handler",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMSteamAudio_queue_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMSteamAudio_queue_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMSteamAudio_queue_buffer",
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
          "%Name": "GMSteamAudio.dll",
          "name": "GMSteamAudio.dll",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 6
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMSteamAudio.dylib",
          "name": "libGMSteamAudio.dylib",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 1
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMSteamAudio.so",
          "name": "libGMSteamAudio.so",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 7
        }
      ],
      "resourceType": "GMExtensionFile",
      "resourceVersion": "2.0",
      "uncompress": false,
      "usesRunnerInterface": false
    },
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": 64,
      "filename": "phonon.dll",
      "final": "",
      "functions": [],
      "init": "",
      "kind": 1,
      "name": "",
      "origname": "",
      "ProxyFiles": [],
      "resourceType": "GMExtensionFile",
      "resourceVersion": "2.0",
      "uncompress": false,
      "usesRunnerInterface": false
    },
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": 2,
      "filename": "libphonon.dylib",
      "final": "",
      "functions": [],
      "init": "",
      "kind": 1,
      "name": "",
      "origname": "",
      "ProxyFiles": [],
      "resourceType": "GMExtensionFile",
      "resourceVersion": "2.0",
      "uncompress": false,
      "usesRunnerInterface": false
    },
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": 128,
      "filename": "libphonon.so",
      "final": "",
      "functions": [],
      "init": "",
      "kind": 1,
      "name": "",
      "origname": "",
      "ProxyFiles": [],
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
      "%Name": "Accelerate.framework",
      "embed": 0,
      "name": "Accelerate.framework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "iosThirdPartyFrameworkEntries": [
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "GMSteamAudio.xcframework",
      "embed": 0,
      "name": "GMSteamAudio.xcframework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    },
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "phonon.xcframework",
      "embed": 0,
      "name": "phonon.xcframework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "license": "Apache-2.0",
  "maccompilerflags": "",
  "maclinkerflags": "-ObjC",
  "macsourcedir": "",
  "name": "GMSteamAudio",
  "options": [],
  "optionsFile": "options.json",
  "packageId": "",
  "parent": {
    "name": "GMSteamAudio",
    "path": "folders/GMSteamAudio.yy"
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