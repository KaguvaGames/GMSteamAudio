// GMSteamAudio: the GML API (generated declarations in code_gen/native/GMSteamAudioInternal_native.h).
// Thin layer: checks arguments, converts types, calls the engine (sa_engine.*).
#include "GMSteamAudio_native.h"
#include "sa_engine.h"

#include <cmath>
#include <list>
#include <string>
#include <thread>

using namespace gm::wire;
using namespace gm_structs;
using namespace gm_enums;

#define GMSTEAMAUDIO_VERSION "0.1.0"

namespace
{
    sa::Engine& E() { return sa::Engine::get(); }

    // Every call that can fail returns one of these (same values as SteamAudioError)
    std::int32_t fail(sa::Err e, const char* what)
    {
        if (what) E().set_error(what);
        return (std::int32_t)e;
    }

    bool is_finite(double v) { return std::isfinite(v); }

    sa::Vec3 v3(double x, double y, double z) { return sa::Vec3{(float)x, (float)y, (float)z}; }

    // Worker threads of steam_audio_sound_load_async (joined at shutdown)
    std::mutex g_workers_mtx;
    std::list<std::thread> g_workers;

    void join_workers()
    {
        std::list<std::thread> w;
        {
            std::lock_guard<std::mutex> lk(g_workers_mtx);
            w.swap(g_workers);
        }
        for (auto& t : w) if (t.joinable()) t.join();
    }

    template<class Fn>
    std::int32_t on_source(std::int32_t id, Fn&& fn)
    {
        sa::Err e = E().with_source(id, fn);
        if (e == sa::InvalidHandle) E().set_error("unknown source");
        else if (e == sa::NotInitialized) E().set_error("not initialized (call steam_audio_init)");
        return (std::int32_t)e;
    }
}

// ---------------------------------------------------------------------------------------------------------------------
// Engine
// ---------------------------------------------------------------------------------------------------------------------

SteamAudioError steam_audio_init(const std::optional<SteamAudioSettings>& settings)
{
    sa::Settings s;
    if (settings)
    {
        if (settings->sample_rate) s.sample_rate = *settings->sample_rate;
        if (settings->frame_size) s.frame_size = *settings->frame_size;
        if (settings->device) s.device = *settings->device;
        if (settings->max_sources) s.max_sources = *settings->max_sources;
    }
    return (SteamAudioError)E().init(s);
}

void steam_audio_shutdown()
{
    join_workers();
    E().shutdown();
}

bool steam_audio_is_initialized()
{
    return E().running();
}

std::string steam_audio_last_error()
{
    return E().last_error();
}

std::string steam_audio_get_version()
{
    return std::string("GMSteamAudio " GMSTEAMAUDIO_VERSION " (Steam Audio ") + std::to_string(STEAMAUDIO_VERSION_MAJOR) + "." +
           std::to_string(STEAMAUDIO_VERSION_MINOR) + "." + std::to_string(STEAMAUDIO_VERSION_PATCH) + ")";
}

SteamAudioStats steam_audio_get_stats()
{
    sa::Stats st = E().stats();
    SteamAudioStats r{};
    r.sample_rate = st.sample_rate;
    r.frame_size = st.frame_size;
    r.sources = st.sources;
    r.sources_playing = st.sources_playing;
    r.sounds = st.sounds;
    r.dsp_load = st.dsp_load;
    r.underruns = st.underruns;
    r.latency_ms = st.latency_ms;
    r.simulation_rate = st.simulation_rate;
    return r;
}

std::int32_t steam_audio_set_master_volume(double volume)
{
    if (!is_finite(volume) || volume < 0) return fail(sa::InvalidArgument, "volume must be >= 0");
    E().set_master_volume((float)volume);
    return sa::Ok;
}

double steam_audio_get_master_volume()
{
    return E().master_volume();
}

std::int32_t steam_audio_set_paused(bool paused)
{
    E().set_paused(paused);
    return sa::Ok;
}

std::int32_t steam_audio_set_units(double meters_per_unit)
{
    if (!is_finite(meters_per_unit) || meters_per_unit <= 0) return fail(sa::InvalidArgument, "meters_per_unit must be > 0");
    E().set_units((float)meters_per_unit);
    return sa::Ok;
}

std::int32_t steam_audio_set_left_handed(bool left_handed)
{
    E().set_left_handed(left_handed);
    return sa::Ok;
}

std::int32_t steam_audio_device_count()
{
    return E().device_count();
}

std::string steam_audio_device_name(std::int32_t index)
{
    return E().device_name(index);
}

std::int32_t steam_audio_device_set(std::int32_t index)
{
    return E().device_set(index);
}

// ---------------------------------------------------------------------------------------------------------------------
// Listener
// ---------------------------------------------------------------------------------------------------------------------

std::int32_t steam_audio_listener_set_position(double x, double y, double z)
{
    if (!E().running()) return fail(sa::NotInitialized, "not initialized (call steam_audio_init)");
    if (!is_finite(x) || !is_finite(y) || !is_finite(z)) return fail(sa::InvalidArgument, "position is not a number");
    E().listener_position(v3(x, y, z));
    return sa::Ok;
}

std::int32_t steam_audio_listener_set_orientation(double fx, double fy, double fz, double ux, double uy, double uz)
{
    if (!E().running()) return fail(sa::NotInitialized, "not initialized (call steam_audio_init)");
    if (!is_finite(fx) || !is_finite(fy) || !is_finite(fz) || !is_finite(ux) || !is_finite(uy) || !is_finite(uz))
        return fail(sa::InvalidArgument, "orientation is not a number");
    E().listener_orientation(v3(fx, fy, fz), v3(ux, uy, uz));
    return sa::Ok;
}

// ---------------------------------------------------------------------------------------------------------------------
// HRTF
// ---------------------------------------------------------------------------------------------------------------------

std::int32_t steam_audio_hrtf_load_sofa(std::string_view path, double volume, bool normalize)
{
    return E().hrtf_load_sofa(std::string(path), (float)volume, normalize);
}

std::int32_t steam_audio_hrtf_set(std::int32_t hrtf)
{
    return E().hrtf_set(hrtf);
}

std::int32_t steam_audio_hrtf_get()
{
    return E().hrtf_get();
}

std::int32_t steam_audio_hrtf_destroy(std::int32_t hrtf)
{
    return E().hrtf_destroy(hrtf);
}

// ---------------------------------------------------------------------------------------------------------------------
// Sounds
// ---------------------------------------------------------------------------------------------------------------------

std::int32_t steam_audio_sound_load(std::string_view path)
{
    sa::Err err = sa::Ok;
    sa::SoundPtr s = E().decode_file(std::string(path), err);
    if (!s) return err;
    return E().sound_add(std::move(s));
}

std::int32_t steam_audio_sound_load_async(std::string_view path, const GMFunction& callback)
{
    if (!E().running()) return fail(sa::NotInitialized, "not initialized (call steam_audio_init)");
    std::string p(path);
    GMFunction cb = callback;
    std::lock_guard<std::mutex> lk(g_workers_mtx);
    g_workers.emplace_back([p, cb]()
    {
        sa::Err err = sa::Ok;
        sa::SoundPtr s = E().decode_file(p, err);
        std::int32_t id = s && E().running() ? E().sound_add(std::move(s)) : (std::int32_t)(err != sa::Ok ? err : sa::NotInitialized);
        if (cb) cb.call(id);
    });
    return sa::Ok;
}

std::int32_t steam_audio_sound_decode(GMBuffer data, std::int32_t offset, std::int32_t size)
{
    if (offset < 0 || size <= 0 || (std::uint64_t)offset + (std::uint64_t)size > data.length())
        return fail(sa::InvalidArgument, "offset / size outside the buffer");
    sa::Err err = sa::Ok;
    sa::SoundPtr s = E().decode_memory(static_cast<const char*>(data.data()) + offset, (size_t)size, err);
    if (!s) return err;
    return E().sound_add(std::move(s));
}

std::int32_t steam_audio_sound_from_pcm(GMBuffer data, std::int32_t offset, std::int32_t frames, std::int32_t channels,
                                        std::int32_t sample_rate, SteamAudioPcmFormat format)
{
    const bool f32 = format == SteamAudioPcmFormat::F32;
    const std::uint64_t bytes = (std::uint64_t)(frames > 0 ? frames : 0) * (std::uint64_t)(channels > 0 ? channels : 0) * (f32 ? 4u : 2u);
    if (offset < 0 || frames <= 0 || bytes == 0 || (std::uint64_t)offset + bytes > data.length())
        return fail(sa::InvalidArgument, "offset / frames outside the buffer");
    sa::Err err = sa::Ok;
    sa::SoundPtr s = E().from_pcm(static_cast<const char*>(data.data()) + offset, (std::uint64_t)frames, channels, sample_rate, f32, err);
    if (!s) return fail(err, "invalid PCM (channels 1 or 2, sample_rate >= 1000)");
    return E().sound_add(std::move(s));
}

std::int32_t steam_audio_sound_destroy(std::int32_t sound)
{
    return E().sound_destroy(sound);
}

double steam_audio_sound_get_length(std::int32_t sound)
{
    sa::SoundPtr s = E().sound_get(sound);
    if (!s) return 0.0;
    return (double)s->frames / (double)E().sample_rate();
}

std::int32_t steam_audio_sound_get_channels(std::int32_t sound)
{
    sa::SoundPtr s = E().sound_get(sound);
    return s ? s->channels : 0;
}

// ---------------------------------------------------------------------------------------------------------------------
// Sources
// ---------------------------------------------------------------------------------------------------------------------

std::int32_t steam_audio_source_create(std::int32_t sound)
{
    return E().source_create(sound);
}

std::int32_t steam_audio_source_destroy(std::int32_t source)
{
    sa::Err e = E().source_destroy(source);
    if (e == sa::InvalidHandle) E().set_error("unknown source");
    return e;
}

std::int32_t steam_audio_play_at(std::int32_t sound, double x, double y, double z, double volume)
{
    if (sound == 0) return fail(sa::InvalidArgument, "no sound");
    std::int32_t id = E().source_create(sound);
    if (id <= 0) return id;
    on_source(id, [&](sa::Source& s)
    {
        s.d.pos = v3(x, y, z);
        s.d.volume = is_finite(volume) && volume >= 0 ? (float)volume : 1.0f;
        s.d.auto_free = true;
        s.d.state = sa::State::Playing;
        s.d.cursor = 0.0;
        s.fresh = true;
    });
    return id;
}

std::int32_t steam_audio_source_set_sound(std::int32_t source, std::int32_t sound)
{
    sa::SoundPtr snd;
    if (sound != 0)
    {
        snd = E().sound_get(sound);
        if (!snd) return fail(sa::InvalidHandle, "unknown sound");
    }
    return on_source(source, [&](sa::Source& s)
    {
        s.d.sound = snd;
        s.d.cursor = 0.0;
        s.d.seek = -1.0;
        if (!snd) s.d.state = sa::State::Stopped;
    });
}

std::int32_t steam_audio_source_play(std::int32_t source)
{
    return on_source(source, [](sa::Source& s)
    {
        if (s.d.state == sa::State::Stopped) { s.d.cursor = 0.0; s.fresh = true; }
        s.d.state = sa::State::Playing;
    });
}

std::int32_t steam_audio_source_pause(std::int32_t source)
{
    return on_source(source, [](sa::Source& s)
    {
        if (s.d.state == sa::State::Playing) s.d.state = sa::State::Paused;
    });
}

std::int32_t steam_audio_source_stop(std::int32_t source)
{
    return on_source(source, [](sa::Source& s)
    {
        s.d.state = sa::State::Stopped;
        s.d.cursor = 0.0;
        s.d.seek = -1.0;
    });
}

std::int32_t steam_audio_source_get_state(std::int32_t source)
{
    std::int32_t st = 0;
    std::int32_t e = on_source(source, [&](sa::Source& s) { st = (std::int32_t)s.d.state; });
    return e == sa::Ok ? st : e;
}

std::int32_t steam_audio_source_set_end_callback(std::int32_t source, const GMFunction& callback)
{
    GMFunction old;
    std::int32_t e = on_source(source, [&](sa::Source& s)
    {
        old = s.d.end_cb;
        s.d.end_cb = callback;
    });
    return e;   // `old` is released here, outside the lock
}

std::int32_t steam_audio_source_set_position(std::int32_t source, double x, double y, double z)
{
    if (!is_finite(x) || !is_finite(y) || !is_finite(z)) return fail(sa::InvalidArgument, "position is not a number");
    return on_source(source, [&](sa::Source& s) { s.d.pos = v3(x, y, z); });
}

std::int32_t steam_audio_source_set_orientation(std::int32_t source, double fx, double fy, double fz, double ux, double uy, double uz)
{
    if (!is_finite(fx) || !is_finite(fy) || !is_finite(fz) || !is_finite(ux) || !is_finite(uy) || !is_finite(uz))
        return fail(sa::InvalidArgument, "orientation is not a number");
    return on_source(source, [&](sa::Source& s)
    {
        s.d.fwd = v3(fx, fy, fz);
        s.d.up = v3(ux, uy, uz);
    });
}

std::int32_t steam_audio_source_set_volume(std::int32_t source, double volume)
{
    if (!is_finite(volume) || volume < 0) return fail(sa::InvalidArgument, "volume must be >= 0");
    return on_source(source, [&](sa::Source& s) { s.d.volume = (float)volume; });
}

std::int32_t steam_audio_source_set_pitch(std::int32_t source, double pitch)
{
    if (!is_finite(pitch) || pitch <= 0) return fail(sa::InvalidArgument, "pitch must be > 0");
    float p = (float)std::fmin(std::fmax(pitch, 0.1), 4.0);
    return on_source(source, [&](sa::Source& s) { s.d.pitch = p; });
}

std::int32_t steam_audio_source_set_loop(std::int32_t source, bool loop)
{
    return on_source(source, [&](sa::Source& s) { s.d.loop = loop; });
}

std::int32_t steam_audio_source_set_time(std::int32_t source, double seconds)
{
    if (!is_finite(seconds) || seconds < 0) return fail(sa::InvalidArgument, "time must be >= 0");
    return on_source(source, [&](sa::Source& s)
    {
        s.d.seek = seconds;
        s.d.cursor = seconds * (double)E().sample_rate();
    });
}

double steam_audio_source_get_time(std::int32_t source)
{
    double t = 0.0;
    on_source(source, [&](sa::Source& s) { t = s.d.cursor / (double)E().sample_rate(); });
    return t;
}

std::int32_t steam_audio_source_set_spatialize(std::int32_t source, SteamAudioSpatialize mode)
{
    int m = (int)mode;
    if (m < 0 || m > 2) return fail(sa::InvalidArgument, "mode must be a SteamAudioSpatialize value");
    return on_source(source, [&](sa::Source& s) { s.d.spatialize = (sa::Spatialize)m; });
}

std::int32_t steam_audio_source_set_spatial_blend(std::int32_t source, double blend)
{
    if (!is_finite(blend)) return fail(sa::InvalidArgument, "blend is not a number");
    float b = (float)std::fmin(std::fmax(blend, 0.0), 1.0);
    return on_source(source, [&](sa::Source& s) { s.d.blend = b; });
}

std::int32_t steam_audio_source_set_hrtf_interpolation(std::int32_t source, SteamAudioHrtfInterpolation mode)
{
    int m = (int)mode;
    if (m < 0 || m > 1) return fail(sa::InvalidArgument, "mode must be a SteamAudioHrtfInterpolation value");
    return on_source(source, [&](sa::Source& s) { s.d.interp = m; });
}

std::int32_t steam_audio_source_set_distance_model(std::int32_t source, SteamAudioDistanceModel model, double min_distance, double max_distance)
{
    int m = (int)model;
    if (m < 0 || m > 3) return fail(sa::InvalidArgument, "model must be a SteamAudioDistanceModel value");
    if (!is_finite(min_distance) || !is_finite(max_distance) || min_distance < 0) return fail(sa::InvalidArgument, "bad distances");
    if (model == SteamAudioDistanceModel::Linear && max_distance <= min_distance)
        return fail(sa::InvalidArgument, "Linear needs max_distance > min_distance");
    return on_source(source, [&](sa::Source& s)
    {
        s.d.dist_model = (sa::DistModel)m;
        s.d.min_dist = (float)min_distance;
        s.d.max_dist = (float)max_distance;
    });
}

std::int32_t steam_audio_source_set_air_absorption(std::int32_t source, bool enabled)
{
    return on_source(source, [&](sa::Source& s) { s.d.air = enabled; });
}

std::int32_t steam_audio_source_set_air_absorption_coefficients(std::int32_t source, double low, double mid, double high)
{
    if (!is_finite(low) || !is_finite(mid) || !is_finite(high)) return fail(sa::InvalidArgument, "coefficients are not numbers");
    const bool custom = low >= 0 && mid >= 0 && high >= 0;
    return on_source(source, [&](sa::Source& s)
    {
        s.d.air_custom = custom;
        s.d.air_coeffs[0] = (float)low;
        s.d.air_coeffs[1] = (float)mid;
        s.d.air_coeffs[2] = (float)high;
    });
}

std::int32_t steam_audio_source_set_directivity(std::int32_t source, double dipole_weight, double dipole_power)
{
    if (!is_finite(dipole_weight) || !is_finite(dipole_power)) return fail(sa::InvalidArgument, "not numbers");
    return on_source(source, [&](sa::Source& s)
    {
        s.d.dipole_weight = (float)std::fmin(std::fmax(dipole_weight, 0.0), 1.0);
        s.d.dipole_power = (float)std::fmax(dipole_power, 0.0);
    });
}

std::optional<SteamAudioSourceInfo> steam_audio_source_get_info(std::int32_t source)
{
    std::optional<SteamAudioSourceInfo> r;
    on_source(source, [&](sa::Source& s)
    {
        SteamAudioSourceInfo i{};
        i.distance = s.out.distance;
        i.distance_attenuation = s.d.dist_model == sa::DistModel::None ? 1.0 : s.out.distance_attenuation;
        i.air_absorption_low = s.d.air ? s.out.air[0] : 1.0;
        i.air_absorption_mid = s.d.air ? s.out.air[1] : 1.0;
        i.air_absorption_high = s.d.air ? s.out.air[2] : 1.0;
        i.directivity = s.d.dipole_weight > 0 ? s.out.directivity : 1.0;
        i.direction_x = s.out.dir.x;
        i.direction_y = s.out.dir.y;
        i.direction_z = s.out.dir.z;
        i.time = s.d.cursor / (double)E().sample_rate();
        i.state = (SteamAudioSourceState)s.d.state;
        r = i;
    });
    return r;
}
