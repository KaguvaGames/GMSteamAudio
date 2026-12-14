/**
 * @function_partial steam_audio_init
 * @param {Struct.SteamAudioSettings} [settings]
 * @returns {Enum.SteamAudioError}
 * @function_end
 */

/**
 * @function_partial steam_audio_shutdown
 * @function_end
 */

/**
 * @function_partial steam_audio_is_initialized
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial steam_audio_last_error
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial steam_audio_get_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial steam_audio_get_stats
 * @returns {Struct.SteamAudioStats}
 * @function_end
 */

/**
 * @function_partial steam_audio_set_master_volume
 * @param {Real} volume
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_get_master_volume
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_set_paused
 * @param {Bool} paused
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_set_units
 * @param {Real} meters_per_unit
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_set_left_handed
 * @param {Bool} left_handed
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_device_count
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_device_name
 * @param {Real} index
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial steam_audio_device_set
 * @param {Real} index
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_listener_set_position
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_listener_set_orientation
 * @param {Real} forward_x
 * @param {Real} forward_y
 * @param {Real} forward_z
 * @param {Real} up_x
 * @param {Real} up_y
 * @param {Real} up_z
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_hrtf_load_sofa
 * @param {String} path
 * @param {Real} volume
 * @param {Bool} normalize
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_hrtf_set
 * @param {Real} hrtf
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_hrtf_get
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_hrtf_destroy
 * @param {Real} hrtf
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_sound_load
 * @param {String} path
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_sound_load_async
 * @param {String} path
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_sound_decode
 * @param {Buffer} data
 * @param {Real} offset
 * @param {Real} size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_sound_from_pcm
 * @param {Buffer} data
 * @param {Real} offset
 * @param {Real} frames
 * @param {Real} channels
 * @param {Real} sample_rate
 * @param {Enum.SteamAudioPcmFormat} format
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_sound_destroy
 * @param {Real} sound
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_sound_get_length
 * @param {Real} sound
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_sound_get_channels
 * @param {Real} sound
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_source_create
 * @param {Real} sound
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_source_destroy
 * @param {Real} source
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_play_at
 * @param {Real} sound
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} volume
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_source_set_sound
 * @param {Real} source
 * @param {Real} sound
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_source_play
 * @param {Real} source
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_source_pause
 * @param {Real} source
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_source_stop
 * @param {Real} source
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_source_get_state
 * @param {Real} source
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_source_set_end_callback
 * @param {Real} source
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_source_set_position
 * @param {Real} source
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_source_set_orientation
 * @param {Real} source
 * @param {Real} forward_x
 * @param {Real} forward_y
 * @param {Real} forward_z
 * @param {Real} up_x
 * @param {Real} up_y
 * @param {Real} up_z
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_source_set_volume
 * @param {Real} source
 * @param {Real} volume
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_source_set_pitch
 * @param {Real} source
 * @param {Real} pitch
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_source_set_loop
 * @param {Real} source
 * @param {Bool} loop
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_source_set_time
 * @param {Real} source
 * @param {Real} seconds
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_source_get_time
 * @param {Real} source
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_source_set_spatialize
 * @param {Real} source
 * @param {Enum.SteamAudioSpatialize} mode
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_source_set_spatial_blend
 * @param {Real} source
 * @param {Real} blend
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_source_set_hrtf_interpolation
 * @param {Real} source
 * @param {Enum.SteamAudioHrtfInterpolation} mode
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_source_set_distance_model
 * @param {Real} source
 * @param {Enum.SteamAudioDistanceModel} model
 * @param {Real} min_distance
 * @param {Real} max_distance
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_source_set_air_absorption
 * @param {Real} source
 * @param {Bool} enabled
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_source_set_air_absorption_coefficients
 * @param {Real} source
 * @param {Real} low
 * @param {Real} mid
 * @param {Real} high
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_source_set_directivity
 * @param {Real} source
 * @param {Real} dipole_weight
 * @param {Real} dipole_power
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_source_get_info
 * @param {Real} source
 * @returns {Struct.SteamAudioSourceInfo}
 * @function_end
 */

/**
 * @struct_partial SteamAudioSettings
 * @member {Real} [sample_rate]
 * @member {Real} [frame_size]
 * @member {Real} [device]
 * @member {Real} [max_sources]
 * @struct_end
 */

/**
 * @struct_partial SteamAudioStats
 * @member {Real} sample_rate
 * @member {Real} frame_size
 * @member {Real} sources
 * @member {Real} sources_playing
 * @member {Real} sounds
 * @member {Real} dsp_load
 * @member {Real} underruns
 * @member {Real} latency_ms
 * @member {Real} simulation_rate
 * @struct_end
 */

/**
 * @struct_partial SteamAudioSourceInfo
 * @member {Real} distance
 * @member {Real} distance_attenuation
 * @member {Real} air_absorption_low
 * @member {Real} air_absorption_mid
 * @member {Real} air_absorption_high
 * @member {Real} directivity
 * @member {Real} direction_x
 * @member {Real} direction_y
 * @member {Real} direction_z
 * @member {Real} time
 * @member {Enum.SteamAudioSourceState} state
 * @struct_end
 */

/**
 * @enum_partial SteamAudioError
 * @member Ok
 * @member NotInitialized
 * @member AlreadyInitialized
 * @member DeviceFailed
 * @member SdkFailed
 * @member InvalidHandle
 * @member FileNotFound
 * @member DecodeFailed
 * @member InvalidArgument
 * @member Unsupported
 * @member Busy
 * @enum_end
 */

/**
 * @enum_partial SteamAudioSpatialize
 * @member Off
 * @member Panning
 * @member Binaural
 * @enum_end
 */

/**
 * @enum_partial SteamAudioHrtfInterpolation
 * @member Nearest
 * @member Bilinear
 * @enum_end
 */

/**
 * @enum_partial SteamAudioDistanceModel
 * @member None
 * @member Default
 * @member Inverse
 * @member Linear
 * @enum_end
 */

/**
 * @enum_partial SteamAudioSourceState
 * @member Stopped
 * @member Playing
 * @member Paused
 * @enum_end
 */

/**
 * @enum_partial SteamAudioPcmFormat
 * @member S16
 * @member F32
 * @enum_end
 */

