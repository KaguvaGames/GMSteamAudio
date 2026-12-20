// GMSteamAudio engine: miniaudio output + Steam Audio rendering + a simulation thread.
//
// Threads:
//  - game thread: the GML API (GMSteamAudio_native.cpp). Changes source state under Engine::mtx.
//  - audio thread (miniaudio callback): renders blocks of frame_size samples. Takes Engine::mtx once per block to
//    copy what it needs, renders without it, writes play cursors back under it.
//  - simulation thread: runs Steam Audio's simulator (direct paths, with walls) ~60 times a second and stores each
//    source's direct-effect parameters for the audio thread. It also fires end-of-sound callbacks (never the audio thread).
//  - echo thread (from the first steam_audio_reflections_start): a second simulator with its own copy of the walls, for
//    echo and paths. It can take long without holding anybody up.
//  - bake thread: one bake of probes.
// With Settings::offline there is no device and none of these threads but the bake: steam_audio_render does it all.
#pragma once

#include <atomic>
#include <cstdint>
#include <memory>
#include <mutex>
#include <string>
#include <thread>
#include <unordered_map>
#include <vector>
#include <condition_variable>

#include <phonon.h>

#include "core/GMExtWire.h"
#include "sa_scene.h"

namespace sa
{
    // Error codes, same values as the GML enum SteamAudioError
    enum Err : int32_t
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
    };

    // Decoded audio, at the engine's sample rate, interleaved float, 1 or 2 channels. Immutable once made.
    struct Sound
    {
        std::vector<float> pcm;
        int channels = 1;
        uint64_t frames = 0;
    };
    using SoundPtr = std::shared_ptr<const Sound>;

    enum class State : int32_t { Stopped = 0, Playing = 1, Paused = 2 };
    enum class Spatialize : int32_t { Off = 0, Panning = 1, Binaural = 2 };
    enum class DistModel : int32_t { None = 0, Default = 1, Inverse = 2, Linear = 3 };

    // Everything the game sets on a source. Guarded by Engine::mtx.
    struct SourceDesc
    {
        SoundPtr sound;
        State state = State::Stopped;
        bool loop = false;
        bool auto_free = false;      // play_at: freed when the sound ends
        float volume = 1.0f;
        float pitch = 1.0f;
        Vec3 pos;
        Vec3 fwd{0, 0, 1};
        Vec3 up{0, 1, 0};
        Spatialize spatialize = Spatialize::Binaural;
        float blend = 1.0f;
        int interp = 0;              // IPLHRTFInterpolation
        DistModel dist_model = DistModel::Default;
        float min_dist = 1.0f;       // world units
        float max_dist = 100.0f;
        bool air = true;
        bool air_custom = false;
        float air_coeffs[3] = {0, 0, 0};
        float dipole_weight = 0.0f;
        float dipole_power = 1.0f;
        int occlusion = 0;           // 0 off, 1 ray, 2 volumetric
        float occlusion_radius = 1.0f;   // world units
        int occlusion_samples = 16;
        int transmission = 2;        // 0 off, 1 one value, 2 three bands
        int max_walls = 4;
        float reverb = 0.0f;         // how much goes into the listener's echo
        int refl_mode = 0;           // 0 off, 1 real time, 2 baked: the source's own echo
        float refl_level = 1.0f;
        bool pathing = false;
        float path_level = 1.0f;
        double seek = -1.0;          // seconds, consumed by the audio thread
        double cursor = 0.0;         // frames into the sound (fractional), written by the audio thread
        gm::wire::GMFunction end_cb;
        bool ended = false;          // set by the audio thread, consumed by the simulation thread
    };

    // What the simulation computed for a source (written by the simulation thread, read by audio and game).
    struct DirectOut
    {
        float distance_attenuation = 1.0f;
        float air[3] = {1, 1, 1};
        float directivity = 1.0f;
        float occlusion = 1.0f;      // 1 = all of the source is seen
        float transmission[3] = {1, 1, 1};
        float distance = 0.0f;       // world units
        Vec3 dir{0, 0, 1};           // listener space: x right, y up, z ahead
        bool valid = false;
    };

    // Linear distance model range in meters (Steam Audio calls back into it from the simulation thread)
    struct LinearRange
    {
        float min_m = 1, max_m = 100;
    };

    constexpr int kMaxOcclusionSamples = 128;
    constexpr int kMaxOrder = 3;
    constexpr int kMaxChannels = (kMaxOrder + 1) * (kMaxOrder + 1);

    // steam_audio_reflections_start, with everything filled in
    struct EchoSettings
    {
        int kind = 3;                // SteamAudioReflectionType, never 0
        int rays = 512, bounces = 128, order = 1, threads = 1, max_sources = 8;
        float duration = 1.5f, rate = 8.0f;
    };

    // Two short chains of all-pass filters, one per ear: they make the single channel of the parametric echo wide
    struct Widener
    {
        struct Stage { std::vector<float> buf; size_t at = 0; };
        Stage s[2][3];
        void create(int sample_rate);
        void run(float* l, float* r, int n);
    };

    // All that belongs to one steam_audio_reflections_start
    struct Echo
    {
        EchoSettings set;
        IPLReflectionEffectType type = IPL_REFLECTIONEFFECTTYPE_CONVOLUTION;
        int channels = 4, ir_size = 0;

        // echo thread
        IPLSimulator sim = nullptr;
        SceneSide side;
        IPLSource listener = nullptr;
        std::vector<ProbesPtr> probes;       // the ones the simulator knows
        bool commit = true;
        std::vector<float> last_inputs;      // to see whether anything moved
        int still = 0;                       // runs since something moved
        RoomSize room;

        // guarded by Engine::mtx
        IPLReflectionEffectParams reverb_params{};
        bool reverb_ok = false;
        int runs = 0;
        float room_gain = 0;                 // parametric: how loud the echo of a room of this size is

        // audio thread
        IPLReflectionEffect reverb = nullptr;
        IPLReflectionMixer mixer = nullptr;  // only with convolution
        IPLAmbisonicsDecodeEffect decode = nullptr;
        std::vector<float> bus, tmp;         // channels * frame_size, one channel after the other
        std::vector<float> send;             // what goes into the listener's echo
        Widener wide;
        int reverb_tail = 0, bus_tail = 0;
        float reverb_gain = 0;               // glides to room_gain

        ~Echo();
    };

    // A source's own echo and paths
    struct SourceEcho
    {
        std::shared_ptr<Echo> echo;
        IPLSource sim = nullptr;
        bool added = false;                  // echo thread
        LinearRange linear;                  // echo thread
        // guarded by Engine::mtx
        IPLReflectionEffectParams params{};
        bool refl_ok = false, path_ok = false;
        float path_eq[3] = {1, 1, 1};
        float path_sh[kMaxChannels] = {};
        // audio thread
        IPLReflectionEffect fx = nullptr;
        IPLPathEffect path = nullptr;
        float level = 0.0f, path_gain = 0.0f;
        int tail = 0, path_tail = 0;
        std::atomic<bool> idle{true};        // nothing left to hear

        ~SourceEcho();
    };

    struct Source
    {
        int32_t id = 0;
        SourceDesc d;
        DirectOut out;
        LinearRange linear;          // simulation thread only
        uint64_t dead_at = 0;        // audio block counter when it was destroyed

        // Steam Audio objects (audio thread uses the effects; the simulation thread uses sim)
        IPLSource sim = nullptr;
        bool sim_added = false;
        IPLDirectEffect direct = nullptr;
        IPLBinauralEffect binaural = nullptr;
        IPLPanningEffect panning = nullptr;

        // audio-thread only
        float gain_prev = 0.0f;
        bool fresh = true;           // first block after (re)start: no gain ramp from 0 needed
        float occ = 1.0f, trans[3] = {1, 1, 1};   // glide after the simulation's values: no jumps when a door closes
        float send_prev = 0.0f;

        std::shared_ptr<SourceEcho> echo;         // guarded by Engine::mtx
    };

    struct Hrtf
    {
        IPLHRTF h = nullptr;
    };

    struct Settings
    {
        int sample_rate = 48000;
        int frame_size = 512;
        int device = -1;
        int max_sources = 64;
        bool offline = false;
    };

    struct Stats
    {
        int sample_rate = 0, frame_size = 0, sources = 0, sources_playing = 0, sounds = 0, underruns = 0;
        double dsp_load = 0, latency_ms = 0, simulation_rate = 0;
        double simulation_ms = 0, echo_ms = 0, echo_rate = 0;
        int meshes = 0, triangles = 0;
    };

    class Engine
    {
    public:
        static Engine& get();

        Err init(const Settings& s);
        void shutdown();
        bool running() const { return m_running.load(); }

        void set_error(const std::string& e);
        std::string last_error();
        void clear_error();

        // ---- engine
        Stats stats();
        void set_master_volume(float v) { m_master.store(v); }
        float master_volume() const { return m_master.load(); }
        void set_paused(bool p) { m_paused.store(p); }
        void set_units(float meters_per_unit);
        void set_left_handed(bool lh);

        int device_count();
        std::string device_name(int index);
        Err device_set(int index);

        // Offline: the next `frames` stereo frames
        Err render_offline(float* out, uint32_t frames);

        // ---- scene (the game's thread)
        template<class Fn> auto with_world(Fn&& fn)
        {
            std::lock_guard<std::mutex> lk(mtx);
            return fn(m_world);
        }
        bool scene_ready();

        // ---- echo
        Err reflections_start(const EchoSettings& s);
        void reflections_stop();
        void set_reflections_volume(float v) { m_echo_volume.store(v); }
        void set_reverb_mode(int mode) { m_reverb_mode.store(mode); }
        bool reverb_info(int& kind, float times[3], int& runs);

        // ---- probes
        int32_t probes_add(ProbesPtr p);
        ProbesPtr probes_get(int32_t id);
        // Runs fn(probes) under the lock if the set exists and may be changed
        template<class Fn> Err change_probes(int32_t id, Fn&& fn)
        {
            if (!m_running) return NotInitialized;
            std::lock_guard<std::mutex> lk(mtx);
            auto it = m_probes.find(id);
            if (it == m_probes.end()) return InvalidHandle;
            if (it->second->in_use || it->second->baking) return Busy;
            return fn(*it->second);
        }
        int32_t probes_create();
        Err probes_use(int32_t id, bool on);
        Err probes_destroy(int32_t id);
        Err bake(int32_t id, const BakeSettings& s, gm::wire::GMFunction progress, gm::wire::GMFunction done);
        void bake_cancel();
        Err probes_save(int32_t id, const std::string& path);
        int32_t probes_load(const void* data, size_t size);

        // ---- listener
        void listener_position(Vec3 p);
        void listener_orientation(Vec3 fwd, Vec3 up);

        // ---- hrtf
        int32_t hrtf_load_sofa(const std::string& path, float volume, bool normalize);
        Err hrtf_set(int32_t id);
        int32_t hrtf_get() const { return m_hrtf_current; }
        Err hrtf_destroy(int32_t id);

        // ---- sounds
        int32_t sound_add(SoundPtr s);
        SoundPtr sound_get(int32_t id);
        Err sound_destroy(int32_t id);
        int sound_count();

        // Decoding (does not need the engine lock). Returns nullptr + error text on failure.
        SoundPtr decode_file(const std::string& path, Err& err);
        SoundPtr decode_memory(const void* data, size_t size, Err& err);
        SoundPtr from_pcm(const void* data, uint64_t frames, int channels, int rate, bool f32, Err& err);

        // ---- sources
        int32_t source_create(int32_t sound);
        Err source_destroy(int32_t id);
        // Runs fn(source) under the lock. Returns InvalidHandle when the id is unknown.
        template<class Fn> Err with_source(int32_t id, Fn&& fn)
        {
            if (!m_running) return NotInitialized;
            std::lock_guard<std::mutex> lk(mtx);
            auto it = m_sources.find(id);
            if (it == m_sources.end()) return InvalidHandle;
            fn(*it->second);
            return Ok;
        }

        int sample_rate() const { return m_set.sample_rate; }

        std::mutex mtx;

    private:
        Engine() = default;

        bool create_source_objects(Source& s);
        void free_source_objects(Source& s);
        IPLHRTF current_hrtf();

        // audio
        static void data_callback(void* device, void* out, const void* in, uint32_t frames);
        void render(float* out, uint32_t frames);
        void render_block();
        Err open_device(int index);
        void close_device();

        // simulation
        void sim_loop();
        void sim_step();
        void fill_inputs(IPLSimulationInputs& in, const SourceDesc& d, LinearRange& linear) const;
        IPLCoordinateSpace3 listener_space() const;

        // echo
        void echo_loop();
        bool echo_step();                  // false: nothing had moved, so nothing was done
        void echo_bury();                  // frees what nobody uses any more
        std::shared_ptr<SourceEcho> make_source_echo(const std::shared_ptr<Echo>& e);
        void bake_run(ProbesPtr p, BakeSettings s, SceneCopy scene, gm::wire::GMFunction progress, gm::wire::GMFunction done);

        IPLVector3 to_ipl(Vec3 v) const { return m_world.frame.to_ipl(v); }   // world -> Steam Audio (meters, right-handed)

        Settings m_set;
        std::atomic<bool> m_running{false};
        std::atomic<bool> m_paused{false};
        std::atomic<float> m_master{1.0f};

        std::mutex m_err_mtx;
        std::string m_error;

        // Steam Audio
        IPLContext m_ctx = nullptr;
        IPLAudioSettings m_audio{};
        IPLSimulator m_sim = nullptr;
        SceneSide m_side;                  // simulation thread
        std::atomic<uint64_t> m_side_version{0};
        IPLHRTF m_default_hrtf = nullptr;
        std::unordered_map<int32_t, Hrtf> m_hrtfs;
        int32_t m_hrtf_current = 0;
        int32_t m_next_hrtf = 1;

        // world (guarded by mtx)
        World m_world;
        Vec3 m_lis_pos;
        Vec3 m_lis_fwd{0, 0, 1};
        Vec3 m_lis_up{0, 1, 0};

        std::unordered_map<int32_t, SoundPtr> m_sounds;
        int32_t m_next_sound = 1;
        std::unordered_map<int32_t, std::unique_ptr<Source>> m_sources;
        int32_t m_next_source = 1;
        std::vector<std::unique_ptr<Source>> m_dead;   // destroyed sources waiting for the sim thread to release

        // echo (guarded by mtx, except where the structs say otherwise)
        std::shared_ptr<Echo> m_echo;
        std::vector<std::shared_ptr<Echo>> m_echoes;             // every one that still exists
        std::vector<std::shared_ptr<SourceEcho>> m_source_echoes;
        std::atomic<float> m_echo_volume{1.0f};
        std::atomic<int> m_reverb_mode{1};                       // SteamAudioReflections
        std::atomic<uint64_t> m_echo_version{0};                 // the version of the walls it uses
        std::thread m_echo_thread;
        std::atomic<double> m_echo_rate{0}, m_echo_ms{0}, m_sim_ms{0};
        double m_echo_due = 0;                                   // offline: samples until the next run

        std::unordered_map<int32_t, ProbesPtr> m_probes;
        int32_t m_next_probes = 1;
        uint64_t m_probes_version = 1;                           // grows when the sets in use change
        std::thread m_bake_thread;
        std::atomic<bool> m_baking{false}, m_bake_cancel{false};

        // device (miniaudio objects are opaque here; see sa_engine.cpp)
        struct Device;
        std::unique_ptr<Device> m_dev;
        std::vector<float> m_block;      // interleaved stereo, frame_size frames
        uint32_t m_block_pos = 0;        // frames of m_block already handed out
        std::atomic<int> m_underruns{0};
        std::atomic<uint64_t> m_blocks_done{0};
        std::atomic<double> m_dsp_load{0};

        // scratch for the audio thread
        std::vector<float> m_mono, m_direct, m_left, m_right, m_stereo_tmp, m_dry;

        // simulation thread
        std::thread m_sim_thread;
        std::atomic<bool> m_sim_quit{false};
        std::mutex m_sim_mtx;
        std::condition_variable m_sim_cv;
        std::atomic<double> m_sim_rate{0};
    };
}
