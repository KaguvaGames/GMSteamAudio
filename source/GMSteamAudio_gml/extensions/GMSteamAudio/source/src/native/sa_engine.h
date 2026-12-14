// GMSteamAudio engine: miniaudio output + Steam Audio rendering + a simulation thread.
//
// Threads:
//  - game thread: the GML API (GMSteamAudio_native.cpp). Changes source state under Engine::mtx.
//  - audio thread (miniaudio callback): renders blocks of frame_size samples. Takes Engine::mtx once per block to
//    copy what it needs, renders without it, writes play cursors back under it.
//  - simulation thread: runs Steam Audio's simulator (direct paths) ~60 times a second and stores each source's
//    direct-effect parameters for the audio thread. It also fires end-of-sound callbacks (never the audio thread).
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

    struct Vec3
    {
        float x = 0, y = 0, z = 0;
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
        float distance = 0.0f;       // world units
        Vec3 dir{0, 0, 1};           // listener space: x right, y up, z ahead
        bool valid = false;
    };

    // Linear distance model range in meters (Steam Audio calls back into it from the simulation thread)
    struct LinearRange
    {
        float min_m = 1, max_m = 100;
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
    };

    struct Stats
    {
        int sample_rate = 0, frame_size = 0, sources = 0, sources_playing = 0, sounds = 0, underruns = 0;
        double dsp_load = 0, latency_ms = 0, simulation_rate = 0;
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

        IPLVector3 to_ipl(Vec3 v) const;   // world -> Steam Audio (meters, right-handed)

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
        IPLScene m_scene = nullptr;
        IPLHRTF m_default_hrtf = nullptr;
        std::unordered_map<int32_t, Hrtf> m_hrtfs;
        int32_t m_hrtf_current = 0;
        int32_t m_next_hrtf = 1;

        // world (guarded by mtx)
        float m_units = 1.0f;
        bool m_left_handed = true;
        Vec3 m_lis_pos;
        Vec3 m_lis_fwd{0, 0, 1};
        Vec3 m_lis_up{0, 1, 0};

        std::unordered_map<int32_t, SoundPtr> m_sounds;
        int32_t m_next_sound = 1;
        std::unordered_map<int32_t, std::unique_ptr<Source>> m_sources;
        int32_t m_next_source = 1;
        std::vector<std::unique_ptr<Source>> m_dead;   // destroyed sources waiting for the sim thread to release

        // device (miniaudio objects are opaque here; see sa_engine.cpp)
        struct Device;
        std::unique_ptr<Device> m_dev;
        std::vector<float> m_block;      // interleaved stereo, frame_size frames
        uint32_t m_block_pos = 0;        // frames of m_block already handed out
        std::atomic<int> m_underruns{0};
        std::atomic<uint64_t> m_blocks_done{0};
        std::atomic<double> m_dsp_load{0};

        // scratch for the audio thread
        std::vector<float> m_mono, m_direct, m_left, m_right, m_stereo_tmp;

        // simulation thread
        std::thread m_sim_thread;
        std::atomic<bool> m_sim_quit{false};
        std::mutex m_sim_mtx;
        std::condition_variable m_sim_cv;
        std::atomic<double> m_sim_rate{0};
    };
}
