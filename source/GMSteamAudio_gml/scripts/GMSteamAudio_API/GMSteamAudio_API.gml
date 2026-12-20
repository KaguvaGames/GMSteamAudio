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
    Busy = -10,
    LibraryMissing = -11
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

enum SteamAudioMaterial
{
    Generic = 0,
    Brick = 1,
    Concrete = 2,
    Ceramic = 3,
    Gravel = 4,
    Carpet = 5,
    Glass = 6,
    Plaster = 7,
    Wood = 8,
    Metal = 9,
    Stone = 10,
    Curtain = 11
}

enum SteamAudioOcclusion
{
    Off = 0,
    Ray = 1,
    Volumetric = 2
}

enum SteamAudioTransmission
{
    Off = 0,
    Simple = 1,
    Full = 2
}

enum SteamAudioReflectionType
{
    Auto = 0,
    Parametric = 1,
    Hybrid = 2,
    Convolution = 3
}

enum SteamAudioQuality
{
    Low = 0,
    Medium = 1,
    High = 2
}

enum SteamAudioReflections
{
    Off = 0,
    Realtime = 1,
    Baked = 2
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
    self.offline = undefined;

}

/**
 * @returns {Struct.SteamAudioReflectionSettings}
 */
function SteamAudioReflectionSettings() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2413160559;

    self.kind = undefined;
    self.quality = undefined;
    self.rays = undefined;
    self.bounces = undefined;
    self.duration = undefined;
    self.order = undefined;
    self.rate = undefined;
    self.threads = undefined;
    self.max_sources = undefined;

}

/**
 * @returns {Struct.SteamAudioBakeSettings}
 */
function SteamAudioBakeSettings() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3422563007;

    self.reverb = undefined;
    self.pathing = undefined;
    self.rays = undefined;
    self.bounces = undefined;
    self.duration = undefined;
    self.order = undefined;
    self.threads = undefined;
    self.sight_range = undefined;
    self.path_range = undefined;

}

/**
 * @returns {Struct.SteamAudioReverbInfo}
 */
function SteamAudioReverbInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 80084859;

    self.kind = undefined;
    self.time_low = undefined;
    self.time_mid = undefined;
    self.time_high = undefined;
    self.runs = undefined;

}

/**
 * @returns {Struct.SteamAudioPosition}
 */
function SteamAudioPosition() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 501431100;

    self.x = undefined;
    self.y = undefined;
    self.z = undefined;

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
    self.simulation_ms = undefined;
    self.reflections_ms = undefined;
    self.reflections_rate = undefined;
    self.meshes = undefined;
    self.triangles = undefined;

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
    self.occlusion = undefined;
    self.transmission_low = undefined;
    self.transmission_mid = undefined;
    self.transmission_high = undefined;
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

        // field: offline, type: optional<Bool>
        if (is_undefined(self.offline))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.offline)) show_error($"{_where} :: self.offline expected bool", true);
            buffer_write(_buffer, buffer_bool, self.offline);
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

        // field: offline, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.offline = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.offline = undefined;
        }

    }

    return _inst;
}

/**
 * @func __SteamAudioReflectionSettings_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.SteamAudioReflectionSettings} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __SteamAudioReflectionSettings_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: kind, type: optional<enum SteamAudioReflectionType>
        if (is_undefined(self.kind))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);

            if (!is_numeric(self.kind)) show_error($"{_where} :: self.kind expected number", true);
            buffer_write(_buffer, buffer_s32, self.kind);
        }

        // field: quality, type: optional<enum SteamAudioQuality>
        if (is_undefined(self.quality))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);

            if (!is_numeric(self.quality)) show_error($"{_where} :: self.quality expected number", true);
            buffer_write(_buffer, buffer_s32, self.quality);
        }

        // field: rays, type: optional<Int32>
        if (is_undefined(self.rays))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.rays)) show_error($"{_where} :: self.rays expected number", true);
            buffer_write(_buffer, buffer_s32, self.rays);
        }

        // field: bounces, type: optional<Int32>
        if (is_undefined(self.bounces))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.bounces)) show_error($"{_where} :: self.bounces expected number", true);
            buffer_write(_buffer, buffer_s32, self.bounces);
        }

        // field: duration, type: optional<Float64>
        if (is_undefined(self.duration))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.duration)) show_error($"{_where} :: self.duration expected number", true);
            buffer_write(_buffer, buffer_f64, self.duration);
        }

        // field: order, type: optional<Int32>
        if (is_undefined(self.order))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.order)) show_error($"{_where} :: self.order expected number", true);
            buffer_write(_buffer, buffer_s32, self.order);
        }

        // field: rate, type: optional<Float64>
        if (is_undefined(self.rate))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.rate)) show_error($"{_where} :: self.rate expected number", true);
            buffer_write(_buffer, buffer_f64, self.rate);
        }

        // field: threads, type: optional<Int32>
        if (is_undefined(self.threads))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.threads)) show_error($"{_where} :: self.threads expected number", true);
            buffer_write(_buffer, buffer_s32, self.threads);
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
 * @func __SteamAudioReflectionSettings_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.SteamAudioReflectionSettings}
 * @ignore
 */
function __SteamAudioReflectionSettings_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new SteamAudioReflectionSettings();
    with (_inst)
    {
        // field: kind, type: optional<enum SteamAudioReflectionType>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.kind = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.kind = undefined;
        }

        // field: quality, type: optional<enum SteamAudioQuality>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.quality = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.quality = undefined;
        }

        // field: rays, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.rays = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.rays = undefined;
        }

        // field: bounces, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.bounces = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.bounces = undefined;
        }

        // field: duration, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.duration = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.duration = undefined;
        }

        // field: order, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.order = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.order = undefined;
        }

        // field: rate, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.rate = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.rate = undefined;
        }

        // field: threads, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.threads = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.threads = undefined;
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
 * @func __SteamAudioBakeSettings_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.SteamAudioBakeSettings} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __SteamAudioBakeSettings_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: reverb, type: optional<Bool>
        if (is_undefined(self.reverb))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.reverb)) show_error($"{_where} :: self.reverb expected bool", true);
            buffer_write(_buffer, buffer_bool, self.reverb);
        }

        // field: pathing, type: optional<Bool>
        if (is_undefined(self.pathing))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.pathing)) show_error($"{_where} :: self.pathing expected bool", true);
            buffer_write(_buffer, buffer_bool, self.pathing);
        }

        // field: rays, type: optional<Int32>
        if (is_undefined(self.rays))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.rays)) show_error($"{_where} :: self.rays expected number", true);
            buffer_write(_buffer, buffer_s32, self.rays);
        }

        // field: bounces, type: optional<Int32>
        if (is_undefined(self.bounces))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.bounces)) show_error($"{_where} :: self.bounces expected number", true);
            buffer_write(_buffer, buffer_s32, self.bounces);
        }

        // field: duration, type: optional<Float64>
        if (is_undefined(self.duration))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.duration)) show_error($"{_where} :: self.duration expected number", true);
            buffer_write(_buffer, buffer_f64, self.duration);
        }

        // field: order, type: optional<Int32>
        if (is_undefined(self.order))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.order)) show_error($"{_where} :: self.order expected number", true);
            buffer_write(_buffer, buffer_s32, self.order);
        }

        // field: threads, type: optional<Int32>
        if (is_undefined(self.threads))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.threads)) show_error($"{_where} :: self.threads expected number", true);
            buffer_write(_buffer, buffer_s32, self.threads);
        }

        // field: sight_range, type: optional<Float64>
        if (is_undefined(self.sight_range))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.sight_range)) show_error($"{_where} :: self.sight_range expected number", true);
            buffer_write(_buffer, buffer_f64, self.sight_range);
        }

        // field: path_range, type: optional<Float64>
        if (is_undefined(self.path_range))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.path_range)) show_error($"{_where} :: self.path_range expected number", true);
            buffer_write(_buffer, buffer_f64, self.path_range);
        }

    }
}

/**
 * @func __SteamAudioBakeSettings_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.SteamAudioBakeSettings}
 * @ignore
 */
function __SteamAudioBakeSettings_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new SteamAudioBakeSettings();
    with (_inst)
    {
        // field: reverb, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.reverb = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.reverb = undefined;
        }

        // field: pathing, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.pathing = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.pathing = undefined;
        }

        // field: rays, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.rays = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.rays = undefined;
        }

        // field: bounces, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.bounces = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.bounces = undefined;
        }

        // field: duration, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.duration = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.duration = undefined;
        }

        // field: order, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.order = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.order = undefined;
        }

        // field: threads, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.threads = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.threads = undefined;
        }

        // field: sight_range, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.sight_range = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.sight_range = undefined;
        }

        // field: path_range, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.path_range = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.path_range = undefined;
        }

    }

    return _inst;
}

/**
 * @func __SteamAudioReverbInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.SteamAudioReverbInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __SteamAudioReverbInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: kind, type: enum SteamAudioReflectionType

        if (!is_numeric(self.kind)) show_error($"{_where} :: self.kind expected number", true);
        buffer_write(_buffer, buffer_s32, self.kind);

        // field: time_low, type: Float64
        if (!is_numeric(self.time_low)) show_error($"{_where} :: self.time_low expected number", true);
        buffer_write(_buffer, buffer_f64, self.time_low);

        // field: time_mid, type: Float64
        if (!is_numeric(self.time_mid)) show_error($"{_where} :: self.time_mid expected number", true);
        buffer_write(_buffer, buffer_f64, self.time_mid);

        // field: time_high, type: Float64
        if (!is_numeric(self.time_high)) show_error($"{_where} :: self.time_high expected number", true);
        buffer_write(_buffer, buffer_f64, self.time_high);

        // field: runs, type: Int32
        if (!is_numeric(self.runs)) show_error($"{_where} :: self.runs expected number", true);
        buffer_write(_buffer, buffer_s32, self.runs);

    }
}

/**
 * @func __SteamAudioReverbInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.SteamAudioReverbInfo}
 * @ignore
 */
function __SteamAudioReverbInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new SteamAudioReverbInfo();
    with (_inst)
    {
        // field: kind, type: enum SteamAudioReflectionType
        self.kind = buffer_read(_buffer, buffer_s32);

        // field: time_low, type: Float64
        self.time_low = buffer_read(_buffer, buffer_f64);

        // field: time_mid, type: Float64
        self.time_mid = buffer_read(_buffer, buffer_f64);

        // field: time_high, type: Float64
        self.time_high = buffer_read(_buffer, buffer_f64);

        // field: runs, type: Int32
        self.runs = buffer_read(_buffer, buffer_s32);

    }

    return _inst;
}

/**
 * @func __SteamAudioPosition_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.SteamAudioPosition} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __SteamAudioPosition_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: x, type: Float64
        if (!is_numeric(self.x)) show_error($"{_where} :: self.x expected number", true);
        buffer_write(_buffer, buffer_f64, self.x);

        // field: y, type: Float64
        if (!is_numeric(self.y)) show_error($"{_where} :: self.y expected number", true);
        buffer_write(_buffer, buffer_f64, self.y);

        // field: z, type: Float64
        if (!is_numeric(self.z)) show_error($"{_where} :: self.z expected number", true);
        buffer_write(_buffer, buffer_f64, self.z);

    }
}

/**
 * @func __SteamAudioPosition_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.SteamAudioPosition}
 * @ignore
 */
function __SteamAudioPosition_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new SteamAudioPosition();
    with (_inst)
    {
        // field: x, type: Float64
        self.x = buffer_read(_buffer, buffer_f64);

        // field: y, type: Float64
        self.y = buffer_read(_buffer, buffer_f64);

        // field: z, type: Float64
        self.z = buffer_read(_buffer, buffer_f64);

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

        // field: simulation_ms, type: Float64
        if (!is_numeric(self.simulation_ms)) show_error($"{_where} :: self.simulation_ms expected number", true);
        buffer_write(_buffer, buffer_f64, self.simulation_ms);

        // field: reflections_ms, type: Float64
        if (!is_numeric(self.reflections_ms)) show_error($"{_where} :: self.reflections_ms expected number", true);
        buffer_write(_buffer, buffer_f64, self.reflections_ms);

        // field: reflections_rate, type: Float64
        if (!is_numeric(self.reflections_rate)) show_error($"{_where} :: self.reflections_rate expected number", true);
        buffer_write(_buffer, buffer_f64, self.reflections_rate);

        // field: meshes, type: Int32
        if (!is_numeric(self.meshes)) show_error($"{_where} :: self.meshes expected number", true);
        buffer_write(_buffer, buffer_s32, self.meshes);

        // field: triangles, type: Int32
        if (!is_numeric(self.triangles)) show_error($"{_where} :: self.triangles expected number", true);
        buffer_write(_buffer, buffer_s32, self.triangles);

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

        // field: simulation_ms, type: Float64
        self.simulation_ms = buffer_read(_buffer, buffer_f64);

        // field: reflections_ms, type: Float64
        self.reflections_ms = buffer_read(_buffer, buffer_f64);

        // field: reflections_rate, type: Float64
        self.reflections_rate = buffer_read(_buffer, buffer_f64);

        // field: meshes, type: Int32
        self.meshes = buffer_read(_buffer, buffer_s32);

        // field: triangles, type: Int32
        self.triangles = buffer_read(_buffer, buffer_s32);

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

        // field: occlusion, type: Float64
        if (!is_numeric(self.occlusion)) show_error($"{_where} :: self.occlusion expected number", true);
        buffer_write(_buffer, buffer_f64, self.occlusion);

        // field: transmission_low, type: Float64
        if (!is_numeric(self.transmission_low)) show_error($"{_where} :: self.transmission_low expected number", true);
        buffer_write(_buffer, buffer_f64, self.transmission_low);

        // field: transmission_mid, type: Float64
        if (!is_numeric(self.transmission_mid)) show_error($"{_where} :: self.transmission_mid expected number", true);
        buffer_write(_buffer, buffer_f64, self.transmission_mid);

        // field: transmission_high, type: Float64
        if (!is_numeric(self.transmission_high)) show_error($"{_where} :: self.transmission_high expected number", true);
        buffer_write(_buffer, buffer_f64, self.transmission_high);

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

        // field: occlusion, type: Float64
        self.occlusion = buffer_read(_buffer, buffer_f64);

        // field: transmission_low, type: Float64
        self.transmission_low = buffer_read(_buffer, buffer_f64);

        // field: transmission_mid, type: Float64
        self.transmission_mid = buffer_read(_buffer, buffer_f64);

        // field: transmission_high, type: Float64
        self.transmission_high = buffer_read(_buffer, buffer_f64);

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
    if (!__available__) return extension_exists("GMSteamAudio") ? SteamAudioError.LibraryMissing : undefined;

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


// Skipping function __steam_audio_last_error (no wrapper is required)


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


/**
 * @param {Id.Buffer} _data
 * @param {Real} _offset
 * @param {Real} _frames
 * @returns {Real}
 */
function steam_audio_render(_data, _offset, _frames)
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

    var __return_value__ = __steam_audio_render(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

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

// Skipping function steam_audio_material_create (no wrapper is required)


// Skipping function steam_audio_material_set (no wrapper is required)


// Skipping function steam_audio_material_destroy (no wrapper is required)


// Skipping function steam_audio_mesh_create_box (no wrapper is required)


/**
 * @param {Id.Buffer} _data
 * @param {Real} _offset
 * @param {Real} _vertex_count
 * @param {Real} _stride
 * @param {Real} _position_offset
 * @param {Real} _material
 * @returns {Real}
 */
function steam_audio_mesh_create_buffer(_data, _offset, _vertex_count, _stride, _position_offset, _material)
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

    // param: _vertex_count, type: Int32
    if (!is_numeric(_vertex_count)) show_error($"{_GMFUNCTION_} :: _vertex_count expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _vertex_count);

    // param: _stride, type: Int32
    if (!is_numeric(_stride)) show_error($"{_GMFUNCTION_} :: _stride expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _stride);

    // param: _position_offset, type: Int32
    if (!is_numeric(_position_offset)) show_error($"{_GMFUNCTION_} :: _position_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _position_offset);

    // param: _material, type: Int32
    if (!is_numeric(_material)) show_error($"{_GMFUNCTION_} :: _material expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _material);

    var __return_value__ = __steam_audio_mesh_create_buffer(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function steam_audio_mesh_create_instance (no wrapper is required)


// Skipping function steam_audio_mesh_set_transform (no wrapper is required)


// Skipping function steam_audio_mesh_set_material (no wrapper is required)


// Skipping function steam_audio_mesh_set_enabled (no wrapper is required)


// Skipping function steam_audio_mesh_destroy (no wrapper is required)


// Skipping function steam_audio_scene_clear (no wrapper is required)


// Skipping function steam_audio_scene_is_ready (no wrapper is required)


/**
 * @param {Real} _source
 * @param {Enum.SteamAudioOcclusion} _mode
 * @param {Real} _radius
 * @param {Real} _samples
 * @returns {Real}
 */
function steam_audio_source_set_occlusion(_source, _mode, _radius, _samples)
{
    var __available__ = __GMSteamAudio_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _source, type: Int32
    if (!is_numeric(_source)) show_error($"{_GMFUNCTION_} :: _source expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _source);

    // param: _mode, type: enum SteamAudioOcclusion

    if (!is_numeric(_mode)) show_error($"{_GMFUNCTION_} :: _mode expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _mode);

    // param: _radius, type: Float64
    if (!is_numeric(_radius)) show_error($"{_GMFUNCTION_} :: _radius expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _radius);

    // param: _samples, type: Int32
    if (!is_numeric(_samples)) show_error($"{_GMFUNCTION_} :: _samples expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _samples);

    var __return_value__ = __steam_audio_source_set_occlusion(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _source
 * @param {Enum.SteamAudioTransmission} _mode
 * @param {Real} _max_walls
 * @returns {Real}
 */
function steam_audio_source_set_transmission(_source, _mode, _max_walls)
{
    var __available__ = __GMSteamAudio_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _source, type: Int32
    if (!is_numeric(_source)) show_error($"{_GMFUNCTION_} :: _source expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _source);

    // param: _mode, type: enum SteamAudioTransmission

    if (!is_numeric(_mode)) show_error($"{_GMFUNCTION_} :: _mode expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _mode);

    // param: _max_walls, type: Int32
    if (!is_numeric(_max_walls)) show_error($"{_GMFUNCTION_} :: _max_walls expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _max_walls);

    var __return_value__ = __steam_audio_source_set_transmission(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Struct.SteamAudioReflectionSettings} _settings
 * @returns {Real}
 */
function steam_audio_reflections_start(_settings)
{
    var __available__ = __GMSteamAudio_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _settings, type: optional<struct SteamAudioReflectionSettings>
    if (is_undefined(_settings))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_settings.__uid != 2413160559) show_error($"{_GMFUNCTION_} :: _settings expected SteamAudioReflectionSettings", true);
        __SteamAudioReflectionSettings_encode(_settings, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    var __return_value__ = __steam_audio_reflections_start(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function steam_audio_reflections_stop (no wrapper is required)


// Skipping function steam_audio_reflections_set_volume (no wrapper is required)


/**
 * @param {Enum.SteamAudioReflections} _mode
 * @returns {Real}
 */
function steam_audio_reverb_set_mode(_mode)
{
    var __available__ = __GMSteamAudio_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _mode, type: enum SteamAudioReflections

    if (!is_numeric(_mode)) show_error($"{_GMFUNCTION_} :: _mode expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _mode);

    var __return_value__ = __steam_audio_reverb_set_mode(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @returns {Struct.SteamAudioReverbInfo}
 */
function steam_audio_reverb_get_info()
{
    var __available__ = __GMSteamAudio_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __steam_audio_reverb_get_info(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __SteamAudioReverbInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

// Skipping function steam_audio_source_set_reverb (no wrapper is required)


/**
 * @param {Real} _source
 * @param {Enum.SteamAudioReflections} _mode
 * @param {Real} _level
 * @returns {Real}
 */
function steam_audio_source_set_reflections(_source, _mode, _level)
{
    var __available__ = __GMSteamAudio_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _source, type: Int32
    if (!is_numeric(_source)) show_error($"{_GMFUNCTION_} :: _source expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _source);

    // param: _mode, type: enum SteamAudioReflections

    if (!is_numeric(_mode)) show_error($"{_GMFUNCTION_} :: _mode expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _mode);

    // param: _level, type: Float64
    if (!is_numeric(_level)) show_error($"{_GMFUNCTION_} :: _level expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _level);

    var __return_value__ = __steam_audio_source_set_reflections(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function steam_audio_source_set_pathing (no wrapper is required)


// Skipping function steam_audio_probes_create (no wrapper is required)


// Skipping function steam_audio_probes_add (no wrapper is required)


// Skipping function steam_audio_probes_add_floor (no wrapper is required)


// Skipping function steam_audio_probes_add_source_point (no wrapper is required)


// Skipping function steam_audio_probes_get_count (no wrapper is required)


/**
 * @param {Real} _probes
 * @param {Real} _index
 * @returns {Struct.SteamAudioPosition}
 */
function steam_audio_probes_get_position(_probes, _index)
{
    var __available__ = __GMSteamAudio_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __steam_audio_probes_get_position(_probes, _index, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __SteamAudioPosition_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

/**
 * @param {Real} _probes
 * @param {Struct.SteamAudioBakeSettings} _settings
 * @param {Function} _on_progress
 * @param {Function} _on_done
 * @returns {Real}
 */
function steam_audio_probes_bake(_probes, _settings, _on_progress, _on_done)
{
    var __available__ = __GMSteamAudio_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMSteamAudio_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _probes, type: Int32
    if (!is_numeric(_probes)) show_error($"{_GMFUNCTION_} :: _probes expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _probes);

    // param: _settings, type: optional<struct SteamAudioBakeSettings>
    if (is_undefined(_settings))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_settings.__uid != 3422563007) show_error($"{_GMFUNCTION_} :: _settings expected SteamAudioBakeSettings", true);
        __SteamAudioBakeSettings_encode(_settings, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    // param: _on_progress, type: optional<Function>
    if (is_undefined(_on_progress))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (!is_callable(_on_progress)) show_error($"{_GMFUNCTION_} :: _on_progress expected callable type", true);
        var _on_progress_handle = __ext_core_function_register(_on_progress, __dispatcher__);
        buffer_write(__args_buffer__, buffer_u64, _on_progress_handle);
    }

    // param: _on_done, type: Function
    if (!is_callable(_on_done)) show_error($"{_GMFUNCTION_} :: _on_done expected callable type", true);
    var _on_done_handle = __ext_core_function_register(_on_done, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _on_done_handle);

    var __return_value__ = __steam_audio_probes_bake(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function steam_audio_bake_cancel (no wrapper is required)


// Skipping function steam_audio_probes_use (no wrapper is required)


// Skipping function steam_audio_probes_save (no wrapper is required)


// Skipping function steam_audio_probes_load (no wrapper is required)


/**
 * @param {Id.Buffer} _data
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Real}
 */
function steam_audio_probes_load_buffer(_data, _offset, _size)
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

    var __return_value__ = __steam_audio_probes_load_buffer(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function steam_audio_probes_destroy (no wrapper is required)


// Skipping function __steam_audio_check_library (no wrapper is required)


/// @ignore
function __GMSteamAudio_get_decoders()
{
    static __decoders__ = [
        __SteamAudioSettings_decode,
        __SteamAudioReflectionSettings_decode,
        __SteamAudioBakeSettings_decode,
        __SteamAudioReverbInfo_decode,
        __SteamAudioPosition_decode,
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
    static __available__ = extension_exists("GMSteamAudio") && __GMSteamAudio_library_ok();
    return __available__;
}

/// @desc tools/patch_after_extgen.py: false when the library file is missing or was blocked (its functions then return 0)
/// @ignore
function __GMSteamAudio_library_ok()
{
    static __ok__ = (__steam_audio_check_library() == 4801);
    return __ok__;
}
// #####################################################################
// # Exports
// #####################################################################

#export SteamAudioError, SteamAudioSpatialize, SteamAudioHrtfInterpolation, SteamAudioDistanceModel, SteamAudioSourceState, SteamAudioPcmFormat, SteamAudioMaterial, SteamAudioOcclusion, SteamAudioTransmission, SteamAudioReflectionType, SteamAudioQuality, SteamAudioReflections, SteamAudioSettings, SteamAudioReflectionSettings, SteamAudioBakeSettings, SteamAudioReverbInfo, SteamAudioPosition, SteamAudioStats, SteamAudioSourceInfo, steam_audio_init, steam_audio_get_stats, steam_audio_render, steam_audio_sound_load_async, steam_audio_sound_decode, steam_audio_sound_from_pcm, steam_audio_source_set_end_callback, steam_audio_source_set_spatialize, steam_audio_source_set_hrtf_interpolation, steam_audio_source_set_distance_model, steam_audio_source_get_info, steam_audio_mesh_create_buffer, steam_audio_source_set_occlusion, steam_audio_source_set_transmission, steam_audio_reflections_start, steam_audio_reverb_set_mode, steam_audio_reverb_get_info, steam_audio_source_set_reflections, steam_audio_probes_get_position, steam_audio_probes_bake, steam_audio_probes_load_buffer
