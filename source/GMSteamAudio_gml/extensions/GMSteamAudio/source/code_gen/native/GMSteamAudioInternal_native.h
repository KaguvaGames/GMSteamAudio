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
        Busy = -10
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

}


namespace gm_structs
{
    struct SteamAudioSettings;
    struct SteamAudioStats;
    struct SteamAudioSourceInfo;

    struct SteamAudioSettings
    {
        std::optional<std::int32_t> sample_rate;
        std::optional<std::int32_t> frame_size;
        std::optional<std::int32_t> device;
        std::optional<std::int32_t> max_sources;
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
    };

    struct SteamAudioSourceInfo
    {
        double distance;
        double distance_attenuation;
        double air_absorption_low;
        double air_absorption_mid;
        double air_absorption_high;
        double directivity;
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
    }

    template<>
    inline gm_structs::SteamAudioSettings readValue<gm_structs::SteamAudioSettings>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::SteamAudioSettings obj;
        obj.sample_rate = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.frame_size = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.device = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.max_sources = gm::wire::codec::readOptional<std::int32_t>(_buf);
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
    struct gm_struct_traits<gm_structs::SteamAudioStats>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 1;
    };

    template<>
    struct gm_struct_traits<gm_structs::SteamAudioSourceInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 2;
    };

}

gm_enums::SteamAudioError steam_audio_init(const std::optional<gm_structs::SteamAudioSettings>& settings);
void steam_audio_shutdown();
bool steam_audio_is_initialized();
std::string steam_audio_last_error();
std::string steam_audio_get_version();
gm_structs::SteamAudioStats steam_audio_get_stats();
std::int32_t steam_audio_set_master_volume(double volume);
double steam_audio_get_master_volume();
std::int32_t steam_audio_set_paused(bool paused);
std::int32_t steam_audio_set_units(double meters_per_unit);
std::int32_t steam_audio_set_left_handed(bool left_handed);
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
