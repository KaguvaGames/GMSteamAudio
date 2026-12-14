// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum SteamAudioError
{
    Ok = 0,
    NotInitialized = -1,
    AlreadyInitialized = -2,
    DeviceFailed = -3,
    SdkFailed = -4,
    InvalidHandle = -5,
    FileNotFound = -6,
    DecodeFailed = -7,
    InvalidArgument = -8,
    Unsupported = -9,
    Busy = -10
}

enum SteamAudioSpatialize
{
    Off = 0,
    Panning = 1,
    Binaural = 2
}

enum SteamAudioHrtfInterpolation
{
    Nearest = 0,
    Bilinear = 1
}

enum SteamAudioDistanceModel
{
    None = 0,
    Default = 1,
    Inverse = 2,
    Linear = 3
}

enum SteamAudioSourceState
{
    Stopped = 0,
    Playing = 1,
    Paused = 2
}

enum SteamAudioPcmFormat
{
    S16 = 0,
    F32 = 1
}

// #####################################################################
// # Constructors
// #####################################################################

/**
 * @returns {Struct.SteamAudioSettings}
 */
function SteamAudioSettings() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2127229330;

    self.sample_rate = undefined;
    self.frame_size = undefined;
    self.device = undefined;
    self.max_sources = undefined;

}

/**
 * @returns {Struct.SteamAudioStats}
 */
function SteamAudioStats() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3155427090;

    self.sample_rate = undefined;
    self.frame_size = undefined;
    self.sources = undefined;
    self.sources_playing = undefined;
    self.sounds = undefined;
    self.dsp_load = undefined;
    self.underruns = undefined;
    self.latency_ms = undefined;
    self.simulation_rate = undefined;

}

/**
 * @returns {Struct.SteamAudioSourceInfo}
 */
function SteamAudioSourceInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1949736194;

    self.distance = undefined;
    self.distance_attenuation = undefined;
    self.air_absorption_low = undefined;
    self.air_absorption_mid = undefined;
    self.air_absorption_high = undefined;
    self.directivity = undefined;
    self.direction_x = undefined;
    self.direction_y = undefined;
    self.direction_z = undefined;
    self.time = undefined;
    self.state = undefined;

}

// #####################################################################
// # Codecs
// #####################################################################

/**
 * @func __SteamAudioSettings_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.SteamAudioSettings} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __SteamAudioSettings_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: sample_rate, type: optional<Int32>
        if (is_undefined(self.sample_rate))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.sample_rate)) show_error($"{_where} :: self.sample_rate expected number", true);
            buffer_write(_buffer, buffer_s32, self.sample_rate);
        }

        // field: frame_size, type: optional<Int32>
        if (is_undefined(self.frame_size))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.frame_size)) show_error($"{_where} :: self.frame_size expected number", true);
            buffer_write(_buffer, buffer_s32, self.frame_size);
        }

        // field: device, type: optional<Int32>
        if (is_undefined(self.device))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.device)) show_error($"{_where} :: self.device expected number", true);
            buffer_write(_buffer, buffer_s32, self.device);
        }

        // field: max_sources, type: optional<Int32>
        if (is_undefined(self.max_sources))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.max_sources)) show_error($"{_where} :: self.max_sources expected number", true);
            buffer_write(_buffer, buffer_s32, self.max_sources);
        }

    }
}

/**
 * @func __SteamAudioSettings_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.SteamAudioSettings}
 * @ignore
 */
function __SteamAudioSettings_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new SteamAudioSettings();
    with (_inst)
    {
        // field: sample_rate, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.sample_rate = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.sample_rate = undefined;
        }

        // field: frame_size, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.frame_size = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.frame_size = undefined;
        }

        // field: device, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.device = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.device = undefined;
        }

        // field: max_sources, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.max_sources = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.max_sources = undefined;
        }

    }

    return _inst;
}

/**
 * @func __SteamAudioStats_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.SteamAudioStats} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __SteamAudioStats_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: sample_rate, type: Int32
        if (!is_numeric(self.sample_rate)) show_error($"{_where} :: self.sample_rate expected number", true);
        buffer_write(_buffer, buffer_s32, self.sample_rate);

        // field: frame_size, type: Int32
        if (!is_numeric(self.frame_size)) show_error($"{_where} :: self.frame_size expected number", true);
        buffer_write(_buffer, buffer_s32, self.frame_size);

        // field: sources, type: Int32
        if (!is_numeric(self.sources)) show_error($"{_where} :: self.sources expected number", true);
        buffer_write(_buffer, buffer_s32, self.sources);

        // field: sources_playing, type: Int32
        if (!is_numeric(self.sources_playing)) show_error($"{_where} :: self.sources_playing expected number", true);
        buffer_write(_buffer, buffer_s32, self.sources_playing);

        // field: sounds, type: Int32
        if (!is_numeric(self.sounds)) show_error($"{_where} :: self.sounds expected number", true);
        buffer_write(_buffer, buffer_s32, self.sounds);

        // field: dsp_load, type: Float64
        if (!is_numeric(self.dsp_load)) show_error($"{_where} :: self.dsp_load expected number", true);
        buffer_write(_buffer, buffer_f64, self.dsp_load);

        // field: underruns, type: Int32
        if (!is_numeric(self.underruns)) show_error($"{_where} :: self.underruns expected number", true);
        buffer_write(_buffer, buffer_s32, self.underruns);

        // field: latency_ms, type: Float64
        if (!is_numeric(self.latency_ms)) show_error($"{_where} :: self.latency_ms expected number", true);
        buffer_write(_buffer, buffer_f64, self.latency_ms);

        // field: simulation_rate, type: Float64
        if (!is_numeric(self.simulation_rate)) show_error($"{_where} :: self.simulation_rate expected number", true);
        buffer_write(_buffer, buffer_f64, self.simulation_rate);

    }
}

/**
 * @func __SteamAudioStats_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.SteamAudioStats}
 * @ignore
 */
function __SteamAudioStats_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new SteamAudioStats();
    with (_inst)
    {
        // field: sample_rate, type: Int32
        self.sample_rate = buffer_read(_buffer, buffer_s32);

        // field: frame_size, type: Int32
        self.frame_size = buffer_read(_buffer, buffer_s32);

        // field: sources, type: Int32
        self.sources = buffer_read(_buffer, buffer_s32);

        // field: sources_playing, type: Int32
        self.sources_playing = buffer_read(_buffer, buffer_s32);

        // field: sounds, type: Int32
        self.sounds = buffer_read(_buffer, buffer_s32);

        // field: dsp_load, type: Float64
        self.dsp_load = buffer_read(_buffer, buffer_f64);

        // field: underruns, type: Int32
        self.underruns = buffer_read(_buffer, buffer_s32);

        // field: latency_ms, type: Float64
        self.latency_ms = buffer_read(_buffer, buffer_f64);

        // field: simulation_rate, type: Float64
        self.simulation_rate = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __SteamAudioSourceInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.SteamAudioSourceInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __SteamAudioSourceInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: distance, type: Float64
        if (!is_numeric(self.distance)) show_error($"{_where} :: self.distance expected number", true);
        buffer_write(_buffer, buffer_f64, self.distance);

        // field: distance_attenuation, type: Float64
        if (!is_numeric(self.distance_attenuation)) show_error($"{_where} :: self.distance_attenuation expected number", true);
        buffer_write(_buffer, buffer_f64, self.distance_attenuation);

        // field: air_absorption_low, type: Float64
        if (!is_numeric(self.air_absorption_low)) show_error($"{_where} :: self.air_absorption_low expected number", true);
        buffer_write(_buffer, buffer_f64, self.air_absorption_low);

        // field: air_absorption_mid, type: Float64
        if (!is_numeric(self.air_absorption_mid)) show_error($"{_where} :: self.air_absorption_mid expected number", true);
        buffer_write(_buffer, buffer_f64, self.air_absorption_mid);

        // field: air_absorption_high, type: Float64
        if (!is_numeric(self.air_absorption_high)) show_error($"{_where} :: self.air_absorption_high expected number", true);
        buffer_write(_buffer, buffer_f64, self.air_absorption_high);

        // field: directivity, type: Float64
        if (!is_numeric(self.directivity)) show_error($"{_where} :: self.directivity expected number", true);
        buffer_write(_buffer, buffer_f64, self.directivity);

        // field: direction_x, type: Float64
        if (!is_numeric(self.direction_x)) show_error($"{_where} :: self.direction_x expected number", true);
        buffer_write(_buffer, buffer_f64, self.direction_x);

        // field: direction_y, type: Float64
        if (!is_numeric(self.direction_y)) show_error($"{_where} :: self.direction_y expected number", true);
        buffer_write(_buffer, buffer_f64, self.direction_y);

        // field: direction_z, type: Float64
        if (!is_numeric(self.direction_z)) show_error($"{_where} :: self.direction_z expected number", true);
        buffer_write(_buffer, buffer_f64, self.direction_z);

        // field: time, type: Float64
        if (!is_numeric(self.time)) show_error($"{_where} :: self.time expected number", true);
        buffer_write(_buffer, buffer_f64, self.time);

        // field: state, type: enum SteamAudioSourceState

        if (!is_numeric(self.state)) show_error($"{_where} :: self.state expected number", true);
        buffer_write(_buffer, buffer_s32, self.state);

    }
}

/**
 * @func __SteamAudioSourceInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.SteamAudioSourceInfo}
 * @ignore
 */
function __SteamAudioSourceInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new SteamAudioSourceInfo();
    with (_inst)
    {
        // field: distance, type: Float64
        self.distance = buffer_read(_buffer, buffer_f64);

        // field: distance_attenuation, type: Float64
        self.distance_attenuation = buffer_read(_buffer, buffer_f64);

        // field: air_absorption_low, type: Float64
        self.air_absorption_low = buffer_read(_buffer, buffer_f64);

        // field: air_absorption_mid, type: Float64
        self.air_absorption_mid = buffer_read(_buffer, buffer_f64);

        // field: air_absorption_high, type: Float64
        self.air_absorption_high = buffer_read(_buffer, buffer_f64);

        // field: directivity, type: Float64
        self.directivity = buffer_read(_buffer, buffer_f64);

        // field: direction_x, type: Float64
        self.direction_x = buffer_read(_buffer, buffer_f64);

        // field: direction_y, type: Float64
        self.direction_y = buffer_read(_buffer, buffer_f64);

        // field: direction_z, type: Float64
        self.direction_z = buffer_read(_buffer, buffer_f64);

        // field: time, type: Float64
        self.time = buffer_read(_buffer, buffer_f64);

        // field: state, type: enum SteamAudioSourceState
        self.state = buffer_read(_buffer, buffer_s32);

    }

    return _inst;
}

// #####################################################################
// # Functions
// #####################################################################

/**
 * @param {Struct.SteamAudioSettings} _settings
 * @returns {Enum.SteamAudioError}
 */
function steam_audio_init(_settings)
{
    var __available__ = __GMSteamAudio_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _settings, type: optional<struct SteamAudioSettings>
    if (is_undefined(_settings))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_settings.__uid != 2127229330) show_error($"{_GMFUNCTION_} :: _settings expected SteamAudioSettings", true);
        __SteamAudioSettings_encode(_settings, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __steam_audio_init(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

// Skipping function steam_audio_shutdown (no wrapper is required)


// Skipping function steam_audio_is_initialized (no wrapper is required)


// Skipping function steam_audio_last_error (no wrapper is required)


// Skipping function steam_audio_get_version (no wrapper is required)


/**
 * @returns {Struct.SteamAudioStats}
 */
function steam_audio_get_stats()
{
    var __available__ = __GMSteamAudio_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __steam_audio_get_stats(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __SteamAudioStats_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

// Skipping function steam_audio_set_master_volume (no wrapper is required)


// Skipping function steam_audio_get_master_volume (no wrapper is required)


// Skipping function steam_audio_set_paused (no wrapper is required)


// Skipping function steam_audio_set_units (no wrapper is required)


// Skipping function steam_audio_set_left_handed (no wrapper is required)


// Skipping function steam_audio_device_count (no wrapper is required)


// Skipping function steam_audio_device_name (no wrapper is required)


// Skipping function steam_audio_device_set (no wrapper is required)


// Skipping function steam_audio_listener_set_position (no wrapper is required)


// Skipping function steam_audio_listener_set_orientation (no wrapper is required)


// Skipping function steam_audio_hrtf_load_sofa (no wrapper is required)


// Skipping function steam_audio_hrtf_set (no wrapper is required)


// Skipping function steam_audio_hrtf_get (no wrapper is required)


// Skipping function steam_audio_hrtf_destroy (no wrapper is required)


// Skipping function steam_audio_sound_load (no wrapper is required)


/**
 * @param {String} _path
 * @param {Function} _callback
 * @returns {Real}
 */
function steam_audio_sound_load_async(_path, _callback)
{
    var __available__ = __GMSteamAudio_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMSteamAudio_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _path, type: String
    if (!is_string(_path)) show_error($"{_GMFUNCTION_} :: _path expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_path));
    buffer_write(__args_buffer__, buffer_string, _path);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __steam_audio_sound_load_async(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _data
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Real}
 */
function steam_audio_sound_decode(_data, _offset, _size)
{
    var __available__ = __GMSteamAudio_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _data, type: Buffer
    if (!buffer_exists(_data)) show_error($"{_GMFUNCTION_} :: _data expected Id.Buffer", true);
    __GMSteamAudio_queue_buffer(buffer_get_address(_data), buffer_get_size(_data));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    var __return_value__ = __steam_audio_sound_decode(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _data
 * @param {Real} _offset
 * @param {Real} _frames
 * @param {Real} _channels
 * @param {Real} _sample_rate
 * @param {Enum.SteamAudioPcmFormat} _format
 * @returns {Real}
 */
function steam_audio_sound_from_pcm(_data, _offset, _frames, _channels, _sample_rate, _format)
{
    var __available__ = __GMSteamAudio_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _data, type: Buffer
    if (!buffer_exists(_data)) show_error($"{_GMFUNCTION_} :: _data expected Id.Buffer", true);
    __GMSteamAudio_queue_buffer(buffer_get_address(_data), buffer_get_size(_data));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _frames, type: Int32
    if (!is_numeric(_frames)) show_error($"{_GMFUNCTION_} :: _frames expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _frames);

    // param: _channels, type: Int32
    if (!is_numeric(_channels)) show_error($"{_GMFUNCTION_} :: _channels expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _channels);

    // param: _sample_rate, type: Int32
    if (!is_numeric(_sample_rate)) show_error($"{_GMFUNCTION_} :: _sample_rate expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _sample_rate);

    // param: _format, type: enum SteamAudioPcmFormat

    if (!is_numeric(_format)) show_error($"{_GMFUNCTION_} :: _format expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _format);

    var __return_value__ = __steam_audio_sound_from_pcm(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function steam_audio_sound_destroy (no wrapper is required)


// Skipping function steam_audio_sound_get_length (no wrapper is required)


// Skipping function steam_audio_sound_get_channels (no wrapper is required)


// Skipping function steam_audio_source_create (no wrapper is required)


// Skipping function steam_audio_source_destroy (no wrapper is required)


// Skipping function steam_audio_play_at (no wrapper is required)


// Skipping function steam_audio_source_set_sound (no wrapper is required)


// Skipping function steam_audio_source_play (no wrapper is required)


// Skipping function steam_audio_source_pause (no wrapper is required)


// Skipping function steam_audio_source_stop (no wrapper is required)


// Skipping function steam_audio_source_get_state (no wrapper is required)


/**
 * @param {Real} _source
 * @param {Function} _callback
 * @returns {Real}
 */
function steam_audio_source_set_end_callback(_source, _callback)
{
    var __available__ = __GMSteamAudio_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMSteamAudio_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _source, type: Int32
    if (!is_numeric(_source)) show_error($"{_GMFUNCTION_} :: _source expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _source);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __steam_audio_source_set_end_callback(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function steam_audio_source_set_position (no wrapper is required)


// Skipping function steam_audio_source_set_orientation (no wrapper is required)


// Skipping function steam_audio_source_set_volume (no wrapper is required)


// Skipping function steam_audio_source_set_pitch (no wrapper is required)


// Skipping function steam_audio_source_set_loop (no wrapper is required)


// Skipping function steam_audio_source_set_time (no wrapper is required)


// Skipping function steam_audio_source_get_time (no wrapper is required)


/**
 * @param {Real} _source
 * @param {Enum.SteamAudioSpatialize} _mode
 * @returns {Real}
 */
function steam_audio_source_set_spatialize(_source, _mode)
{
    var __available__ = __GMSteamAudio_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _source, type: Int32
    if (!is_numeric(_source)) show_error($"{_GMFUNCTION_} :: _source expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _source);

    // param: _mode, type: enum SteamAudioSpatialize

    if (!is_numeric(_mode)) show_error($"{_GMFUNCTION_} :: _mode expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _mode);

    var __return_value__ = __steam_audio_source_set_spatialize(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function steam_audio_source_set_spatial_blend (no wrapper is required)


/**
 * @param {Real} _source
 * @param {Enum.SteamAudioHrtfInterpolation} _mode
 * @returns {Real}
 */
function steam_audio_source_set_hrtf_interpolation(_source, _mode)
{
    var __available__ = __GMSteamAudio_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _source, type: Int32
    if (!is_numeric(_source)) show_error($"{_GMFUNCTION_} :: _source expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _source);

    // param: _mode, type: enum SteamAudioHrtfInterpolation

    if (!is_numeric(_mode)) show_error($"{_GMFUNCTION_} :: _mode expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _mode);

    var __return_value__ = __steam_audio_source_set_hrtf_interpolation(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _source
 * @param {Enum.SteamAudioDistanceModel} _model
 * @param {Real} _min_distance
 * @param {Real} _max_distance
 * @returns {Real}
 */
function steam_audio_source_set_distance_model(_source, _model, _min_distance, _max_distance)
{
    var __available__ = __GMSteamAudio_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _source, type: Int32
    if (!is_numeric(_source)) show_error($"{_GMFUNCTION_} :: _source expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _source);

    // param: _model, type: enum SteamAudioDistanceModel

    if (!is_numeric(_model)) show_error($"{_GMFUNCTION_} :: _model expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _model);

    // param: _min_distance, type: Float64
    if (!is_numeric(_min_distance)) show_error($"{_GMFUNCTION_} :: _min_distance expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _min_distance);

    // param: _max_distance, type: Float64
    if (!is_numeric(_max_distance)) show_error($"{_GMFUNCTION_} :: _max_distance expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _max_distance);

    var __return_value__ = __steam_audio_source_set_distance_model(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function steam_audio_source_set_air_absorption (no wrapper is required)


// Skipping function steam_audio_source_set_air_absorption_coefficients (no wrapper is required)


// Skipping function steam_audio_source_set_directivity (no wrapper is required)


/**
 * @param {Real} _source
 * @returns {Struct.SteamAudioSourceInfo}
 */
function steam_audio_source_get_info(_source)
{
    var __available__ = __GMSteamAudio_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __steam_audio_source_get_info(_source, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __SteamAudioSourceInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

/// @ignore
function __GMSteamAudio_get_decoders()
{
    static __decoders__ = [
        __SteamAudioSettings_decode,
        __SteamAudioStats_decode,
        __SteamAudioSourceInfo_decode
    ];
    return __decoders__;
}
/// @ignore
function __GMSteamAudio_get_dispatcher()
{
    static __dispatcher__ = new __GMNativeFunctionDispatcher(__GMSteamAudio_invocation_handler, __GMSteamAudio_get_decoders());
    return __dispatcher__;
}
/// @ignore
function __GMSteamAudio_is_available()
{
    static __available__ = extension_exists("GMSteamAudio");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export SteamAudioError, SteamAudioSpatialize, SteamAudioHrtfInterpolation, SteamAudioDistanceModel, SteamAudioSourceState, SteamAudioPcmFormat, SteamAudioSettings, SteamAudioStats, SteamAudioSourceInfo, steam_audio_init, steam_audio_get_stats, steam_audio_sound_load_async, steam_audio_sound_decode, steam_audio_sound_from_pcm, steam_audio_source_set_end_callback, steam_audio_source_set_spatialize, steam_audio_source_set_hrtf_interpolation, steam_audio_source_set_distance_model, steam_audio_source_get_info
