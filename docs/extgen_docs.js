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
 * @function_partial __steam_audio_last_error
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
 * @function_partial steam_audio_render
 * @param {Buffer} data
 * @param {Real} offset
 * @param {Real} frames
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
 * @function_partial steam_audio_material_create
 * @param {Real} absorption_low
 * @param {Real} absorption_mid
 * @param {Real} absorption_high
 * @param {Real} scattering
 * @param {Real} transmission_low
 * @param {Real} transmission_mid
 * @param {Real} transmission_high
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_material_set
 * @param {Real} material
 * @param {Real} absorption_low
 * @param {Real} absorption_mid
 * @param {Real} absorption_high
 * @param {Real} scattering
 * @param {Real} transmission_low
 * @param {Real} transmission_mid
 * @param {Real} transmission_high
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_material_destroy
 * @param {Real} material
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_mesh_create_box
 * @param {Real} x1
 * @param {Real} y1
 * @param {Real} z1
 * @param {Real} x2
 * @param {Real} y2
 * @param {Real} z2
 * @param {Real} material
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_mesh_create_buffer
 * @param {Buffer} data
 * @param {Real} offset
 * @param {Real} vertex_count
 * @param {Real} stride
 * @param {Real} position_offset
 * @param {Real} material
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_mesh_create_instance
 * @param {Real} mesh
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_mesh_set_transform
 * @param {Real} mesh
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} xrotation
 * @param {Real} yrotation
 * @param {Real} zrotation
 * @param {Real} xscale
 * @param {Real} yscale
 * @param {Real} zscale
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_mesh_set_material
 * @param {Real} mesh
 * @param {Real} material
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_mesh_set_enabled
 * @param {Real} mesh
 * @param {Bool} enabled
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_mesh_destroy
 * @param {Real} mesh
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_scene_clear
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_scene_is_ready
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial steam_audio_source_set_occlusion
 * @param {Real} source
 * @param {Enum.SteamAudioOcclusion} mode
 * @param {Real} radius
 * @param {Real} samples
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_source_set_transmission
 * @param {Real} source
 * @param {Enum.SteamAudioTransmission} mode
 * @param {Real} max_walls
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_reflections_start
 * @param {Struct.SteamAudioReflectionSettings} [settings]
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_reflections_stop
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_reflections_set_volume
 * @param {Real} volume
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_reverb_set_mode
 * @param {Enum.SteamAudioReflections} mode
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_reverb_get_info
 * @returns {Struct.SteamAudioReverbInfo}
 * @function_end
 */

/**
 * @function_partial steam_audio_source_set_reverb
 * @param {Real} source
 * @param {Real} level
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_source_set_reflections
 * @param {Real} source
 * @param {Enum.SteamAudioReflections} mode
 * @param {Real} level
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_source_set_pathing
 * @param {Real} source
 * @param {Bool} enabled
 * @param {Real} level
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_probes_create
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_probes_add
 * @param {Real} probes
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} radius
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_probes_add_floor
 * @param {Real} probes
 * @param {Real} x1
 * @param {Real} y1
 * @param {Real} z1
 * @param {Real} x2
 * @param {Real} y2
 * @param {Real} z2
 * @param {Real} spacing
 * @param {Real} height
 * @param {Real} up_x
 * @param {Real} up_y
 * @param {Real} up_z
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_probes_add_source_point
 * @param {Real} probes
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} radius
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_probes_get_count
 * @param {Real} probes
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_probes_get_position
 * @param {Real} probes
 * @param {Real} index
 * @returns {Struct.SteamAudioPosition}
 * @function_end
 */

/**
 * @function_partial steam_audio_probes_bake
 * @param {Real} probes
 * @param {Struct.SteamAudioBakeSettings} [settings]
 * @param {Function} [on_progress]
 * @param {Function} on_done
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_bake_cancel
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_probes_use
 * @param {Real} probes
 * @param {Bool} enabled
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_probes_save
 * @param {Real} probes
 * @param {String} path
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_probes_load
 * @param {String} path
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_probes_load_buffer
 * @param {Buffer} data
 * @param {Real} offset
 * @param {Real} size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial steam_audio_probes_destroy
 * @param {Real} probes
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __steam_audio_check_library
 * @returns {Real}
 * @function_end
 */

/**
 * @struct_partial SteamAudioSettings
 * @member {Real} [sample_rate]
 * @member {Real} [frame_size]
 * @member {Real} [device]
 * @member {Real} [max_sources]
 * @member {Bool} [offline]
 * @struct_end
 */

/**
 * @struct_partial SteamAudioReflectionSettings
 * @member {Enum.SteamAudioReflectionType} [kind]
 * @member {Enum.SteamAudioQuality} [quality]
 * @member {Real} [rays]
 * @member {Real} [bounces]
 * @member {Real} [duration]
 * @member {Real} [order]
 * @member {Real} [rate]
 * @member {Real} [threads]
 * @member {Real} [max_sources]
 * @struct_end
 */

/**
 * @struct_partial SteamAudioBakeSettings
 * @member {Bool} [reverb]
 * @member {Bool} [pathing]
 * @member {Real} [rays]
 * @member {Real} [bounces]
 * @member {Real} [duration]
 * @member {Real} [order]
 * @member {Real} [threads]
 * @member {Real} [sight_range]
 * @member {Real} [path_range]
 * @struct_end
 */

/**
 * @struct_partial SteamAudioReverbInfo
 * @member {Enum.SteamAudioReflectionType} kind
 * @member {Real} time_low
 * @member {Real} time_mid
 * @member {Real} time_high
 * @member {Real} runs
 * @struct_end
 */

/**
 * @struct_partial SteamAudioPosition
 * @member {Real} x
 * @member {Real} y
 * @member {Real} z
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
 * @member {Real} simulation_ms
 * @member {Real} reflections_ms
 * @member {Real} reflections_rate
 * @member {Real} meshes
 * @member {Real} triangles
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
 * @member {Real} occlusion
 * @member {Real} transmission_low
 * @member {Real} transmission_mid
 * @member {Real} transmission_high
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
 * @member LibraryMissing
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

/**
 * @enum_partial SteamAudioMaterial
 * @member Generic
 * @member Brick
 * @member Concrete
 * @member Ceramic
 * @member Gravel
 * @member Carpet
 * @member Glass
 * @member Plaster
 * @member Wood
 * @member Metal
 * @member Stone
 * @member Curtain
 * @enum_end
 */

/**
 * @enum_partial SteamAudioOcclusion
 * @member Off
 * @member Ray
 * @member Volumetric
 * @enum_end
 */

/**
 * @enum_partial SteamAudioTransmission
 * @member Off
 * @member Simple
 * @member Full
 * @enum_end
 */

/**
 * @enum_partial SteamAudioReflectionType
 * @member Auto
 * @member Parametric
 * @member Hybrid
 * @member Convolution
 * @enum_end
 */

/**
 * @enum_partial SteamAudioQuality
 * @member Low
 * @member Medium
 * @member High
 * @enum_end
 */

/**
 * @enum_partial SteamAudioReflections
 * @member Off
 * @member Realtime
 * @member Baked
 * @enum_end
 */

