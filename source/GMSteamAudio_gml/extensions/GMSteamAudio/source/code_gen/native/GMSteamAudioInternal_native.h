// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class SteamAudioError : std::int32_t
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
    };

    enum class SteamAudioSpatialize : std::int32_t
    {
        Off = 0,
        Panning = 1,
        Binaural = 2
    };

    enum class SteamAudioHrtfInterpolation : std::int32_t
    {
        Nearest = 0,
        Bilinear = 1
    };

    enum class SteamAudioDistanceModel : std::int32_t
    {
        None = 0,
        Default = 1,
        Inverse = 2,
        Linear = 3
    };

    enum class SteamAudioSourceState : std::int32_t
    {
        Stopped = 0,
        Playing = 1,
        Paused = 2
    };

    enum class SteamAudioPcmFormat : std::int32_t
    {
        S16 = 0,
        F32 = 1
    };

    enum class SteamAudioMaterial : std::int32_t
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
    };

    enum class SteamAudioOcclusion : std::int32_t
    {
        Off = 0,
        Ray = 1,
        Volumetric = 2
    };

    enum class SteamAudioTransmission : std::int32_t
    {
        Off = 0,
        Simple = 1,
        Full = 2
    };

    enum class SteamAudioReflectionType : std::int32_t
    {
        Auto = 0,
        Parametric = 1,
        Hybrid = 2,
        Convolution = 3
    };

    enum class SteamAudioQuality : std::int32_t
    {
        Low = 0,
        Medium = 1,
        High = 2
    };

    enum class SteamAudioReflections : std::int32_t
    {
        Off = 0,
        Realtime = 1,
        Baked = 2
    };

}


namespace gm_structs
{
    struct SteamAudioSettings;
    struct SteamAudioReflectionSettings;
    struct SteamAudioBakeSettings;
    struct SteamAudioReverbInfo;
    struct SteamAudioPosition;
    struct SteamAudioStats;
    struct SteamAudioSourceInfo;

    struct SteamAudioSettings
    {
        std::optional<std::int32_t> sample_rate;
        std::optional<std::int32_t> frame_size;
        std::optional<std::int32_t> device;
        std::optional<std::int32_t> max_sources;
        std::optional<bool> offline;
    };

    struct SteamAudioReflectionSettings
    {
        std::optional<gm_enums::SteamAudioReflectionType> kind;
        std::optional<gm_enums::SteamAudioQuality> quality;
        std::optional<std::int32_t> rays;
        std::optional<std::int32_t> bounces;
        std::optional<double> duration;
        std::optional<std::int32_t> order;
        std::optional<double> rate;
        std::optional<std::int32_t> threads;
        std::optional<std::int32_t> max_sources;
    };

    struct SteamAudioBakeSettings
    {
        std::optional<bool> reverb;
        std::optional<bool> pathing;
        std::optional<std::int32_t> rays;
        std::optional<std::int32_t> bounces;
        std::optional<double> duration;
        std::optional<std::int32_t> order;
        std::optional<std::int32_t> threads;
        std::optional<double> sight_range;
        std::optional<double> path_range;
    };

    struct SteamAudioReverbInfo
    {
        gm_enums::SteamAudioReflectionType kind;
        double time_low;
        double time_mid;
        double time_high;
        std::int32_t runs;
    };

    struct SteamAudioPosition
    {
        double x;
        double y;
        double z;
    };

    struct SteamAudioStats
    {
        std::int32_t sample_rate;
        std::int32_t frame_size;
        std::int32_t sources;
        std::int32_t sources_playing;
        std::int32_t sounds;
        double dsp_load;
        std::int32_t underruns;
        double latency_ms;
        double simulation_rate;
        double simulation_ms;
        double reflections_ms;
        double reflections_rate;
        std::int32_t meshes;
        std::int32_t triangles;
    };

    struct SteamAudioSourceInfo
    {
        double distance;
        double distance_attenuation;
        double air_absorption_low;
        double air_absorption_mid;
        double air_absorption_high;
        double directivity;
        double occlusion;
        double transmission_low;
        double transmission_mid;
        double transmission_high;
        double direction_x;
        double direction_y;
        double direction_z;
        double time;
        gm_enums::SteamAudioSourceState state;
    };

}

namespace gm::wire::codec
{
    template<>
    inline void writeValue<gm_structs::SteamAudioSettings>(gm::byteio::IByteWriter& _buf, const gm_structs::SteamAudioSettings& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.sample_rate);
        gm::wire::codec::writeValue(_buf, obj.frame_size);
        gm::wire::codec::writeValue(_buf, obj.device);
        gm::wire::codec::writeValue(_buf, obj.max_sources);
        gm::wire::codec::writeValue(_buf, obj.offline);
    }

    template<>
    inline gm_structs::SteamAudioSettings readValue<gm_structs::SteamAudioSettings>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::SteamAudioSettings obj;
        obj.sample_rate = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.frame_size = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.device = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.max_sources = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.offline = gm::wire::codec::readOptional<bool>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::SteamAudioReflectionSettings>(gm::byteio::IByteWriter& _buf, const gm_structs::SteamAudioReflectionSettings& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.kind);
        gm::wire::codec::writeValue(_buf, obj.quality);
        gm::wire::codec::writeValue(_buf, obj.rays);
        gm::wire::codec::writeValue(_buf, obj.bounces);
        gm::wire::codec::writeValue(_buf, obj.duration);
        gm::wire::codec::writeValue(_buf, obj.order);
        gm::wire::codec::writeValue(_buf, obj.rate);
        gm::wire::codec::writeValue(_buf, obj.threads);
        gm::wire::codec::writeValue(_buf, obj.max_sources);
    }

    template<>
    inline gm_structs::SteamAudioReflectionSettings readValue<gm_structs::SteamAudioReflectionSettings>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::SteamAudioReflectionSettings obj;
        obj.kind = gm::wire::codec::readOptional<gm_enums::SteamAudioReflectionType>(_buf);
        obj.quality = gm::wire::codec::readOptional<gm_enums::SteamAudioQuality>(_buf);
        obj.rays = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.bounces = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.duration = gm::wire::codec::readOptional<double>(_buf);
        obj.order = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.rate = gm::wire::codec::readOptional<double>(_buf);
        obj.threads = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.max_sources = gm::wire::codec::readOptional<std::int32_t>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::SteamAudioBakeSettings>(gm::byteio::IByteWriter& _buf, const gm_structs::SteamAudioBakeSettings& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.reverb);
        gm::wire::codec::writeValue(_buf, obj.pathing);
        gm::wire::codec::writeValue(_buf, obj.rays);
        gm::wire::codec::writeValue(_buf, obj.bounces);
        gm::wire::codec::writeValue(_buf, obj.duration);
        gm::wire::codec::writeValue(_buf, obj.order);
        gm::wire::codec::writeValue(_buf, obj.threads);
        gm::wire::codec::writeValue(_buf, obj.sight_range);
        gm::wire::codec::writeValue(_buf, obj.path_range);
    }

    template<>
    inline gm_structs::SteamAudioBakeSettings readValue<gm_structs::SteamAudioBakeSettings>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::SteamAudioBakeSettings obj;
        obj.reverb = gm::wire::codec::readOptional<bool>(_buf);
        obj.pathing = gm::wire::codec::readOptional<bool>(_buf);
        obj.rays = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.bounces = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.duration = gm::wire::codec::readOptional<double>(_buf);
        obj.order = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.threads = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.sight_range = gm::wire::codec::readOptional<double>(_buf);
        obj.path_range = gm::wire::codec::readOptional<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::SteamAudioReverbInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::SteamAudioReverbInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.kind);
        gm::wire::codec::writeValue(_buf, obj.time_low);
        gm::wire::codec::writeValue(_buf, obj.time_mid);
        gm::wire::codec::writeValue(_buf, obj.time_high);
        gm::wire::codec::writeValue(_buf, obj.runs);
    }

    template<>
    inline gm_structs::SteamAudioReverbInfo readValue<gm_structs::SteamAudioReverbInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::SteamAudioReverbInfo obj;
        obj.kind = gm::wire::codec::readValue<gm_enums::SteamAudioReflectionType>(_buf);
        obj.time_low = gm::wire::codec::readValue<double>(_buf);
        obj.time_mid = gm::wire::codec::readValue<double>(_buf);
        obj.time_high = gm::wire::codec::readValue<double>(_buf);
        obj.runs = gm::wire::codec::readValue<std::int32_t>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::SteamAudioPosition>(gm::byteio::IByteWriter& _buf, const gm_structs::SteamAudioPosition& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.x);
        gm::wire::codec::writeValue(_buf, obj.y);
        gm::wire::codec::writeValue(_buf, obj.z);
    }

    template<>
    inline gm_structs::SteamAudioPosition readValue<gm_structs::SteamAudioPosition>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::SteamAudioPosition obj;
        obj.x = gm::wire::codec::readValue<double>(_buf);
        obj.y = gm::wire::codec::readValue<double>(_buf);
        obj.z = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::SteamAudioStats>(gm::byteio::IByteWriter& _buf, const gm_structs::SteamAudioStats& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.sample_rate);
        gm::wire::codec::writeValue(_buf, obj.frame_size);
        gm::wire::codec::writeValue(_buf, obj.sources);
        gm::wire::codec::writeValue(_buf, obj.sources_playing);
        gm::wire::codec::writeValue(_buf, obj.sounds);
        gm::wire::codec::writeValue(_buf, obj.dsp_load);
        gm::wire::codec::writeValue(_buf, obj.underruns);
        gm::wire::codec::writeValue(_buf, obj.latency_ms);
        gm::wire::codec::writeValue(_buf, obj.simulation_rate);
        gm::wire::codec::writeValue(_buf, obj.simulation_ms);
        gm::wire::codec::writeValue(_buf, obj.reflections_ms);
        gm::wire::codec::writeValue(_buf, obj.reflections_rate);
        gm::wire::codec::writeValue(_buf, obj.meshes);
        gm::wire::codec::writeValue(_buf, obj.triangles);
    }

    template<>
    inline gm_structs::SteamAudioStats readValue<gm_structs::SteamAudioStats>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::SteamAudioStats obj;
        obj.sample_rate = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.frame_size = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.sources = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.sources_playing = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.sounds = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.dsp_load = gm::wire::codec::readValue<double>(_buf);
        obj.underruns = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.latency_ms = gm::wire::codec::readValue<double>(_buf);
        obj.simulation_rate = gm::wire::codec::readValue<double>(_buf);
        obj.simulation_ms = gm::wire::codec::readValue<double>(_buf);
        obj.reflections_ms = gm::wire::codec::readValue<double>(_buf);
        obj.reflections_rate = gm::wire::codec::readValue<double>(_buf);
        obj.meshes = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.triangles = gm::wire::codec::readValue<std::int32_t>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::SteamAudioSourceInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::SteamAudioSourceInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.distance);
        gm::wire::codec::writeValue(_buf, obj.distance_attenuation);
        gm::wire::codec::writeValue(_buf, obj.air_absorption_low);
        gm::wire::codec::writeValue(_buf, obj.air_absorption_mid);
        gm::wire::codec::writeValue(_buf, obj.air_absorption_high);
        gm::wire::codec::writeValue(_buf, obj.directivity);
        gm::wire::codec::writeValue(_buf, obj.occlusion);
        gm::wire::codec::writeValue(_buf, obj.transmission_low);
        gm::wire::codec::writeValue(_buf, obj.transmission_mid);
        gm::wire::codec::writeValue(_buf, obj.transmission_high);
        gm::wire::codec::writeValue(_buf, obj.direction_x);
        gm::wire::codec::writeValue(_buf, obj.direction_y);
        gm::wire::codec::writeValue(_buf, obj.direction_z);
        gm::wire::codec::writeValue(_buf, obj.time);
        gm::wire::codec::writeValue(_buf, obj.state);
    }

    template<>
    inline gm_structs::SteamAudioSourceInfo readValue<gm_structs::SteamAudioSourceInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::SteamAudioSourceInfo obj;
        obj.distance = gm::wire::codec::readValue<double>(_buf);
        obj.distance_attenuation = gm::wire::codec::readValue<double>(_buf);
        obj.air_absorption_low = gm::wire::codec::readValue<double>(_buf);
        obj.air_absorption_mid = gm::wire::codec::readValue<double>(_buf);
        obj.air_absorption_high = gm::wire::codec::readValue<double>(_buf);
        obj.directivity = gm::wire::codec::readValue<double>(_buf);
        obj.occlusion = gm::wire::codec::readValue<double>(_buf);
        obj.transmission_low = gm::wire::codec::readValue<double>(_buf);
        obj.transmission_mid = gm::wire::codec::readValue<double>(_buf);
        obj.transmission_high = gm::wire::codec::readValue<double>(_buf);
        obj.direction_x = gm::wire::codec::readValue<double>(_buf);
        obj.direction_y = gm::wire::codec::readValue<double>(_buf);
        obj.direction_z = gm::wire::codec::readValue<double>(_buf);
        obj.time = gm::wire::codec::readValue<double>(_buf);
        obj.state = gm::wire::codec::readValue<gm_enums::SteamAudioSourceState>(_buf);
        return obj;
    }

}

namespace gm::wire::details
{
    template<>
    struct gm_struct_traits<gm_structs::SteamAudioSettings>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 0;
    };

    template<>
    struct gm_struct_traits<gm_structs::SteamAudioReflectionSettings>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 1;
    };

    template<>
    struct gm_struct_traits<gm_structs::SteamAudioBakeSettings>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 2;
    };

    template<>
    struct gm_struct_traits<gm_structs::SteamAudioReverbInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 3;
    };

    template<>
    struct gm_struct_traits<gm_structs::SteamAudioPosition>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 4;
    };

    template<>
    struct gm_struct_traits<gm_structs::SteamAudioStats>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 5;
    };

    template<>
    struct gm_struct_traits<gm_structs::SteamAudioSourceInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 6;
    };

}

gm_enums::SteamAudioError steam_audio_init(const std::optional<gm_structs::SteamAudioSettings>& settings);
void steam_audio_shutdown();
bool steam_audio_is_initialized();
std::string __steam_audio_last_error();
std::string steam_audio_get_version();
gm_structs::SteamAudioStats steam_audio_get_stats();
std::int32_t steam_audio_set_master_volume(double volume);
double steam_audio_get_master_volume();
std::int32_t steam_audio_set_paused(bool paused);
std::int32_t steam_audio_set_units(double meters_per_unit);
std::int32_t steam_audio_set_left_handed(bool left_handed);
std::int32_t steam_audio_render(gm::wire::GMBuffer data, std::int32_t offset, std::int32_t frames);
std::int32_t steam_audio_device_count();
std::string steam_audio_device_name(std::int32_t index);
std::int32_t steam_audio_device_set(std::int32_t index);
std::int32_t steam_audio_listener_set_position(double x, double y, double z);
std::int32_t steam_audio_listener_set_orientation(double forward_x, double forward_y, double forward_z, double up_x, double up_y, double up_z);
std::int32_t steam_audio_hrtf_load_sofa(std::string_view path, double volume, bool normalize);
std::int32_t steam_audio_hrtf_set(std::int32_t hrtf);
std::int32_t steam_audio_hrtf_get();
std::int32_t steam_audio_hrtf_destroy(std::int32_t hrtf);
std::int32_t steam_audio_sound_load(std::string_view path);
std::int32_t steam_audio_sound_load_async(std::string_view path, const gm::wire::GMFunction& callback);
std::int32_t steam_audio_sound_decode(gm::wire::GMBuffer data, std::int32_t offset, std::int32_t size);
std::int32_t steam_audio_sound_from_pcm(gm::wire::GMBuffer data, std::int32_t offset, std::int32_t frames, std::int32_t channels, std::int32_t sample_rate, gm_enums::SteamAudioPcmFormat format);
std::int32_t steam_audio_sound_destroy(std::int32_t sound);
double steam_audio_sound_get_length(std::int32_t sound);
std::int32_t steam_audio_sound_get_channels(std::int32_t sound);
std::int32_t steam_audio_source_create(std::int32_t sound);
std::int32_t steam_audio_source_destroy(std::int32_t source);
std::int32_t steam_audio_play_at(std::int32_t sound, double x, double y, double z, double volume);
std::int32_t steam_audio_source_set_sound(std::int32_t source, std::int32_t sound);
std::int32_t steam_audio_source_play(std::int32_t source);
std::int32_t steam_audio_source_pause(std::int32_t source);
std::int32_t steam_audio_source_stop(std::int32_t source);
std::int32_t steam_audio_source_get_state(std::int32_t source);
std::int32_t steam_audio_source_set_end_callback(std::int32_t source, const gm::wire::GMFunction& callback);
std::int32_t steam_audio_source_set_position(std::int32_t source, double x, double y, double z);
std::int32_t steam_audio_source_set_orientation(std::int32_t source, double forward_x, double forward_y, double forward_z, double up_x, double up_y, double up_z);
std::int32_t steam_audio_source_set_volume(std::int32_t source, double volume);
std::int32_t steam_audio_source_set_pitch(std::int32_t source, double pitch);
std::int32_t steam_audio_source_set_loop(std::int32_t source, bool loop);
std::int32_t steam_audio_source_set_time(std::int32_t source, double seconds);
double steam_audio_source_get_time(std::int32_t source);
std::int32_t steam_audio_source_set_spatialize(std::int32_t source, gm_enums::SteamAudioSpatialize mode);
std::int32_t steam_audio_source_set_spatial_blend(std::int32_t source, double blend);
std::int32_t steam_audio_source_set_hrtf_interpolation(std::int32_t source, gm_enums::SteamAudioHrtfInterpolation mode);
std::int32_t steam_audio_source_set_distance_model(std::int32_t source, gm_enums::SteamAudioDistanceModel model, double min_distance, double max_distance);
std::int32_t steam_audio_source_set_air_absorption(std::int32_t source, bool enabled);
std::int32_t steam_audio_source_set_air_absorption_coefficients(std::int32_t source, double low, double mid, double high);
std::int32_t steam_audio_source_set_directivity(std::int32_t source, double dipole_weight, double dipole_power);
std::optional<gm_structs::SteamAudioSourceInfo> steam_audio_source_get_info(std::int32_t source);
std::int32_t steam_audio_material_create(double absorption_low, double absorption_mid, double absorption_high, double scattering, double transmission_low, double transmission_mid, double transmission_high);
std::int32_t steam_audio_material_set(std::int32_t material, double absorption_low, double absorption_mid, double absorption_high, double scattering, double transmission_low, double transmission_mid, double transmission_high);
std::int32_t steam_audio_material_destroy(std::int32_t material);
std::int32_t steam_audio_mesh_create_box(double x1, double y1, double z1, double x2, double y2, double z2, std::int32_t material);
std::int32_t steam_audio_mesh_create_buffer(gm::wire::GMBuffer data, std::int32_t offset, std::int32_t vertex_count, std::int32_t stride, std::int32_t position_offset, std::int32_t material);
std::int32_t steam_audio_mesh_create_instance(std::int32_t mesh);
std::int32_t steam_audio_mesh_set_transform(std::int32_t mesh, double x, double y, double z, double xrotation, double yrotation, double zrotation, double xscale, double yscale, double zscale);
std::int32_t steam_audio_mesh_set_material(std::int32_t mesh, std::int32_t material);
std::int32_t steam_audio_mesh_set_enabled(std::int32_t mesh, bool enabled);
std::int32_t steam_audio_mesh_destroy(std::int32_t mesh);
std::int32_t steam_audio_scene_clear();
bool steam_audio_scene_is_ready();
std::int32_t steam_audio_source_set_occlusion(std::int32_t source, gm_enums::SteamAudioOcclusion mode, double radius, std::int32_t samples);
std::int32_t steam_audio_source_set_transmission(std::int32_t source, gm_enums::SteamAudioTransmission mode, std::int32_t max_walls);
std::int32_t steam_audio_reflections_start(const std::optional<gm_structs::SteamAudioReflectionSettings>& settings);
std::int32_t steam_audio_reflections_stop();
std::int32_t steam_audio_reflections_set_volume(double volume);
std::int32_t steam_audio_reverb_set_mode(gm_enums::SteamAudioReflections mode);
std::optional<gm_structs::SteamAudioReverbInfo> steam_audio_reverb_get_info();
std::int32_t steam_audio_source_set_reverb(std::int32_t source, double level);
std::int32_t steam_audio_source_set_reflections(std::int32_t source, gm_enums::SteamAudioReflections mode, double level);
std::int32_t steam_audio_source_set_pathing(std::int32_t source, bool enabled, double level);
std::int32_t steam_audio_probes_create();
std::int32_t steam_audio_probes_add(std::int32_t probes, double x, double y, double z, double radius);
std::int32_t steam_audio_probes_add_floor(std::int32_t probes, double x1, double y1, double z1, double x2, double y2, double z2, double spacing, double height, double up_x, double up_y, double up_z);
std::int32_t steam_audio_probes_add_source_point(std::int32_t probes, double x, double y, double z, double radius);
std::int32_t steam_audio_probes_get_count(std::int32_t probes);
std::optional<gm_structs::SteamAudioPosition> steam_audio_probes_get_position(std::int32_t probes, std::int32_t index);
std::int32_t steam_audio_probes_bake(std::int32_t probes, const std::optional<gm_structs::SteamAudioBakeSettings>& settings, const std::optional<gm::wire::GMFunction>& on_progress, const gm::wire::GMFunction& on_done);
std::int32_t steam_audio_bake_cancel();
std::int32_t steam_audio_probes_use(std::int32_t probes, bool enabled);
std::int32_t steam_audio_probes_save(std::int32_t probes, std::string_view path);
std::int32_t steam_audio_probes_load(std::string_view path);
std::int32_t steam_audio_probes_load_buffer(gm::wire::GMBuffer data, std::int32_t offset, std::int32_t size);
std::int32_t steam_audio_probes_destroy(std::int32_t probes);
std::int32_t __steam_audio_check_library();
