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

GMEXPORT char* __EXT_NATIVE____steam_audio_last_error()
{
    static std::string __result;
    __result = __steam_audio_last_error();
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

GMEXPORT double __EXT_NATIVE__steam_audio_render(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: data, type: Buffer
    gm::wire::GMBuffer data = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: frames, type: Int32
    std::int32_t frames = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = steam_audio_render(data, offset, frames);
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

GMEXPORT double __EXT_NATIVE__steam_audio_material_create(double absorption_low, double absorption_mid, double absorption_high, double scattering, double transmission_low, double transmission_mid, double transmission_high)
{
    auto&& __result = steam_audio_material_create(static_cast<double>(absorption_low), static_cast<double>(absorption_mid), static_cast<double>(absorption_high), static_cast<double>(scattering), static_cast<double>(transmission_low), static_cast<double>(transmission_mid), static_cast<double>(transmission_high));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_material_set(double material, double absorption_low, double absorption_mid, double absorption_high, double scattering, double transmission_low, double transmission_mid, double transmission_high)
{
    auto&& __result = steam_audio_material_set(static_cast<std::int32_t>(material), static_cast<double>(absorption_low), static_cast<double>(absorption_mid), static_cast<double>(absorption_high), static_cast<double>(scattering), static_cast<double>(transmission_low), static_cast<double>(transmission_mid), static_cast<double>(transmission_high));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_material_destroy(double material)
{
    auto&& __result = steam_audio_material_destroy(static_cast<std::int32_t>(material));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_mesh_create_box(double x1, double y1, double z1, double x2, double y2, double z2, double material)
{
    auto&& __result = steam_audio_mesh_create_box(static_cast<double>(x1), static_cast<double>(y1), static_cast<double>(z1), static_cast<double>(x2), static_cast<double>(y2), static_cast<double>(z2), static_cast<std::int32_t>(material));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_mesh_create_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: data, type: Buffer
    gm::wire::GMBuffer data = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: vertex_count, type: Int32
    std::int32_t vertex_count = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: stride, type: Int32
    std::int32_t stride = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: position_offset, type: Int32
    std::int32_t position_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: material, type: Int32
    std::int32_t material = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = steam_audio_mesh_create_buffer(data, offset, vertex_count, stride, position_offset, material);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_mesh_create_instance(double mesh)
{
    auto&& __result = steam_audio_mesh_create_instance(static_cast<std::int32_t>(mesh));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_mesh_set_transform(double mesh, double x, double y, double z, double xrotation, double yrotation, double zrotation, double xscale, double yscale, double zscale)
{
    auto&& __result = steam_audio_mesh_set_transform(static_cast<std::int32_t>(mesh), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z), static_cast<double>(xrotation), static_cast<double>(yrotation), static_cast<double>(zrotation), static_cast<double>(xscale), static_cast<double>(yscale), static_cast<double>(zscale));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_mesh_set_material(double mesh, double material)
{
    auto&& __result = steam_audio_mesh_set_material(static_cast<std::int32_t>(mesh), static_cast<std::int32_t>(material));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_mesh_set_enabled(double mesh, double enabled)
{
    auto&& __result = steam_audio_mesh_set_enabled(static_cast<std::int32_t>(mesh), static_cast<bool>(enabled));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_mesh_destroy(double mesh)
{
    auto&& __result = steam_audio_mesh_destroy(static_cast<std::int32_t>(mesh));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_scene_clear()
{
    auto&& __result = steam_audio_scene_clear();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_scene_is_ready()
{
    auto&& __result = steam_audio_scene_is_ready();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_source_set_occlusion(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: source, type: Int32
    std::int32_t source = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: mode, type: enum SteamAudioOcclusion
    gm_enums::SteamAudioOcclusion mode = gm::wire::codec::readValue<gm_enums::SteamAudioOcclusion>(__br);

    // field: radius, type: Float64
    double radius = gm::wire::codec::readValue<double>(__br);

    // field: samples, type: Int32
    std::int32_t samples = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = steam_audio_source_set_occlusion(source, mode, radius, samples);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_source_set_transmission(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: source, type: Int32
    std::int32_t source = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: mode, type: enum SteamAudioTransmission
    gm_enums::SteamAudioTransmission mode = gm::wire::codec::readValue<gm_enums::SteamAudioTransmission>(__br);

    // field: max_walls, type: Int32
    std::int32_t max_walls = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = steam_audio_source_set_transmission(source, mode, max_walls);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_reflections_start(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: settings, type: optional<struct SteamAudioReflectionSettings>
    std::optional<gm_structs::SteamAudioReflectionSettings> settings = gm::wire::codec::readOptional<gm_structs::SteamAudioReflectionSettings>(__br);

    auto&& __result = steam_audio_reflections_start(settings);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_reflections_stop()
{
    auto&& __result = steam_audio_reflections_stop();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_reflections_set_volume(double volume)
{
    auto&& __result = steam_audio_reflections_set_volume(static_cast<double>(volume));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_reverb_set_mode(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: mode, type: enum SteamAudioReflections
    gm_enums::SteamAudioReflections mode = gm::wire::codec::readValue<gm_enums::SteamAudioReflections>(__br);

    auto&& __result = steam_audio_reverb_set_mode(mode);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_reverb_get_info(char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = steam_audio_reverb_get_info();
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct SteamAudioReverbInfo>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__steam_audio_source_set_reverb(double source, double level)
{
    auto&& __result = steam_audio_source_set_reverb(static_cast<std::int32_t>(source), static_cast<double>(level));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_source_set_reflections(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: source, type: Int32
    std::int32_t source = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: mode, type: enum SteamAudioReflections
    gm_enums::SteamAudioReflections mode = gm::wire::codec::readValue<gm_enums::SteamAudioReflections>(__br);

    // field: level, type: Float64
    double level = gm::wire::codec::readValue<double>(__br);

    auto&& __result = steam_audio_source_set_reflections(source, mode, level);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_source_set_pathing(double source, double enabled, double level)
{
    auto&& __result = steam_audio_source_set_pathing(static_cast<std::int32_t>(source), static_cast<bool>(enabled), static_cast<double>(level));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_probes_create()
{
    auto&& __result = steam_audio_probes_create();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_probes_add(double probes, double x, double y, double z, double radius)
{
    auto&& __result = steam_audio_probes_add(static_cast<std::int32_t>(probes), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z), static_cast<double>(radius));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_probes_add_floor(double probes, double x1, double y1, double z1, double x2, double y2, double z2, double spacing, double height, double up_x, double up_y, double up_z)
{
    auto&& __result = steam_audio_probes_add_floor(static_cast<std::int32_t>(probes), static_cast<double>(x1), static_cast<double>(y1), static_cast<double>(z1), static_cast<double>(x2), static_cast<double>(y2), static_cast<double>(z2), static_cast<double>(spacing), static_cast<double>(height), static_cast<double>(up_x), static_cast<double>(up_y), static_cast<double>(up_z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_probes_add_source_point(double probes, double x, double y, double z, double radius)
{
    auto&& __result = steam_audio_probes_add_source_point(static_cast<std::int32_t>(probes), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z), static_cast<double>(radius));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_probes_get_count(double probes)
{
    auto&& __result = steam_audio_probes_get_count(static_cast<std::int32_t>(probes));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_probes_get_position(double probes, double index, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = steam_audio_probes_get_position(static_cast<std::int32_t>(probes), static_cast<std::int32_t>(index));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct SteamAudioPosition>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__steam_audio_probes_bake(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: probes, type: Int32
    std::int32_t probes = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: settings, type: optional<struct SteamAudioBakeSettings>
    std::optional<gm_structs::SteamAudioBakeSettings> settings = gm::wire::codec::readOptional<gm_structs::SteamAudioBakeSettings>(__br);

    // field: on_progress, type: optional<Function>
    std::optional<gm::wire::GMFunction> on_progress = std::nullopt;
    if (gm::wire::codec::readValue<bool>(__br))
    {
        on_progress = gm::wire::codec::readFunction(__br, &__dispatch_queue);
    }

    // field: on_done, type: Function
    gm::wire::GMFunction on_done = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = steam_audio_probes_bake(probes, settings, on_progress, on_done);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_bake_cancel()
{
    auto&& __result = steam_audio_bake_cancel();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_probes_use(double probes, double enabled)
{
    auto&& __result = steam_audio_probes_use(static_cast<std::int32_t>(probes), static_cast<bool>(enabled));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_probes_save(double probes, char* path)
{
    auto&& __result = steam_audio_probes_save(static_cast<std::int32_t>(probes), path);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_probes_load(char* path)
{
    auto&& __result = steam_audio_probes_load(path);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_probes_load_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: data, type: Buffer
    gm::wire::GMBuffer data = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = steam_audio_probes_load_buffer(data, offset, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__steam_audio_probes_destroy(double probes)
{
    auto&& __result = steam_audio_probes_destroy(static_cast<std::int32_t>(probes));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____steam_audio_check_library()
{
    auto&& __result = __steam_audio_check_library();
    return static_cast<double>(__result);
}

