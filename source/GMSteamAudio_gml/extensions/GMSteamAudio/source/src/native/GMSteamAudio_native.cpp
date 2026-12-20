// GMSteamAudio: the GML API (generated declarations in code_gen/native/GMSteamAudioInternal_native.h).
// Thin layer: checks arguments, converts types, calls the engine (sa_engine.*).
#include "GMSteamAudio_native.h"
#include "sa_engine.h"

#include <cmath>
#include <cstring>
#include <list>
#include <string>
#include <thread>
#include <type_traits>
#ifdef __APPLE__
#include <TargetConditionals.h>
#endif

using namespace gm::wire;
using namespace gm_structs;
using namespace gm_enums;

#define GMSTEAMAUDIO_VERSION "0.2.0"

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
        if (settings->offline) s.offline = *settings->offline;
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

std::string __steam_audio_last_error()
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
    r.simulation_ms = st.simulation_ms;
    r.reflections_ms = st.echo_ms;
    r.reflections_rate = st.echo_rate;
    r.meshes = st.meshes;
    r.triangles = st.triangles;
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
        const bool walls = s.d.occlusion != 0 && s.out.valid;
        const bool full = s.d.transmission == 2;
        i.occlusion = walls ? s.out.occlusion : 1.0;
        i.transmission_low = !walls ? 1.0 : s.d.transmission == 0 ? 0.0 : s.out.transmission[0];
        i.transmission_mid = !walls ? 1.0 : s.d.transmission == 0 ? 0.0 : s.out.transmission[full ? 1 : 0];
        i.transmission_high = !walls ? 1.0 : s.d.transmission == 0 ? 0.0 : s.out.transmission[full ? 2 : 0];
        i.direction_x = s.out.dir.x;
        i.direction_y = s.out.dir.y;
        i.direction_z = s.out.dir.z;
        i.time = s.d.cursor / (double)E().sample_rate();
        i.state = (SteamAudioSourceState)s.d.state;
        r = i;
    });
    return r;
}

// ---------------------------------------------------------------------------------------------------------------------
// Offline
// ---------------------------------------------------------------------------------------------------------------------

std::int32_t steam_audio_render(GMBuffer data, std::int32_t offset, std::int32_t frames)
{
    if (!E().running()) return fail(sa::NotInitialized, "not initialized (call steam_audio_init)");
    if (offset < 0 || frames <= 0 || (std::uint64_t)offset + (std::uint64_t)frames * 8u > data.length())
        return fail(sa::InvalidArgument, "offset / frames outside the buffer (8 bytes a frame)");
    // GameMaker's buffer may start at any address the offset gives: float by float
    std::vector<float> out((size_t)frames * 2);
    sa::Err e = E().render_offline(out.data(), (std::uint32_t)frames);
    if (e != sa::Ok) return fail(e, "steam_audio_render needs settings.offline = true");
    std::memcpy(static_cast<char*>(data.data()) + offset, out.data(), out.size() * sizeof(float));
    return sa::Ok;
}

std::int32_t __steam_audio_check_library()
{
    return 4801;
}

// ---------------------------------------------------------------------------------------------------------------------
// Scene
// ---------------------------------------------------------------------------------------------------------------------

namespace
{
    constexpr const char* kNoInit = "not initialized (call steam_audio_init)";

    bool make_material(IPLMaterial& m, double al, double am, double ah, double sc, double tl, double tm, double th)
    {
        const double v[7] = {al, am, ah, sc, tl, tm, th};
        for (double x : v) if (!is_finite(x) || x < 0 || x > 1) return false;
        m = IPLMaterial{{(float)al, (float)am, (float)ah}, (float)sc, {(float)tl, (float)tm, (float)th}};
        return true;
    }

    template<class Fn> std::int32_t on_mesh(std::int32_t id, Fn&& fn)
    {
        if (!E().running()) return fail(sa::NotInitialized, kNoInit);
        return E().with_world([&](sa::World& w) -> std::int32_t
        {
            auto it = w.meshes.find(id);
            if (it == w.meshes.end()) return fail(sa::InvalidHandle, "unknown mesh");
            return fn(w, it->second);
        });
    }

    std::int32_t add_mesh(std::shared_ptr<const sa::Geometry> geo, std::int32_t material)
    {
        return E().with_world([&](sa::World& w) -> std::int32_t
        {
            if (!w.material_ok(material)) return fail(sa::InvalidHandle, "unknown material");
            const std::int32_t id = w.next_mesh++;
            sa::MeshDesc& d = w.meshes[id];
            d.geo = std::move(geo);
            d.material = material;
            ++w.version;
            return id;
        });
    }
}

std::int32_t steam_audio_material_create(double al, double am, double ah, double sc, double tl, double tm, double th)
{
    if (!E().running()) return fail(sa::NotInitialized, kNoInit);
    IPLMaterial m{};
    if (!make_material(m, al, am, ah, sc, tl, tm, th)) return fail(sa::InvalidArgument, "material values must be between 0 and 1");
    return E().with_world([&](sa::World& w) -> std::int32_t
    {
        const std::int32_t id = w.next_material++;
        w.materials[id] = m;
        return id;
    });
}

std::int32_t steam_audio_material_set(std::int32_t material, double al, double am, double ah, double sc, double tl, double tm, double th)
{
    if (!E().running()) return fail(sa::NotInitialized, kNoInit);
    IPLMaterial m{};
    if (!make_material(m, al, am, ah, sc, tl, tm, th)) return fail(sa::InvalidArgument, "material values must be between 0 and 1");
    return E().with_world([&](sa::World& w) -> std::int32_t
    {
        auto it = w.materials.find(material);
        if (it == w.materials.end()) return fail(sa::InvalidHandle, "not a material made with steam_audio_material_create");
        it->second = m;
        ++w.version;
        return sa::Ok;
    });
}

std::int32_t steam_audio_material_destroy(std::int32_t material)
{
    if (!E().running()) return fail(sa::NotInitialized, kNoInit);
    return E().with_world([&](sa::World& w) -> std::int32_t
    {
        if (w.materials.erase(material) == 0) return fail(sa::InvalidHandle, "not a material made with steam_audio_material_create");
        for (auto& kv : w.meshes) if (kv.second.material == material) kv.second.material = 0;
        ++w.version;
        return sa::Ok;
    });
}

std::int32_t steam_audio_mesh_create_box(double x1, double y1, double z1, double x2, double y2, double z2, std::int32_t material)
{
    if (!E().running()) return fail(sa::NotInitialized, kNoInit);
    for (double v : {x1, y1, z1, x2, y2, z2}) if (!is_finite(v)) return fail(sa::InvalidArgument, "a corner is not a number");
    if (x1 == x2 || y1 == y2 || z1 == z2) return fail(sa::InvalidArgument, "the box is flat: it needs some thickness");
    const sa::Vec3 a = v3(std::fmin(x1, x2), std::fmin(y1, y2), std::fmin(z1, z2)), b = v3(std::fmax(x1, x2), std::fmax(y1, y2), std::fmax(z1, z2));
    auto geo = std::make_shared<sa::Geometry>();
    geo->solid = true;
    // corners: bit 0 = x, bit 1 = y, bit 2 = z. Each side counter-clockwise from outside in a right-handed world
    static const int side[6][4] = {{0, 4, 6, 2}, {1, 3, 7, 5}, {0, 1, 5, 4}, {2, 6, 7, 3}, {0, 2, 3, 1}, {4, 5, 7, 6}};
    for (const auto& s : side)
        for (int k : {0, 1, 2, 0, 2, 3})
        {
            const int c = s[k];
            geo->verts.push_back({c & 1 ? b.x : a.x, c & 2 ? b.y : a.y, c & 4 ? b.z : a.z});
        }
    return add_mesh(std::move(geo), material);
}

std::int32_t steam_audio_mesh_create_buffer(GMBuffer data, std::int32_t offset, std::int32_t vertex_count, std::int32_t stride,
                                            std::int32_t position_offset, std::int32_t material)
{
    if (!E().running()) return fail(sa::NotInitialized, kNoInit);
    if (vertex_count < 3 || vertex_count % 3 != 0) return fail(sa::InvalidArgument, "vertex_count must be 3 for each triangle");
    if (offset < 0 || position_offset < 0 || stride < 12 || position_offset + 12 > stride) return fail(sa::InvalidArgument, "offset, stride or position_offset is wrong");
    const std::uint64_t end = (std::uint64_t)offset + (std::uint64_t)(vertex_count - 1) * (std::uint64_t)stride + (std::uint64_t)position_offset + 12u;
    if (end > data.length()) return fail(sa::InvalidArgument, "the triangles end after the buffer");
    auto geo = std::make_shared<sa::Geometry>();
    geo->verts.resize((size_t)vertex_count);
    const char* p = static_cast<const char*>(data.data()) + offset + position_offset;
    for (sa::Vec3& v : geo->verts)
    {
        float f[3];
        std::memcpy(f, p, sizeof(f));
        if (!std::isfinite(f[0]) || !std::isfinite(f[1]) || !std::isfinite(f[2])) return fail(sa::InvalidArgument, "a vertex is not a number");
        v = {f[0], f[1], f[2]};
        p += stride;
    }
    return add_mesh(std::move(geo), material);
}

std::int32_t steam_audio_mesh_create_instance(std::int32_t mesh)
{
    return on_mesh(mesh, [](sa::World& w, sa::MeshDesc& d) -> std::int32_t
    {
        const sa::MeshDesc copy = d;
        const std::int32_t id = w.next_mesh++;
        w.meshes[id] = copy;
        ++w.version;
        return id;
    });
}

std::int32_t steam_audio_mesh_set_transform(std::int32_t mesh, double x, double y, double z, double rx, double ry, double rz, double sx, double sy, double sz)
{
    for (double v : {x, y, z, rx, ry, rz, sx, sy, sz}) if (!is_finite(v)) return fail(sa::InvalidArgument, "not a number");
    if (sx == 0 || sy == 0 || sz == 0) return fail(sa::InvalidArgument, "a size of 0: use steam_audio_mesh_set_enabled to hide a mesh");
    float m[12];
    sa::matrix_build(m, x, y, z, rx, ry, rz, sx, sy, sz);
    return on_mesh(mesh, [&](sa::World& w, sa::MeshDesc& d) -> std::int32_t
    {
        if (d.moving && std::memcmp(d.m, m, sizeof(m)) == 0) return sa::Ok;
        std::memcpy(d.m, m, sizeof(m));
        d.moving = true;
        ++w.version;
        return sa::Ok;
    });
}

std::int32_t steam_audio_mesh_set_material(std::int32_t mesh, std::int32_t material)
{
    return on_mesh(mesh, [&](sa::World& w, sa::MeshDesc& d) -> std::int32_t
    {
        if (!w.material_ok(material)) return fail(sa::InvalidHandle, "unknown material");
        if (d.material == material) return sa::Ok;
        d.material = material;
        ++w.version;
        return sa::Ok;
    });
}

std::int32_t steam_audio_mesh_set_enabled(std::int32_t mesh, bool enabled)
{
    return on_mesh(mesh, [&](sa::World& w, sa::MeshDesc& d) -> std::int32_t
    {
        if (d.enabled == enabled) return sa::Ok;
        d.enabled = enabled;
        ++w.version;
        return sa::Ok;
    });
}

std::int32_t steam_audio_mesh_destroy(std::int32_t mesh)
{
    return on_mesh(mesh, [&](sa::World& w, sa::MeshDesc&) -> std::int32_t
    {
        w.meshes.erase(mesh);
        ++w.version;
        return sa::Ok;
    });
}

std::int32_t steam_audio_scene_clear()
{
    if (!E().running()) return fail(sa::NotInitialized, kNoInit);
    return E().with_world([&](sa::World& w) -> std::int32_t
    {
        w.meshes.clear();
        ++w.version;
        return sa::Ok;
    });
}

bool steam_audio_scene_is_ready()
{
    return E().scene_ready();
}

std::int32_t steam_audio_source_set_occlusion(std::int32_t source, SteamAudioOcclusion mode, double radius, std::int32_t samples)
{
    const int m = (int)mode;
    if (m < 0 || m > 2) return fail(sa::InvalidArgument, "mode must be a SteamAudioOcclusion value");
    if (!is_finite(radius) || radius < 0 || (m == 2 && radius == 0)) return fail(sa::InvalidArgument, "Volumetric needs a radius above 0");
    if (samples < 1 || samples > sa::kMaxOcclusionSamples) return fail(sa::InvalidArgument, "samples must be between 1 and 128");
    return on_source(source, [&](sa::Source& s)
    {
        s.d.occlusion = m;
        s.d.occlusion_radius = (float)radius;
        s.d.occlusion_samples = samples;
    });
}

std::int32_t steam_audio_source_set_transmission(std::int32_t source, SteamAudioTransmission mode, std::int32_t max_walls)
{
    const int m = (int)mode;
    if (m < 0 || m > 2) return fail(sa::InvalidArgument, "mode must be a SteamAudioTransmission value");
    if (max_walls < 1 || max_walls > 8) return fail(sa::InvalidArgument, "max_walls must be between 1 and 8");
    return on_source(source, [&](sa::Source& s)
    {
        s.d.transmission = m;
        s.d.max_walls = max_walls;
    });
}

// ---------------------------------------------------------------------------------------------------------------------
// Echo and paths
// ---------------------------------------------------------------------------------------------------------------------

std::int32_t steam_audio_reflections_start(const std::optional<SteamAudioReflectionSettings>& settings)
{
    if (!E().running()) return fail(sa::NotInitialized, kNoInit);
    int kind = 0, quality = 1;
    if (settings)
    {
        if (settings->kind) kind = (int)*settings->kind;
        if (settings->quality) quality = (int)*settings->quality;
    }
    if (kind < 0 || kind > 3) return fail(sa::InvalidArgument, "kind must be a SteamAudioReflectionType value");
    if (quality < 0 || quality > 2) return fail(sa::InvalidArgument, "quality must be a SteamAudioQuality value");
    sa::EchoSettings s;
    if (quality == 0) { s.rays = 256; s.bounces = 128; s.duration = 1.0f; s.order = 0; s.rate = 5; s.threads = 1; }
    if (quality == 2) { s.rays = 2048; s.bounces = 128; s.duration = 2.0f; s.order = 2; s.rate = 10; s.threads = 2; }
#if defined(__ANDROID__) || (defined(__APPLE__) && TARGET_OS_IPHONE)
    s.kind = 1;
#endif
    if (kind != 0) s.kind = kind;
    if (settings)
    {
        auto set = [](auto& to, const auto& from, double lo, double hi)
        {
            if (!from) return true;
            const double v = (double)*from;
            if (!is_finite(v) || v < lo || v > hi) return false;
            to = (std::remove_reference_t<decltype(to)>)v;
            return true;
        };
        if (!set(s.rays, settings->rays, 16, 65536)) return fail(sa::InvalidArgument, "rays must be between 16 and 65536");
        if (!set(s.bounces, settings->bounces, 1, 512)) return fail(sa::InvalidArgument, "bounces must be between 1 and 512");
        if (!set(s.duration, settings->duration, 0.1, 5)) return fail(sa::InvalidArgument, "duration must be between 0.1 and 5 seconds");
        if (!set(s.order, settings->order, 0, sa::kMaxOrder)) return fail(sa::InvalidArgument, "order must be between 0 and 3");
        if (!set(s.rate, settings->rate, 1, 60)) return fail(sa::InvalidArgument, "rate must be between 1 and 60");
        if (!set(s.threads, settings->threads, 1, 64)) return fail(sa::InvalidArgument, "threads must be between 1 and 64");
        if (!set(s.max_sources, settings->max_sources, 0, 256)) return fail(sa::InvalidArgument, "max_sources must be between 0 and 256");
    }
    return E().reflections_start(s);
}

std::int32_t steam_audio_reflections_stop()
{
    if (!E().running()) return fail(sa::NotInitialized, kNoInit);
    E().reflections_stop();
    return sa::Ok;
}

std::int32_t steam_audio_reflections_set_volume(double volume)
{
    if (!is_finite(volume) || volume < 0) return fail(sa::InvalidArgument, "volume must be >= 0");
    E().set_reflections_volume((float)volume);
    return sa::Ok;
}

std::int32_t steam_audio_reverb_set_mode(SteamAudioReflections mode)
{
    const int m = (int)mode;
    if (m < 0 || m > 2) return fail(sa::InvalidArgument, "mode must be a SteamAudioReflections value");
    E().set_reverb_mode(m);
    return sa::Ok;
}

std::optional<SteamAudioReverbInfo> steam_audio_reverb_get_info()
{
    int kind = 0, runs = 0;
    float t[3] = {};
    if (!E().running() || !E().reverb_info(kind, t, runs)) return std::nullopt;
    SteamAudioReverbInfo r{};
    r.kind = (SteamAudioReflectionType)kind;
    r.time_low = t[0];
    r.time_mid = t[1];
    r.time_high = t[2];
    r.runs = runs;
    return r;
}

std::int32_t steam_audio_source_set_reverb(std::int32_t source, double level)
{
    if (!is_finite(level) || level < 0) return fail(sa::InvalidArgument, "level must be >= 0");
    return on_source(source, [&](sa::Source& s) { s.d.reverb = (float)level; });
}

std::int32_t steam_audio_source_set_reflections(std::int32_t source, SteamAudioReflections mode, double level)
{
    const int m = (int)mode;
    if (m < 0 || m > 2) return fail(sa::InvalidArgument, "mode must be a SteamAudioReflections value");
    if (!is_finite(level) || level < 0) return fail(sa::InvalidArgument, "level must be >= 0");
    return on_source(source, [&](sa::Source& s)
    {
        s.d.refl_mode = m;
        s.d.refl_level = (float)level;
    });
}

std::int32_t steam_audio_source_set_pathing(std::int32_t source, bool enabled, double level)
{
    if (!is_finite(level) || level < 0) return fail(sa::InvalidArgument, "level must be >= 0");
    return on_source(source, [&](sa::Source& s)
    {
        s.d.pathing = enabled;
        s.d.path_level = (float)level;
        if (enabled && s.d.occlusion == 0) s.d.occlusion = 1;
    });
}

// ---------------------------------------------------------------------------------------------------------------------
// Probes
// ---------------------------------------------------------------------------------------------------------------------

namespace
{
    std::int32_t probes_error(sa::Err e)
    {
        if (e == sa::InvalidHandle) return fail(e, "unknown probes");
        if (e == sa::Busy) return fail(e, "these probes are in use or being baked");
        if (e == sa::NotInitialized) return fail(e, kNoInit);
        return e;
    }

    void add_point(sa::Probes& p, IPLVector3 at, float radius)
    {
        IPLSphere s{};
        s.center = at;
        s.radius = radius;
        iplProbeBatchAddProbe(p.batch, s);
        p.points.push_back(s);
        p.dirty = true;
        p.baked_reverb = p.baked_pathing = false;   // the old data has no place for the new probe
        p.baked_sources = 0;
    }
}

std::int32_t steam_audio_probes_create()
{
    const std::int32_t r = E().probes_create();
    return r == sa::NotInitialized ? fail(sa::NotInitialized, kNoInit) : r;
}

std::int32_t steam_audio_probes_add(std::int32_t probes, double x, double y, double z, double radius)
{
    if (!is_finite(x) || !is_finite(y) || !is_finite(z) || !is_finite(radius) || radius <= 0) return fail(sa::InvalidArgument, "position or radius is wrong");
    const sa::Frame f = E().with_world([](sa::World& w) { return w.frame; });
    return probes_error(E().change_probes(probes, [&](sa::Probes& p)
    {
        add_point(p, f.to_ipl(v3(x, y, z)), (float)radius * f.units);
        return sa::Ok;
    }));
}

std::int32_t steam_audio_probes_add_floor(std::int32_t probes, double x1, double y1, double z1, double x2, double y2, double z2,
                                          double spacing, double height, double ux, double uy, double uz)
{
    for (double v : {x1, y1, z1, x2, y2, z2, spacing, height, ux, uy, uz}) if (!is_finite(v)) return fail(sa::InvalidArgument, "not a number");
    const double ul = std::sqrt(ux * ux + uy * uy + uz * uz);
    if (spacing <= 0 || height <= 0 || ul < 1e-6) return fail(sa::InvalidArgument, "spacing, height and up must not be 0");
    const double area = std::fabs(x2 - x1) + std::fabs(y2 - y1) + std::fabs(z2 - z1);
    if (area / spacing > 3000) return fail(sa::InvalidArgument, "spacing is too small for this box");
    if (!E().running()) return fail(sa::NotInitialized, kNoInit);
    sa::Frame f;
    const std::map<std::int32_t, sa::MeshDesc> meshes = E().with_world([&](sa::World& w) { f = w.frame; return w.meshes; });
    const std::vector<sa::Vec3> at = sa::floor_points(meshes, v3(x1, y1, z1), v3(x2, y2, z2), (float)spacing, (float)height, v3(ux / ul, uy / ul, uz / ul));
    const std::int32_t e = probes_error(E().change_probes(probes, [&](sa::Probes& p)
    {
        for (sa::Vec3 v : at) add_point(p, f.to_ipl(v), (float)spacing * f.units);
        return sa::Ok;
    }));
    return e != sa::Ok ? e : (std::int32_t)at.size();
}

std::int32_t steam_audio_probes_add_source_point(std::int32_t probes, double x, double y, double z, double radius)
{
    if (!is_finite(x) || !is_finite(y) || !is_finite(z) || !is_finite(radius) || radius <= 0) return fail(sa::InvalidArgument, "position or radius is wrong");
    const sa::Frame f = E().with_world([](sa::World& w) { return w.frame; });
    return probes_error(E().change_probes(probes, [&](sa::Probes& p)
    {
        IPLSphere s{};
        s.center = f.to_ipl(v3(x, y, z));
        s.radius = (float)radius * f.units;
        p.sources.push_back(s);
        return sa::Ok;
    }));
}

std::int32_t steam_audio_probes_get_count(std::int32_t probes)
{
    sa::ProbesPtr p = E().probes_get(probes);
    return p ? (std::int32_t)p->points.size() : fail(sa::InvalidHandle, "unknown probes");
}

std::optional<SteamAudioPosition> steam_audio_probes_get_position(std::int32_t probes, std::int32_t index)
{
    sa::ProbesPtr p = E().probes_get(probes);
    if (!p || index < 0 || index >= (std::int32_t)p->points.size()) return std::nullopt;
    const sa::Frame f = E().with_world([](sa::World& w) { return w.frame; });
    const sa::Vec3 v = f.to_world(p->points[(size_t)index].center);
    SteamAudioPosition r{};
    r.x = v.x;
    r.y = v.y;
    r.z = v.z;
    return r;
}

std::int32_t steam_audio_probes_bake(std::int32_t probes, const std::optional<SteamAudioBakeSettings>& settings,
                                     const std::optional<GMFunction>& on_progress, const GMFunction& on_done)
{
    if (!E().running()) return fail(sa::NotInitialized, kNoInit);
    sa::BakeSettings s;
    const sa::Frame f = E().with_world([](sa::World& w) { return w.frame; });
    if (settings)
    {
        auto in = [](const auto& v, double lo, double hi) { return !v || (is_finite((double)*v) && (double)*v >= lo && (double)*v <= hi); };
        if (!in(settings->rays, 16, 65536) || !in(settings->bounces, 1, 512) || !in(settings->duration, 0.1, 10) || !in(settings->order, 0, sa::kMaxOrder) ||
            !in(settings->threads, 1, 64) || !in(settings->sight_range, 0, 1e9) || !in(settings->path_range, 0, 1e9))
            return fail(sa::InvalidArgument, "a bake setting is out of range (rays 16..65536, bounces 1..512, duration 0.1..10, order 0..3, threads 1..64)");
        if (settings->reverb) s.reverb = *settings->reverb;
        if (settings->pathing) s.pathing = *settings->pathing;
        if (settings->rays) s.rays = *settings->rays;
        if (settings->bounces) s.bounces = *settings->bounces;
        if (settings->duration) s.duration = (float)*settings->duration;
        if (settings->order) s.order = *settings->order;
        if (settings->threads) s.threads = *settings->threads;
        if (settings->sight_range) s.sight_range = (float)*settings->sight_range * f.units;
        if (settings->path_range) s.path_range = (float)*settings->path_range * f.units;
    }
    const sa::Err e = E().bake(probes, s, on_progress ? *on_progress : GMFunction(), on_done);
    if (e == sa::InvalidArgument) return fail(e, "there are no probes to bake");
    if (e == sa::Busy) return fail(e, "another bake is running, or these probes are in use");
    return probes_error(e);
}

std::int32_t steam_audio_bake_cancel()
{
    if (!E().running()) return fail(sa::NotInitialized, kNoInit);
    E().bake_cancel();
    return sa::Ok;
}

std::int32_t steam_audio_probes_use(std::int32_t probes, bool enabled)
{
    const sa::Err e = E().probes_use(probes, enabled);
    if (e == sa::InvalidArgument) return fail(e, "these probes hold no data: bake them first");
    return probes_error(e);
}

std::int32_t steam_audio_probes_save(std::int32_t probes, std::string_view path)
{
    const sa::Err e = E().probes_save(probes, std::string(path));
    return e == sa::InvalidHandle || e == sa::Busy || e == sa::NotInitialized ? probes_error(e) : (std::int32_t)e;
}

std::int32_t steam_audio_probes_load(std::string_view path)
{
    if (!E().running()) return fail(sa::NotInitialized, kNoInit);
    std::string data;
    if (!sa::read_file(std::string(path), data)) return fail(sa::FileNotFound, ("file not found: " + std::string(path)).c_str());
    return E().probes_load(data.data(), data.size());
}

std::int32_t steam_audio_probes_load_buffer(GMBuffer data, std::int32_t offset, std::int32_t size)
{
    if (!E().running()) return fail(sa::NotInitialized, kNoInit);
    if (offset < 0 || size <= 0 || (std::uint64_t)offset + (std::uint64_t)size > data.length()) return fail(sa::InvalidArgument, "offset / size outside the buffer");
    return E().probes_load(static_cast<const char*>(data.data()) + offset, (size_t)size);
}

std::int32_t steam_audio_probes_destroy(std::int32_t probes)
{
    return probes_error(E().probes_destroy(probes));
}
