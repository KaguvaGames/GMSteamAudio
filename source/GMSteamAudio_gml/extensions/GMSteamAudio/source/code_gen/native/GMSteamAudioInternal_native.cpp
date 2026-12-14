// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMSteamAudioInternal_native.h"
#include "GMSteamAudioInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static gm::runtime::DispatchQueue __dispatch_queue;

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMSteamAudio_invocation_handler(char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferWriter __bw{ __ret_buffer, static_cast<size_t>(__ret_buffer_length) };
    return __dispatch_queue.fetch(__bw);
}

static std::queue<gm::wire::GMBuffer> __buffer_queue;

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMSteamAudio_queue_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::wire::GMBuffer __buff{__arg_buffer, static_cast<uint64_t>(__arg_buffer_length)};
    __buffer_queue.push(__buff);

    return 1.0;
}

GMEXPORT double __EXT_NATIVE__steam_audio_init(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: settings, type: optional<struct SteamAudioSettings>
    std::optional<gm_structs::SteamAudioSettings> settings = gm::wire::codec::readOptional<gm_structs::SteamAudioSettings>(__br);

    auto&& __result = steam_audio_init(settings);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum SteamAudioError
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__steam_audio_shutdown()
{
    steam_audio_shutdown();
    return 0;
}

GMEXPORT double __EXT_NATIVE__steam_audio_is_initialized()
{
    auto&& __result = steam_audio_is_initialized();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__steam_audio_last_error()
{
    static std::string __result;
    __result = steam_audio_last_error();
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__steam_audio_get_version()
{
    static std::string __result;
    __result = steam_audio_get_version();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__steam_audio_get_stats(char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = steam_audio_get_stats();
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct SteamAudioStats
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__steam_audio_set_master_volume(double volume)
{
    auto&& __result = steam_audio_set_master_volume(static_cast<double>(volume));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_get_master_volume()
{
    auto&& __result = steam_audio_get_master_volume();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_set_paused(double paused)
{
    auto&& __result = steam_audio_set_paused(static_cast<bool>(paused));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_set_units(double meters_per_unit)
{
    auto&& __result = steam_audio_set_units(static_cast<double>(meters_per_unit));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_set_left_handed(double left_handed)
{
    auto&& __result = steam_audio_set_left_handed(static_cast<bool>(left_handed));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_device_count()
{
    auto&& __result = steam_audio_device_count();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__steam_audio_device_name(double index)
{
    static std::string __result;
    __result = steam_audio_device_name(static_cast<std::int32_t>(index));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__steam_audio_device_set(double index)
{
    auto&& __result = steam_audio_device_set(static_cast<std::int32_t>(index));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_listener_set_position(double x, double y, double z)
{
    auto&& __result = steam_audio_listener_set_position(static_cast<double>(x), static_cast<double>(y), static_cast<double>(z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_listener_set_orientation(double forward_x, double forward_y, double forward_z, double up_x, double up_y, double up_z)
{
    auto&& __result = steam_audio_listener_set_orientation(static_cast<double>(forward_x), static_cast<double>(forward_y), static_cast<double>(forward_z), static_cast<double>(up_x), static_cast<double>(up_y), static_cast<double>(up_z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_hrtf_load_sofa(char* path, double volume, double normalize)
{
    auto&& __result = steam_audio_hrtf_load_sofa(path, static_cast<double>(volume), static_cast<bool>(normalize));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_hrtf_set(double hrtf)
{
    auto&& __result = steam_audio_hrtf_set(static_cast<std::int32_t>(hrtf));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_hrtf_get()
{
    auto&& __result = steam_audio_hrtf_get();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_hrtf_destroy(double hrtf)
{
    auto&& __result = steam_audio_hrtf_destroy(static_cast<std::int32_t>(hrtf));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_sound_load(char* path)
{
    auto&& __result = steam_audio_sound_load(path);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_sound_load_async(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: path, type: String
    std::string_view path = gm::wire::codec::readValue<std::string_view>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = steam_audio_sound_load_async(path, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_sound_decode(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: data, type: Buffer
    gm::wire::GMBuffer data = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = steam_audio_sound_decode(data, offset, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_sound_from_pcm(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: data, type: Buffer
    gm::wire::GMBuffer data = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: frames, type: Int32
    std::int32_t frames = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: channels, type: Int32
    std::int32_t channels = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: sample_rate, type: Int32
    std::int32_t sample_rate = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: format, type: enum SteamAudioPcmFormat
    gm_enums::SteamAudioPcmFormat format = gm::wire::codec::readValue<gm_enums::SteamAudioPcmFormat>(__br);

    auto&& __result = steam_audio_sound_from_pcm(data, offset, frames, channels, sample_rate, format);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_sound_destroy(double sound)
{
    auto&& __result = steam_audio_sound_destroy(static_cast<std::int32_t>(sound));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_sound_get_length(double sound)
{
    auto&& __result = steam_audio_sound_get_length(static_cast<std::int32_t>(sound));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_sound_get_channels(double sound)
{
    auto&& __result = steam_audio_sound_get_channels(static_cast<std::int32_t>(sound));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_source_create(double sound)
{
    auto&& __result = steam_audio_source_create(static_cast<std::int32_t>(sound));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_source_destroy(double source)
{
    auto&& __result = steam_audio_source_destroy(static_cast<std::int32_t>(source));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_play_at(double sound, double x, double y, double z, double volume)
{
    auto&& __result = steam_audio_play_at(static_cast<std::int32_t>(sound), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z), static_cast<double>(volume));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_source_set_sound(double source, double sound)
{
    auto&& __result = steam_audio_source_set_sound(static_cast<std::int32_t>(source), static_cast<std::int32_t>(sound));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_source_play(double source)
{
    auto&& __result = steam_audio_source_play(static_cast<std::int32_t>(source));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_source_pause(double source)
{
    auto&& __result = steam_audio_source_pause(static_cast<std::int32_t>(source));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_source_stop(double source)
{
    auto&& __result = steam_audio_source_stop(static_cast<std::int32_t>(source));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_source_get_state(double source)
{
    auto&& __result = steam_audio_source_get_state(static_cast<std::int32_t>(source));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_source_set_end_callback(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: source, type: Int32
    std::int32_t source = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = steam_audio_source_set_end_callback(source, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_source_set_position(double source, double x, double y, double z)
{
    auto&& __result = steam_audio_source_set_position(static_cast<std::int32_t>(source), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_source_set_orientation(double source, double forward_x, double forward_y, double forward_z, double up_x, double up_y, double up_z)
{
    auto&& __result = steam_audio_source_set_orientation(static_cast<std::int32_t>(source), static_cast<double>(forward_x), static_cast<double>(forward_y), static_cast<double>(forward_z), static_cast<double>(up_x), static_cast<double>(up_y), static_cast<double>(up_z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_source_set_volume(double source, double volume)
{
    auto&& __result = steam_audio_source_set_volume(static_cast<std::int32_t>(source), static_cast<double>(volume));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_source_set_pitch(double source, double pitch)
{
    auto&& __result = steam_audio_source_set_pitch(static_cast<std::int32_t>(source), static_cast<double>(pitch));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_source_set_loop(double source, double loop)
{
    auto&& __result = steam_audio_source_set_loop(static_cast<std::int32_t>(source), static_cast<bool>(loop));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_source_set_time(double source, double seconds)
{
    auto&& __result = steam_audio_source_set_time(static_cast<std::int32_t>(source), static_cast<double>(seconds));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_source_get_time(double source)
{
    auto&& __result = steam_audio_source_get_time(static_cast<std::int32_t>(source));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_source_set_spatialize(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: source, type: Int32
    std::int32_t source = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: mode, type: enum SteamAudioSpatialize
    gm_enums::SteamAudioSpatialize mode = gm::wire::codec::readValue<gm_enums::SteamAudioSpatialize>(__br);

    auto&& __result = steam_audio_source_set_spatialize(source, mode);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_source_set_spatial_blend(double source, double blend)
{
    auto&& __result = steam_audio_source_set_spatial_blend(static_cast<std::int32_t>(source), static_cast<double>(blend));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_source_set_hrtf_interpolation(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: source, type: Int32
    std::int32_t source = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: mode, type: enum SteamAudioHrtfInterpolation
    gm_enums::SteamAudioHrtfInterpolation mode = gm::wire::codec::readValue<gm_enums::SteamAudioHrtfInterpolation>(__br);

    auto&& __result = steam_audio_source_set_hrtf_interpolation(source, mode);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_source_set_distance_model(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: source, type: Int32
    std::int32_t source = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: model, type: enum SteamAudioDistanceModel
    gm_enums::SteamAudioDistanceModel model = gm::wire::codec::readValue<gm_enums::SteamAudioDistanceModel>(__br);

    // field: min_distance, type: Float64
    double min_distance = gm::wire::codec::readValue<double>(__br);

    // field: max_distance, type: Float64
    double max_distance = gm::wire::codec::readValue<double>(__br);

    auto&& __result = steam_audio_source_set_distance_model(source, model, min_distance, max_distance);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_source_set_air_absorption(double source, double enabled)
{
    auto&& __result = steam_audio_source_set_air_absorption(static_cast<std::int32_t>(source), static_cast<bool>(enabled));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_source_set_air_absorption_coefficients(double source, double low, double mid, double high)
{
    auto&& __result = steam_audio_source_set_air_absorption_coefficients(static_cast<std::int32_t>(source), static_cast<double>(low), static_cast<double>(mid), static_cast<double>(high));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_source_set_directivity(double source, double dipole_weight, double dipole_power)
{
    auto&& __result = steam_audio_source_set_directivity(static_cast<std::int32_t>(source), static_cast<double>(dipole_weight), static_cast<double>(dipole_power));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_source_get_info(double source, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = steam_audio_source_get_info(static_cast<std::int32_t>(source));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct SteamAudioSourceInfo>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

