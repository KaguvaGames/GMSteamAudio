#include "sa_engine.h"

#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdio>
#include <cstring>

#include "miniaudio.h"

#ifdef __ANDROID__
#include <android/asset_manager.h>
#include <android/asset_manager_jni.h>
#include <jni.h>

namespace
{
    AAssetManager* g_assets = nullptr;
    std::string g_folder; // the app's own folder, with a slash at the end

    // An included file. Igor makes their names lower-case; working_directory is "assets/" on Android
    bool read_asset(const std::string& path, std::string& out)
    {
        if (!g_assets || path.empty() || path[0] == '/') return false;
        std::string low = path;
        for (char& c : low) if (c >= 'A' && c <= 'Z') c = char(c - 'A' + 'a');
        const bool prefixed = low.compare(0, 7, "assets/") == 0;
        for (const std::string& name : {path, low, prefixed ? path.substr(7) : path, prefixed ? low.substr(7) : low})
        {
            AAsset* a = AAssetManager_open(g_assets, name.c_str(), AASSET_MODE_STREAMING);
            if (!a) continue;
            out.resize((size_t)AAsset_getLength64(a));
            size_t done = 0;
            while (done < out.size())
            {
                const int n = AAsset_read(a, &out[done], out.size() - done);
                if (n <= 0) break;
                done += (size_t)n;
            }
            AAsset_close(a);
            if (done == out.size() && done > 0) return true;
        }
        return false;
    }
}

// AndroidSource/Java/SteamAudioFiles.java calls this when the game starts
extern "C" JNIEXPORT void JNICALL Java_com_kaguva_steamaudio_SteamAudioFiles_nativeAttach(JNIEnv* env, jclass, jobject assets, jstring folder)
{
    if (g_assets) return;
    if (const char* c = env->GetStringUTFChars(folder, nullptr))
    {
        g_folder = std::string(c) + "/";
        env->ReleaseStringUTFChars(folder, c);
    }
    g_assets = AAssetManager_fromJava(env, env->NewGlobalRef(assets)); // the reference keeps it alive
}
#endif

#ifdef _WIN32
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#include <windows.h>
#endif

namespace sa
{
    static std::FILE* open_file(const std::string& path, const char* mode)
    {
#ifdef _WIN32
        auto wide = [](const std::string& s)
        {
            const int n = MultiByteToWideChar(CP_UTF8, 0, s.c_str(), -1, nullptr, 0);
            std::wstring w((size_t)std::max(n, 1), L'\0');
            MultiByteToWideChar(CP_UTF8, 0, s.c_str(), -1, &w[0], n);
            return w;
        };
        return _wfopen(wide(path).c_str(), wide(mode).c_str());
#else
        return std::fopen(path.c_str(), mode);
#endif
    }

    static std::string lower_name(std::string path)
    {
        const size_t slash = path.find_last_of('/');
        for (size_t i = slash == std::string::npos ? 0 : slash + 1; i < path.size(); ++i)
            if (path[i] >= 'A' && path[i] <= 'Z') path[i] = char(path[i] - 'A' + 'a');
        return path;
    }

    // A whole file. Android: relative names are looked for in the save area, then in the included files. Linux and iOS:
    // GameMaker ships included files with lower-case names
    bool read_file(const std::string& path, std::string& out)
    {
        std::FILE* f = nullptr;
#ifdef __ANDROID__
        if (!path.empty() && path[0] != '/')
        {
            if (!g_folder.empty()) f = open_file(g_folder + path, "rb");
            if (!f && read_asset(path, out)) return true;
        }
#endif
        if (!f) f = open_file(path, "rb");
        if (!f) f = open_file(lower_name(path), "rb");
        if (!f) return false;
        out.clear();
        char chunk[65536];
        for (size_t got; (got = std::fread(chunk, 1, sizeof(chunk), f)) > 0;) out.append(chunk, got);
        const bool ok = std::ferror(f) == 0;
        std::fclose(f);
        return ok;
    }

    bool write_file(const std::string& path, const std::string& data)
    {
        std::string full = path;
#ifdef __ANDROID__
        if (!path.empty() && path[0] != '/') full = g_folder + path;
#endif
        std::FILE* f = open_file(full, "wb");
        if (!f) return false;
        const bool ok = std::fwrite(data.data(), 1, data.size(), f) == data.size();
        return std::fclose(f) == 0 && ok;
    }

    // ------------------------------------------------------------------------------------------------------------------
    // Small helpers
    // ------------------------------------------------------------------------------------------------------------------

    static Vec3 cross(Vec3 a, Vec3 b)
    {
        return {a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x};
    }

    static float len(Vec3 a) { return std::sqrt(a.x * a.x + a.y * a.y + a.z * a.z); }

    static Vec3 norm(Vec3 a, Vec3 fallback)
    {
        float l = len(a);
        if (!(l > 1e-9f)) return fallback;
        return {a.x / l, a.y / l, a.z / l};
    }

    static IPLVector3 ipl(Vec3 v) { return IPLVector3{v.x, v.y, v.z}; }

    // A coordinate space from forward and up (already in Steam Audio's right-handed space)
    static IPLCoordinateSpace3 make_space(IPLVector3 origin, Vec3 fwd, Vec3 up)
    {
        Vec3 f = norm(fwd, {0, 0, -1});
        Vec3 u = norm(up, {0, 1, 0});
        Vec3 r = norm(cross(f, u), {1, 0, 0});
        u = norm(cross(r, f), u);   // make up exactly perpendicular to forward
        IPLCoordinateSpace3 cs{};
        cs.right = ipl(r);
        cs.up = ipl(u);
        cs.ahead = ipl(f);
        cs.origin = origin;
        return cs;
    }

    static void IPLCALL log_cb(IPLLogLevel level, const char* message)
    {
        if (level == IPL_LOGLEVEL_ERROR || level == IPL_LOGLEVEL_WARNING)
            fprintf(stderr, "[GMSteamAudio] Steam Audio: %s\n", message ? message : "");
    }

    // Linear distance model, used through Steam Audio's callback model. userData: the source's LinearRange.
    static float IPLCALL linear_attenuation(IPLfloat32 distance, void* user)
    {
        const LinearRange* r = static_cast<const LinearRange*>(user);
        if (distance <= r->min_m) return 1.0f;
        if (distance >= r->max_m || r->max_m <= r->min_m) return 0.0f;
        return 1.0f - (distance - r->min_m) / (r->max_m - r->min_m);
    }

    // ------------------------------------------------------------------------------------------------------------------
    // Device wrapper (miniaudio)
    // ------------------------------------------------------------------------------------------------------------------

    struct Engine::Device
    {
        ma_context ctx{};
        bool ctx_ok = false;
        ma_device dev{};
        bool dev_ok = false;
        std::vector<ma_device_info> playback;
    };

    Engine& Engine::get()
    {
        static Engine e;
        return e;
    }

    void Engine::set_error(const std::string& e)
    {
        std::lock_guard<std::mutex> lk(m_err_mtx);
        m_error = e;
    }

    std::string Engine::last_error()
    {
        std::lock_guard<std::mutex> lk(m_err_mtx);
        return m_error;
    }

    void Engine::clear_error()
    {
        std::lock_guard<std::mutex> lk(m_err_mtx);
        m_error.clear();
    }

    // ------------------------------------------------------------------------------------------------------------------
    // Init / shutdown
    // ------------------------------------------------------------------------------------------------------------------

    Err Engine::init(const Settings& s)
    {
        if (m_running) { set_error("already initialized"); return AlreadyInitialized; }
        clear_error();

        m_set = s;
        if (m_set.sample_rate < 8000 || m_set.sample_rate > 192000) m_set.sample_rate = 48000;
        if (m_set.frame_size != 256 && m_set.frame_size != 512 && m_set.frame_size != 1024 && m_set.frame_size != 2048)
            m_set.frame_size = 512;
        if (m_set.max_sources < 1) m_set.max_sources = 64;

        // ---- Steam Audio context, HRTF, empty scene, simulator
        IPLContextSettings cs{};
        cs.version = STEAMAUDIO_VERSION;
        cs.logCallback = log_cb;
        cs.simdLevel = IPL_SIMDLEVEL_AVX2;
        if (iplContextCreate(&cs, &m_ctx) != IPL_STATUS_SUCCESS)
        {
            set_error("iplContextCreate failed");
            return SdkFailed;
        }

        m_audio.samplingRate = m_set.sample_rate;
        m_audio.frameSize = m_set.frame_size;

        IPLHRTFSettings hs{};
        hs.type = IPL_HRTFTYPE_DEFAULT;
        hs.volume = 1.0f;
        hs.normType = IPL_HRTFNORMTYPE_NONE;
        if (iplHRTFCreate(m_ctx, &m_audio, &hs, &m_default_hrtf) != IPL_STATUS_SUCCESS)
        {
            set_error("iplHRTFCreate (default) failed");
            shutdown();
            return SdkFailed;
        }

        if (!m_side.create(m_ctx))
        {
            set_error("iplSceneCreate failed");
            shutdown();
            return SdkFailed;
        }

        IPLSimulationSettings sim{};
        sim.flags = IPL_SIMULATIONFLAGS_DIRECT;
        sim.sceneType = IPL_SCENETYPE_DEFAULT;
        sim.reflectionType = IPL_REFLECTIONEFFECTTYPE_CONVOLUTION;
        sim.maxNumOcclusionSamples = kMaxOcclusionSamples;
        sim.maxNumSources = m_set.max_sources;
        sim.numThreads = 1;
        sim.samplingRate = m_set.sample_rate;
        sim.frameSize = m_set.frame_size;
        if (iplSimulatorCreate(m_ctx, &sim, &m_sim) != IPL_STATUS_SUCCESS)
        {
            set_error("iplSimulatorCreate failed");
            shutdown();
            return SdkFailed;
        }
        iplSimulatorSetScene(m_sim, m_side.scene());
        iplSimulatorCommit(m_sim);

        // ---- scratch buffers
        const size_t n = (size_t)m_set.frame_size;
        m_block.assign(n * 2, 0.0f);
        m_block_pos = (uint32_t)n;   // empty: the first callback renders one
        m_mono.assign(n, 0.0f);
        m_direct.assign(n, 0.0f);
        m_left.assign(n, 0.0f);
        m_right.assign(n, 0.0f);
        m_stereo_tmp.assign(n * 2, 0.0f);
        m_dry.assign(n, 0.0f);
        m_echo_due = 0;

        if (m_set.offline)
        {
            m_running = true;
            return Ok;
        }

        // ---- device
        m_dev = std::make_unique<Device>();
        ma_context_config ctx_cfg = ma_context_config_init();
        // iOS: GameMaker owns the app's audio session. miniaudio would switch it to recording, and turn it off when closed
        ctx_cfg.coreaudio.sessionCategory = ma_ios_session_category_none;
        ctx_cfg.coreaudio.noAudioSessionActivate = MA_TRUE;
        ctx_cfg.coreaudio.noAudioSessionDeactivate = MA_TRUE;
        if (ma_context_init(nullptr, 0, &ctx_cfg, &m_dev->ctx) != MA_SUCCESS)
        {
            set_error("audio: no audio backend");
            shutdown();
            return DeviceFailed;
        }
        m_dev->ctx_ok = true;

        m_running = true;   // the device callback and API calls need this from here on
        Err e = open_device(m_set.device);
        if (e != Ok)
        {
            shutdown();
            return e;
        }

        m_sim_quit = false;
        m_sim_thread = std::thread([this] { sim_loop(); });
        return Ok;
    }

    void Engine::shutdown()
    {
        m_running = false;
        m_sim_quit = true;
        bake_cancel();
        m_sim_cv.notify_all();
        if (m_bake_thread.joinable()) m_bake_thread.join();
        if (m_echo_thread.joinable()) m_echo_thread.join();
        if (m_sim_thread.joinable()) m_sim_thread.join();

        if (m_dev)
        {
            close_device();
            if (m_dev->ctx_ok) ma_context_uninit(&m_dev->ctx);
            m_dev.reset();
        }

        // Nothing else runs now: free everything
        std::vector<gm::wire::GMFunction> drop;   // callbacks are released outside the lock
        {
            std::lock_guard<std::mutex> lk(mtx);
            for (auto& kv : m_sources)
            {
                drop.push_back(kv.second->d.end_cb);
                free_source_objects(*kv.second);
            }
            m_sources.clear();
            for (auto& s : m_dead) free_source_objects(*s);
            m_dead.clear();
            m_sounds.clear();
            m_next_source = 1;
            m_next_sound = 1;
            m_echo.reset();
            m_probes.clear();
            m_next_probes = 1;
            m_world.clear();
        }
        drop.clear();
        echo_bury();      // the sources' echoes...
        echo_bury();      // ...and then what they belonged to
        m_echo_volume = 1.0f;
        m_reverb_mode = 1;
        m_echo_rate = 0;
        m_echo_ms = 0;
        m_sim_ms = 0;

        for (auto& kv : m_hrtfs) if (kv.second.h) iplHRTFRelease(&kv.second.h);
        m_hrtfs.clear();
        m_hrtf_current = 0;
        if (m_default_hrtf) iplHRTFRelease(&m_default_hrtf);
        if (m_sim) iplSimulatorRelease(&m_sim);
        m_side.destroy();
        if (m_ctx) iplContextRelease(&m_ctx);

        m_underruns = 0;
        m_dsp_load = 0;
        m_sim_rate = 0;
    }

    // ------------------------------------------------------------------------------------------------------------------
    // Device
    // ------------------------------------------------------------------------------------------------------------------

    Err Engine::open_device(int index)
    {
        ma_device_info* infos = nullptr;
        ma_uint32 count = 0;
        m_dev->playback.clear();
        if (ma_context_get_devices(&m_dev->ctx, &infos, &count, nullptr, nullptr) == MA_SUCCESS)
            m_dev->playback.assign(infos, infos + count);

        ma_device_config dc = ma_device_config_init(ma_device_type_playback);
        dc.playback.format = ma_format_f32;
        dc.playback.channels = 2;
        dc.sampleRate = (ma_uint32)m_set.sample_rate;
        dc.periodSizeInFrames = (ma_uint32)m_set.frame_size;
        dc.performanceProfile = ma_performance_profile_low_latency;
        dc.dataCallback = [](ma_device* d, void* out, const void* in, ma_uint32 frames)
        {
            Engine::data_callback(d, out, in, frames);
        };
        dc.pUserData = this;
        if (index >= 0 && index < (int)m_dev->playback.size())
            dc.playback.pDeviceID = &m_dev->playback[(size_t)index].id;

        if (ma_device_init(&m_dev->ctx, &dc, &m_dev->dev) != MA_SUCCESS)
        {
            set_error("audio: can't open the output device");
            return DeviceFailed;
        }
        m_dev->dev_ok = true;
        if (ma_device_start(&m_dev->dev) != MA_SUCCESS)
        {
            ma_device_uninit(&m_dev->dev);
            m_dev->dev_ok = false;
            set_error("audio: can't start the output device");
            return DeviceFailed;
        }
        m_set.device = index;
        return Ok;
    }

    void Engine::close_device()
    {
        if (m_dev && m_dev->dev_ok)
        {
            ma_device_uninit(&m_dev->dev);   // waits for the callback to finish
            m_dev->dev_ok = false;
        }
    }

    int Engine::device_count()
    {
        if (!m_running || !m_dev) return 0;
        ma_device_info* infos = nullptr;
        ma_uint32 count = 0;
        if (ma_context_get_devices(&m_dev->ctx, &infos, &count, nullptr, nullptr) != MA_SUCCESS) return 0;
        m_dev->playback.assign(infos, infos + count);
        return (int)count;
    }

    std::string Engine::device_name(int index)
    {
        if (!m_running || !m_dev) return "";
        if (index < 0 || index >= (int)m_dev->playback.size()) device_count();
        if (index < 0 || index >= (int)m_dev->playback.size()) return "";
        return m_dev->playback[(size_t)index].name;
    }

    Err Engine::device_set(int index)
    {
        if (!m_running) return NotInitialized;
        close_device();
        Err e = open_device(index);
        if (e != Ok && index >= 0) e = open_device(-1);   // fall back to the default device
        return e;
    }

    void Engine::data_callback(void* device, void* out, const void*, uint32_t frames)
    {
        ma_device* d = static_cast<ma_device*>(device);
        Engine* e = static_cast<Engine*>(d->pUserData);
        e->render(static_cast<float*>(out), frames);
    }

    // Hands out `frames` stereo frames, rendering frame_size blocks as needed
    void Engine::render(float* out, uint32_t frames)
    {
        const uint32_t n = (uint32_t)m_set.frame_size;
        while (frames > 0)
        {
            if (m_block_pos >= n)
            {
                if (m_set.offline)
                {
                    // the simulations run here, at the same moments of the sound every time
                    using clock = std::chrono::steady_clock;
                    const auto s0 = clock::now();
                    sim_step();
                    const auto s1 = clock::now();
                    m_sim_ms = m_sim_ms * 0.9 + std::chrono::duration<double, std::milli>(s1 - s0).count() * 0.1;
                    m_echo_due -= (double)n;
                    if (m_echo_due <= 0)
                    {
                        float rate = 10.0f;
                        {
                            std::lock_guard<std::mutex> lk(mtx);
                            if (m_echo) rate = m_echo->set.rate;
                        }
                        if (echo_step()) m_echo_ms = std::chrono::duration<double, std::milli>(clock::now() - s1).count();
                        m_echo_due = (double)m_set.sample_rate / rate;
                    }
                }
                auto t0 = std::chrono::steady_clock::now();
                render_block();
                double used = std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count();
                double budget = (double)n / (double)m_set.sample_rate;
                double load = used / budget;
                m_dsp_load = m_dsp_load * 0.9 + load * 0.1;
                if (load > 1.0) m_underruns++;
                m_block_pos = 0;
            }
            uint32_t take = std::min(frames, n - m_block_pos);
            std::memcpy(out, &m_block[(size_t)m_block_pos * 2], (size_t)take * 2 * sizeof(float));
            out += (size_t)take * 2;
            frames -= take;
            m_block_pos += take;
        }
    }

    // ------------------------------------------------------------------------------------------------------------------
    // Audio rendering (audio thread)
    // ------------------------------------------------------------------------------------------------------------------

    namespace
    {
        struct Snap
        {
            Source* src;
            SoundPtr sound;
            double cursor;
            float pitch;
            bool loop;
            float gain;
            Spatialize spatialize;
            float blend;
            int interp;
            bool apply_dist, apply_air, apply_dir;
            DirectOut out;
            IPLVector3 pos;
            int occlusion, transmission;
            float reverb, refl, path;            // how loud each kind of echo is (0 = off)
            std::shared_ptr<SourceEcho> echo;
            IPLReflectionEffectParams refl_params;
            bool refl_ok, path_ok, tail_only;
            float path_eq[3], path_sh[kMaxChannels];
        };

        void copy_echo(Snap& sn, const Source& s, const std::shared_ptr<Echo>& echo)
        {
            sn.refl_ok = sn.path_ok = false;
            if (!echo || !s.echo || s.echo->echo != echo) { sn.echo.reset(); return; }
            sn.echo = s.echo;
            sn.refl_ok = s.echo->refl_ok;
            sn.refl_params = s.echo->params;
            sn.path_ok = s.echo->path_ok;
            std::memcpy(sn.path_eq, s.echo->path_eq, sizeof(sn.path_eq));
            std::memcpy(sn.path_sh, s.echo->path_sh, sizeof(sn.path_sh));
        }
    }

    // Leaves everything up to 0.7 alone and bends louder sound smoothly towards 1, without a step
    static float soft_limit(float v)
    {
        const float knee = 0.7f, a = std::fabs(v);
        return a <= knee ? v : std::copysign(knee + (1.0f - knee) * std::tanh((a - knee) / (1.0f - knee)), v);
    }

    void Engine::render_block()
    {
        const int n = m_set.frame_size;
        std::fill(m_left.begin(), m_left.end(), 0.0f);
        std::fill(m_right.begin(), m_right.end(), 0.0f);

        // ---- copy what this block needs, under the lock
        static thread_local std::vector<Snap> snaps;
        static thread_local std::vector<Source*> tails;
        snaps.clear();
        tails.clear();
        IPLVector3 lis_pos{}, lis_fwd{}, lis_up{};
        IPLHRTF hrtf = nullptr;
        std::shared_ptr<Echo> echo;
        IPLReflectionEffectParams reverb_params{};
        bool reverb_ok = false;
        float room_gain = 0;
        IPLCoordinateSpace3 lis_space{};
        const bool paused = m_paused.load();
        const float master = m_master.load();
        {
            std::lock_guard<std::mutex> lk(mtx);
            if (!m_running) { std::fill(m_block.begin(), m_block.end(), 0.0f); return; }
            lis_pos = to_ipl(m_lis_pos);
            Vec3 f = m_lis_fwd, u = m_lis_up;
            if (m_world.frame.left_handed) { f.z = -f.z; u.z = -u.z; }
            lis_fwd = ipl(norm(f, {0, 0, -1}));
            lis_up = ipl(norm(u, {0, 1, 0}));
            lis_space = listener_space();
            if (m_echo && !paused)
            {
                echo = m_echo;
                reverb_params = echo->reverb_params;
                reverb_ok = echo->reverb_ok;
                room_gain = echo->room_gain;
            }
            hrtf = current_hrtf();
            if (!paused)
            {
                for (auto& kv : m_sources)
                {
                    Source& s = *kv.second;
                    SourceDesc& d = s.d;
                    if (d.state != State::Playing || !d.sound || d.sound->frames == 0)
                    {
                        if (s.echo && !s.echo->idle) tails.push_back(&s);
                        continue;
                    }
                    // its first simulation run (a few milliseconds away) says how far it is and whether a wall is in the way
                    if (d.spatialize != Spatialize::Off && !s.out.valid) continue;
                    if (d.seek >= 0.0)
                    {
                        d.cursor = std::clamp(d.seek * (double)m_set.sample_rate, 0.0, (double)d.sound->frames);
                        d.seek = -1.0;
                    }
                    Snap sn;
                    sn.src = &s;
                    sn.sound = d.sound;
                    sn.cursor = d.cursor;
                    sn.pitch = d.pitch;
                    sn.loop = d.loop;
                    sn.gain = d.volume * master;
                    sn.spatialize = d.spatialize;
                    sn.blend = d.blend;
                    sn.interp = d.interp;
                    sn.apply_dist = d.dist_model != DistModel::None;
                    sn.apply_air = d.air;
                    sn.apply_dir = d.dipole_weight > 0.0f;
                    sn.out = s.out;
                    sn.pos = to_ipl(d.pos);
                    sn.occlusion = d.occlusion;
                    sn.transmission = d.transmission;
                    sn.reverb = d.reverb;
                    sn.refl = d.refl_mode != 0 ? d.refl_level : 0.0f;
                    sn.path = d.pathing ? d.path_level : 0.0f;
                    sn.tail_only = false;
                    copy_echo(sn, s, echo);
                    snaps.push_back(std::move(sn));
                }
                // stopped or destroyed, but their echo still rings
                for (auto& s : m_dead) if (s->echo && !s->echo->idle) tails.push_back(s.get());
                for (Source* s : tails)
                {
                    Snap sn{};
                    sn.src = s;
                    sn.tail_only = true;
                    copy_echo(sn, *s, echo);
                    if (sn.echo) snaps.push_back(std::move(sn));
                }
            }
        }

        if (echo)
        {
            std::fill(echo->bus.begin(), echo->bus.end(), 0.0f);
            std::fill(echo->send.begin(), echo->send.end(), 0.0f);
        }
        const float echo_volume = m_echo_volume.load();
        const float glide = 1.0f - std::exp(-(float)n / ((float)m_set.sample_rate * 0.03f));
        bool bus_used = false;
        // Parametric: as loud as a room of this size, and silent where nothing comes back (0.1 s is Steam Audio's shortest)
        auto echo_gain = [&](const IPLReflectionEffectParams& p)
        {
            if (!echo || echo->type != IPL_REFLECTIONEFFECTTYPE_PARAMETRIC) return 1.0f;
            const float t = std::max({p.reverbTimes[0], p.reverbTimes[1], p.reverbTimes[2]});
            return room_gain * std::clamp((t - 0.1f) * 20.0f, 0.0f, 1.0f);
        };

        // A source's own echo and paths. in: its plain sound with the volume in it, or nullptr when it has stopped
        auto echo_source = [&](Snap& sn, const float* in, float seen)
        {
            if (!sn.echo || !echo) return;
            SourceEcho& se = *sn.echo;
            const int blocks = (int)std::ceil(echo->set.duration * (float)m_set.sample_rate / (float)n) + 2;
            // the input, gliding to its level
            auto feed = [&](float& level, float target)
            {
                const float a = level, step = (target - a) / (float)n;
                for (int i = 0; i < n; ++i) m_direct[(size_t)i] = in ? in[i] * (a + step * (float)i) : 0.0f;
                const bool sound = in && (a > 0.0f || target > 0.0f);
                level = in ? target : 0.0f;
                return sound;
            };
            float* in_ch[1] = {m_direct.data()};
            IPLAudioBuffer in_buf{1, n, in_ch};
            if (se.fx && sn.refl_ok)
            {
                if (feed(se.level, sn.refl * echo_gain(sn.refl_params))) se.tail = blocks + (int)(std::max({sn.refl_params.reverbTimes[0], sn.refl_params.reverbTimes[1], sn.refl_params.reverbTimes[2], 0.0f}) *
                                                                      (echo->type == IPL_REFLECTIONEFFECTTYPE_CONVOLUTION ? 0.0f : (float)m_set.sample_rate / (float)n));
                if (se.tail > 0)
                {
                    --se.tail;
                    float* out_ch[kMaxChannels];
                    for (int c = 0; c < echo->channels; ++c) out_ch[c] = &echo->tmp[(size_t)c * (size_t)n];
                    IPLAudioBuffer out_buf{echo->channels, n, out_ch};
                    if (!echo->mixer) std::fill(echo->tmp.begin(), echo->tmp.end(), 0.0f);
                    iplReflectionEffectApply(se.fx, &sn.refl_params, &in_buf, &out_buf, echo->mixer);
                    if (!echo->mixer) for (size_t i = 0; i < echo->bus.size(); ++i) echo->bus[i] += echo->tmp[i];
                    bus_used = true;
                }
            }
            if (se.path && sn.path_ok)
            {
                // where the source is in plain sight, the direct sound is already there
                if (feed(se.path_gain, sn.path * (1.0f - seen))) se.path_tail = 8;
                if (se.path_tail > 0)
                {
                    --se.path_tail;
                    IPLPathEffectParams pp{};
                    std::memcpy(pp.eqCoeffs, sn.path_eq, sizeof(sn.path_eq));
                    pp.shCoeffs = sn.path_sh;
                    pp.order = echo->set.order;
                    pp.binaural = IPL_TRUE;
                    pp.hrtf = hrtf;
                    pp.listener = lis_space;
                    pp.normalizeEQ = IPL_FALSE;
                    float* st_ch[2] = {m_stereo_tmp.data(), m_stereo_tmp.data() + n};
                    IPLAudioBuffer st_buf{2, n, st_ch};
                    iplPathEffectApply(se.path, &pp, &in_buf, &st_buf);
                    for (int i = 0; i < n; ++i) { m_left[i] += st_ch[0][i]; m_right[i] += st_ch[1][i]; }
                }
            }
            se.idle = se.tail <= 0 && se.path_tail <= 0;
        };

        // ---- render each source without the lock
        for (Snap& sn : snaps)
        {
            Source& s = *sn.src;
            if (sn.tail_only) { echo_source(sn, nullptr, 0.0f); continue; }
            const Sound& snd = *sn.sound;
            const int ch = snd.channels;
            const double frames = (double)snd.frames;
            const bool keep_stereo = (sn.spatialize == Spatialize::Off && ch == 2);
            double cur = sn.cursor;
            bool ended = false;
            int produced = n;

            // read with linear interpolation at `pitch`
            for (int i = 0; i < n; ++i)
            {
                if (cur >= frames)
                {
                    if (sn.loop && frames > 0) cur = std::fmod(cur, frames);
                    else { ended = true; produced = i; break; }
                }
                uint64_t i0 = (uint64_t)cur;
                uint64_t i1 = i0 + 1;
                if (i1 >= snd.frames) i1 = sn.loop ? 0 : i0;
                float t = (float)(cur - (double)i0);
                if (ch == 1)
                {
                    float a = snd.pcm[i0], b = snd.pcm[i1];
                    m_mono[i] = a + (b - a) * t;
                }
                else
                {
                    float la = snd.pcm[i0 * 2], lb = snd.pcm[i1 * 2];
                    float ra = snd.pcm[i0 * 2 + 1], rb = snd.pcm[i1 * 2 + 1];
                    float l = la + (lb - la) * t, r = ra + (rb - ra) * t;
                    if (keep_stereo) { m_stereo_tmp[(size_t)i * 2] = l; m_stereo_tmp[(size_t)i * 2 + 1] = r; }
                    m_mono[i] = 0.5f * (l + r);
                }
                cur += sn.pitch;
            }
            for (int i = produced; i < n; ++i)
            {
                m_mono[i] = 0.0f;
                m_stereo_tmp[(size_t)i * 2] = 0.0f;
                m_stereo_tmp[(size_t)i * 2 + 1] = 0.0f;
            }

            // gain ramp across the block (no zipper noise on per-frame volume changes)
            float g0 = s.fresh ? sn.gain : s.gain_prev;
            float g1 = sn.gain;
            s.gain_prev = g1;
            const bool started = s.fresh;
            s.fresh = false;
            const float gstep = (g1 - g0) / (float)n;

            // what goes into the listener's echo: its level glides too
            const float send0 = started ? sn.reverb : s.send_prev, send1 = sn.reverb;
            s.send_prev = send1;
            const bool sends = echo && (send0 > 0.0f || send1 > 0.0f);
            auto send = [&](const float* from)
            {
                for (int i = 0; i < n; ++i)
                    echo->send[(size_t)i] += from[i] * (g0 + gstep * (float)i) * (send0 + (send1 - send0) * (float)i / (float)n);
                echo->reverb_tail = -1;      // sound came in
            };
            float seen = 1.0f;
            if (sn.echo) for (int i = 0; i < n; ++i) m_dry[(size_t)i] = m_mono[i] * (g0 + gstep * (float)i);

            if (sn.spatialize == Spatialize::Off)
            {
                if (sends) send(m_mono.data());
                for (int i = 0; i < n; ++i)
                {
                    float g = g0 + gstep * (float)i;
                    if (keep_stereo)
                    {
                        m_left[i] += m_stereo_tmp[(size_t)i * 2] * g;
                        m_right[i] += m_stereo_tmp[(size_t)i * 2 + 1] * g;
                    }
                    else
                    {
                        m_left[i] += m_mono[i] * g;
                        m_right[i] += m_mono[i] * g;
                    }
                }
            }
            else
            {
                // direct path: distance attenuation, air absorption, directivity
                IPLDirectEffectParams dp{};
                int flags = 0;
                if (sn.apply_dist) flags |= IPL_DIRECTEFFECTFLAGS_APPLYDISTANCEATTENUATION;
                if (sn.apply_air) flags |= IPL_DIRECTEFFECTFLAGS_APPLYAIRABSORPTION;
                if (sn.apply_dir) flags |= IPL_DIRECTEFFECTFLAGS_APPLYDIRECTIVITY;
                if (sn.occlusion != 0)
                {
                    flags |= IPL_DIRECTEFFECTFLAGS_APPLYOCCLUSION;
                    if (sn.transmission != 0) flags |= IPL_DIRECTEFFECTFLAGS_APPLYTRANSMISSION;
                }
                dp.flags = (IPLDirectEffectFlags)flags;
                dp.transmissionType = sn.transmission == 2 ? IPL_TRANSMISSIONTYPE_FREQDEPENDENT : IPL_TRANSMISSIONTYPE_FREQINDEPENDENT;
                // a wall that comes or goes is followed in about 30 ms, not in one jump
                const float k = started ? 1.0f : glide;
                s.occ += (sn.out.occlusion - s.occ) * k;
                for (int b = 0; b < 3; ++b) s.trans[b] += (sn.out.transmission[b] - s.trans[b]) * k;
                if (sn.occlusion != 0) seen = s.occ;
                dp.distanceAttenuation = sn.out.valid ? sn.out.distance_attenuation : 1.0f;
                for (int b = 0; b < 3; ++b)
                {
                    dp.airAbsorption[b] = sn.out.valid ? sn.out.air[b] : 1.0f;
                    dp.transmission[b] = s.trans[b];
                }
                dp.directivity = sn.out.valid ? sn.out.directivity : 1.0f;
                dp.occlusion = s.occ;

                float* in_ch[1] = {m_mono.data()};
                float* dir_ch[1] = {m_direct.data()};
                IPLAudioBuffer in_buf{1, n, in_ch};
                IPLAudioBuffer dir_buf{1, n, dir_ch};
                iplDirectEffectApply(s.direct, &dp, &in_buf, &dir_buf);
                if (sends) send(m_direct.data());

                // direction of the source as the listener hears it
                IPLVector3 dir = iplCalculateRelativeDirection(m_ctx, sn.pos, lis_pos, lis_fwd, lis_up);
                if (!(std::fabs(dir.x) + std::fabs(dir.y) + std::fabs(dir.z) > 1e-6f)) dir = IPLVector3{0, 0, -1};

                float* st_ch[2] = {m_stereo_tmp.data(), m_stereo_tmp.data() + n};   // planar L | R
                IPLAudioBuffer st_buf{2, n, st_ch};
                if (sn.spatialize == Spatialize::Binaural)
                {
                    IPLBinauralEffectParams bp{};
                    bp.direction = dir;
                    bp.interpolation = sn.interp == 1 ? IPL_HRTFINTERPOLATION_BILINEAR : IPL_HRTFINTERPOLATION_NEAREST;
                    bp.spatialBlend = std::clamp(sn.blend, 0.0f, 1.0f);
                    bp.hrtf = hrtf;
                    bp.peakDelays = nullptr;
                    iplBinauralEffectApply(s.binaural, &bp, &dir_buf, &st_buf);
                }
                else
                {
                    IPLPanningEffectParams pp{};
                    pp.direction = dir;
                    iplPanningEffectApply(s.panning, &pp, &dir_buf, &st_buf);
                    const float b = std::clamp(sn.blend, 0.0f, 1.0f);
                    if (b < 1.0f)
                    {
                        // unspatialized part: the direct signal in both ears (equal power-ish)
                        const float u = (1.0f - b) * 0.7071f;
                        for (int i = 0; i < n; ++i)
                        {
                            st_ch[0][i] = st_ch[0][i] * b + m_direct[i] * u;
                            st_ch[1][i] = st_ch[1][i] * b + m_direct[i] * u;
                        }
                    }
                }
                for (int i = 0; i < n; ++i)
                {
                    float g = g0 + gstep * (float)i;
                    m_left[i] += st_ch[0][i] * g;
                    m_right[i] += st_ch[1][i] * g;
                }
            }

            echo_source(sn, m_dry.data(), seen);

            // write the cursor back (unless the game seeked / restarted meanwhile)
            {
                std::lock_guard<std::mutex> lk(mtx);
                if (s.d.sound == sn.sound && s.d.seek < 0.0 && s.d.state == State::Playing)
                {
                    if (ended)
                    {
                        s.d.state = State::Stopped;
                        s.d.cursor = 0.0;
                        s.d.ended = true;
                        s.fresh = true;
                    }
                    else
                    {
                        s.d.cursor = cur;
                    }
                }
            }
        }

        snaps.clear();      // lets go of the echoes

        // ---- the listener's echo, and all echo from directions to two ears
        if (echo)
        {
            Echo& e = *echo;
            const int blocks = (int)std::ceil(e.set.duration * (float)m_set.sample_rate / (float)n) + 2;
            if (e.reverb_tail < 0)
                e.reverb_tail = blocks + (e.type == IPL_REFLECTIONEFFECTTYPE_CONVOLUTION ? 0 :
                    (int)(std::max({reverb_params.reverbTimes[0], reverb_params.reverbTimes[1], reverb_params.reverbTimes[2], 0.0f}) * (float)m_set.sample_rate / (float)n));
            float* bus_ch[kMaxChannels];
            for (int c = 0; c < e.channels; ++c) bus_ch[c] = &e.bus[(size_t)c * (size_t)n];
            IPLAudioBuffer bus_buf{e.channels, n, bus_ch};
            if (reverb_ok && e.reverb_tail > 0)
            {
                --e.reverb_tail;
                const float a = e.reverb_gain, b = echo_gain(reverb_params);
                for (int i = 0; i < n; ++i) e.send[(size_t)i] *= a + (b - a) * (float)i / (float)n;
                e.reverb_gain = b;
                float* in_ch[1] = {e.send.data()};
                IPLAudioBuffer in_buf{1, n, in_ch};
                float* out_ch[kMaxChannels];
                for (int c = 0; c < e.channels; ++c) out_ch[c] = &e.tmp[(size_t)c * (size_t)n];
                IPLAudioBuffer out_buf{e.channels, n, out_ch};
                if (!e.mixer) std::fill(e.tmp.begin(), e.tmp.end(), 0.0f);
                iplReflectionEffectApply(e.reverb, &reverb_params, &in_buf, &out_buf, e.mixer);
                if (!e.mixer) for (size_t i = 0; i < e.bus.size(); ++i) e.bus[i] += e.tmp[i];
                bus_used = true;
            }
            if (bus_used) e.bus_tail = 8;
            if (e.bus_tail > 0)
            {
                --e.bus_tail;
                if (e.mixer && bus_used)
                {
                    IPLReflectionEffectParams mp{};
                    mp.type = e.type;
                    mp.numChannels = e.channels;
                    mp.irSize = e.ir_size;
                    iplReflectionMixerApply(e.mixer, &mp, &bus_buf);
                }
                IPLAmbisonicsDecodeEffectParams ap{};
                ap.order = e.set.order;
                ap.hrtf = hrtf;
                ap.orientation = lis_space;
                ap.binaural = IPL_TRUE;
                float* st_ch[2] = {m_stereo_tmp.data(), m_stereo_tmp.data() + n};
                IPLAudioBuffer st_buf{2, n, st_ch};
                iplAmbisonicsDecodeEffectApply(e.decode, &ap, &bus_buf, &st_buf);
                if (e.type == IPL_REFLECTIONEFFECTTYPE_PARAMETRIC) e.wide.run(st_ch[0], st_ch[1], n);
                for (int i = 0; i < n; ++i)
                {
                    m_left[i] += st_ch[0][i] * echo_volume;
                    m_right[i] += st_ch[1][i] * echo_volume;
                }
            }
        }

        // ---- interleave + soft clip
        for (int i = 0; i < n; ++i)
        {
            float l = m_left[i], r = m_right[i];
            l = soft_limit(l);
            r = soft_limit(r);
            m_block[(size_t)i * 2] = l;
            m_block[(size_t)i * 2 + 1] = r;
        }
        m_blocks_done.fetch_add(1);
    }

    // ------------------------------------------------------------------------------------------------------------------
    // Simulation thread
    // ------------------------------------------------------------------------------------------------------------------

    void Engine::sim_loop()
    {
        using clock = std::chrono::steady_clock;
        auto window = clock::now();
        int runs = 0;
        while (!m_sim_quit)
        {
            const auto t0 = clock::now();
            sim_step();
            m_sim_ms = m_sim_ms * 0.9 + std::chrono::duration<double, std::milli>(clock::now() - t0).count() * 0.1;
            ++runs;
            auto now = clock::now();
            double secs = std::chrono::duration<double>(now - window).count();
            if (secs >= 1.0)
            {
                m_sim_rate = runs / secs;
                runs = 0;
                window = now;
            }
            std::unique_lock<std::mutex> lk(m_sim_mtx);
            m_sim_cv.wait_for(lk, std::chrono::milliseconds(16), [this] { return m_sim_quit.load(); });
        }
    }

    void Engine::sim_step()
    {
        struct Work
        {
            Source* s;
            IPLSimulationInputs in;
            float distance;
        };
        static thread_local std::vector<Work> work;
        static thread_local std::vector<std::pair<gm::wire::GMFunction, int32_t>> ended;
        static thread_local std::vector<std::unique_ptr<Source>> to_free;
        work.clear();
        ended.clear();

        bool commit = false, new_walls = false;
        SceneCopy walls;
        IPLSimulationSharedInputs shared{};
        {
            std::lock_guard<std::mutex> lk(mtx);
            if (!m_running) return;

            // finished sounds: callbacks + fire-and-forget sources
            for (auto it = m_sources.begin(); it != m_sources.end();)
            {
                Source& s = *it->second;
                if (s.d.ended)
                {
                    s.d.ended = false;
                    if (s.d.end_cb) ended.emplace_back(s.d.end_cb, s.id);
                    if (s.d.auto_free)
                    {
                        s.dead_at = m_blocks_done.load();
                        m_dead.push_back(std::move(it->second));
                        it = m_sources.erase(it);
                        continue;
                    }
                }
                ++it;
            }

            // destroyed sources: out of the simulator now, freed once the audio thread can't be using them
            const uint64_t done = m_blocks_done.load();
            for (auto it = m_dead.begin(); it != m_dead.end();)
            {
                Source& s = **it;
                if (s.sim_added)
                {
                    iplSourceRemove(s.sim, m_sim);
                    s.sim_added = false;
                    commit = true;
                }
                const bool rings = s.echo && !s.echo->idle && s.echo->echo == m_echo;
                if ((done >= s.dead_at + 2 && !rings) || (!m_set.offline && (!m_dev || !m_dev->dev_ok)))
                {
                    to_free.push_back(std::move(*it));
                    it = m_dead.erase(it);
                }
                else ++it;
            }

            if (m_world.version != m_side.version())
            {
                walls = m_world.snapshot();
                new_walls = true;
            }
            shared.listener = listener_space();

            for (auto& kv : m_sources)
            {
                Source& s = *kv.second;
                if (!s.sim_added)
                {
                    iplSourceAdd(s.sim, m_sim);
                    s.sim_added = true;
                    commit = true;
                }
                const SourceDesc& d = s.d;
                Work w{};
                w.s = &s;
                IPLSimulationInputs& in = w.in;
                in.flags = IPL_SIMULATIONFLAGS_DIRECT;
                fill_inputs(in, d, s.linear);

                Vec3 diff{d.pos.x - m_lis_pos.x, d.pos.y - m_lis_pos.y, d.pos.z - m_lis_pos.z};
                w.distance = len(diff);
                work.push_back(w);
            }
        }

        // free released sources (no lock: nothing references them anymore)
        for (auto& s : to_free) free_source_objects(*s);
        to_free.clear();

        // ---- simulate (only this thread touches the simulator)
        if (new_walls)
        {
            if (m_side.sync(walls)) commit = true;
        }
        if (commit) iplSimulatorCommit(m_sim);
        iplSimulatorSetSharedInputs(m_sim, IPL_SIMULATIONFLAGS_DIRECT, &shared);
        for (Work& w : work) iplSourceSetInputs(w.s->sim, IPL_SIMULATIONFLAGS_DIRECT, &w.in);
        if (!work.empty()) iplSimulatorRunDirect(m_sim);

        {
            std::lock_guard<std::mutex> lk(mtx);
            for (Work& w : work)
            {
                IPLSimulationOutputs o{};
                iplSourceGetOutputs(w.s->sim, IPL_SIMULATIONFLAGS_DIRECT, &o);
                DirectOut& out = w.s->out;
                out.distance_attenuation = o.direct.distanceAttenuation;
                for (int b = 0; b < 3; ++b) out.air[b] = o.direct.airAbsorption[b];
                out.directivity = o.direct.directivity;
                out.occlusion = std::clamp(o.direct.occlusion, 0.0f, 1.0f);
                for (int b = 0; b < 3; ++b) out.transmission[b] = std::clamp(o.direct.transmission[b], 0.0f, 1.0f);
                out.distance = w.distance;
                IPLVector3 dir = iplCalculateRelativeDirection(m_ctx, w.in.source.origin, shared.listener.origin,
                                                               shared.listener.ahead, shared.listener.up);
                // Steam Audio's listener space looks down -z: report z as "ahead"
                out.dir = Vec3{dir.x, dir.y, -dir.z};
                out.valid = true;
            }
        }

        m_side_version = m_side.version();

        // ---- callbacks, outside every lock
        for (auto& e : ended) e.first.call(e.second);
        ended.clear();
    }

    IPLCoordinateSpace3 Engine::listener_space() const
    {
        Vec3 f = m_lis_fwd, u = m_lis_up;
        if (m_world.frame.left_handed) { f.z = -f.z; u.z = -u.z; }
        return make_space(to_ipl(m_lis_pos), f, u);
    }

    // What both simulators need to know about a source
    void Engine::fill_inputs(IPLSimulationInputs& in, const SourceDesc& d, LinearRange& linear) const
    {
        const float u = m_world.frame.units;
        int flags = IPL_DIRECTSIMULATIONFLAGS_DISTANCEATTENUATION | IPL_DIRECTSIMULATIONFLAGS_AIRABSORPTION | IPL_DIRECTSIMULATIONFLAGS_DIRECTIVITY;
        if (d.occlusion != 0)
        {
            flags |= IPL_DIRECTSIMULATIONFLAGS_OCCLUSION;
            if (d.transmission != 0) flags |= IPL_DIRECTSIMULATIONFLAGS_TRANSMISSION;
        }
        in.directFlags = (IPLDirectSimulationFlags)flags;
        in.occlusionType = d.occlusion == 2 ? IPL_OCCLUSIONTYPE_VOLUMETRIC : IPL_OCCLUSIONTYPE_RAYCAST;
        in.occlusionRadius = d.occlusion_radius * u;
        in.numOcclusionSamples = d.occlusion_samples;
        in.numTransmissionRays = d.max_walls * 2 + 1;    // Steam Audio counts surfaces, from both ends in turn

        Vec3 f = d.fwd, up = d.up;
        if (m_world.frame.left_handed) { f.z = -f.z; up.z = -up.z; }
        in.source = make_space(to_ipl(d.pos), f, up);

        switch (d.dist_model)
        {
        case DistModel::Inverse:
            in.distanceAttenuationModel.type = IPL_DISTANCEATTENUATIONTYPE_INVERSEDISTANCE;
            in.distanceAttenuationModel.minDistance = std::max(0.001f, d.min_dist * u);
            break;
        case DistModel::Linear:
            linear.min_m = d.min_dist * u;
            linear.max_m = d.max_dist * u;
            in.distanceAttenuationModel.type = IPL_DISTANCEATTENUATIONTYPE_CALLBACK;
            in.distanceAttenuationModel.callback = linear_attenuation;
            in.distanceAttenuationModel.userData = &linear;
            in.distanceAttenuationModel.dirty = IPL_TRUE;
            break;
        default:
            in.distanceAttenuationModel.type = IPL_DISTANCEATTENUATIONTYPE_DEFAULT;
            break;
        }

        if (d.air_custom)
        {
            in.airAbsorptionModel.type = IPL_AIRABSORPTIONTYPE_EXPONENTIAL;
            for (int b = 0; b < 3; ++b) in.airAbsorptionModel.coefficients[b] = d.air_coeffs[b];
        }
        else
        {
            in.airAbsorptionModel.type = IPL_AIRABSORPTIONTYPE_DEFAULT;
        }

        in.directivity.dipoleWeight = std::clamp(d.dipole_weight, 0.0f, 1.0f);
        in.directivity.dipolePower = std::max(0.0f, d.dipole_power);
    }

    // ------------------------------------------------------------------------------------------------------------------
    // World
    // ------------------------------------------------------------------------------------------------------------------

    void Engine::set_units(float meters_per_unit)
    {
        std::lock_guard<std::mutex> lk(mtx);
        const float u = meters_per_unit > 0.0f ? meters_per_unit : 1.0f;
        if (u != m_world.frame.units) ++m_world.version;
        m_world.frame.units = u;
    }

    void Engine::set_left_handed(bool lh)
    {
        std::lock_guard<std::mutex> lk(mtx);
        if (lh != m_world.frame.left_handed) ++m_world.version;
        m_world.frame.left_handed = lh;
    }

    void Engine::listener_position(Vec3 p)
    {
        std::lock_guard<std::mutex> lk(mtx);
        m_lis_pos = p;
    }

    void Engine::listener_orientation(Vec3 fwd, Vec3 up)
    {
        std::lock_guard<std::mutex> lk(mtx);
        m_lis_fwd = fwd;
        m_lis_up = up;
    }

    Stats Engine::stats()
    {
        Stats st;
        if (!m_running) return st;
        st.sample_rate = m_set.sample_rate;
        st.frame_size = m_set.frame_size;
        {
            std::lock_guard<std::mutex> lk(mtx);
            st.sources = (int)m_sources.size();
            for (auto& kv : m_sources) if (kv.second->d.state == State::Playing) st.sources_playing++;
            st.sounds = (int)m_sounds.size();
            st.meshes = (int)m_world.meshes.size();
            st.triangles = m_world.triangles();
        }
        st.dsp_load = m_dsp_load.load();
        st.underruns = m_underruns.load();
        double period = (double)m_set.frame_size;
        if (m_dev && m_dev->dev_ok) period += (double)m_dev->dev.playback.internalPeriodSizeInFrames * m_dev->dev.playback.internalPeriods;
        st.latency_ms = period * 1000.0 / (double)m_set.sample_rate;
        st.simulation_rate = m_sim_rate.load();
        st.simulation_ms = m_sim_ms.load();
        st.echo_ms = m_echo_ms.load();
        st.echo_rate = m_echo_rate.load();
        return st;
    }

    // ------------------------------------------------------------------------------------------------------------------
    // HRTF
    // ------------------------------------------------------------------------------------------------------------------

    IPLHRTF Engine::current_hrtf()
    {
        if (m_hrtf_current != 0)
        {
            auto it = m_hrtfs.find(m_hrtf_current);
            if (it != m_hrtfs.end() && it->second.h) return it->second.h;
        }
        return m_default_hrtf;
    }

    int32_t Engine::hrtf_load_sofa(const std::string& path, float volume, bool normalize)
    {
        if (!m_running) return NotInitialized;
        IPLHRTFSettings hs{};
        hs.type = IPL_HRTFTYPE_SOFA;
        hs.sofaFileName = path.c_str();
        hs.volume = volume > 0.0f ? volume : 1.0f;
        hs.normType = normalize ? IPL_HRTFNORMTYPE_RMS : IPL_HRTFNORMTYPE_NONE;
        IPLHRTF h = nullptr;
        if (iplHRTFCreate(m_ctx, &m_audio, &hs, &h) != IPL_STATUS_SUCCESS || !h)
        {
            set_error("can't load the SOFA file: " + path);
            return FileNotFound;
        }
        std::lock_guard<std::mutex> lk(mtx);
        int32_t id = m_next_hrtf++;
        m_hrtfs[id].h = h;
        return id;
    }

    Err Engine::hrtf_set(int32_t id)
    {
        if (!m_running) return NotInitialized;
        std::lock_guard<std::mutex> lk(mtx);
        if (id != 0 && m_hrtfs.find(id) == m_hrtfs.end()) return InvalidHandle;
        m_hrtf_current = id;
        return Ok;
    }

    Err Engine::hrtf_destroy(int32_t id)
    {
        if (!m_running) return NotInitialized;
        IPLHRTF h = nullptr;
        {
            std::lock_guard<std::mutex> lk(mtx);
            auto it = m_hrtfs.find(id);
            if (it == m_hrtfs.end()) return InvalidHandle;
            h = it->second.h;
            m_hrtfs.erase(it);
            if (m_hrtf_current == id) m_hrtf_current = 0;
        }
        // the audio thread may still be inside a block that uses it: wait for two blocks
        uint64_t target = m_blocks_done.load() + 2;
        for (int i = 0; i < 200 && m_blocks_done.load() < target && m_dev && m_dev->dev_ok; ++i)
            std::this_thread::sleep_for(std::chrono::milliseconds(2));
        if (h) iplHRTFRelease(&h);
        return Ok;
    }

    // ------------------------------------------------------------------------------------------------------------------
    // Sounds
    // ------------------------------------------------------------------------------------------------------------------

    int32_t Engine::sound_add(SoundPtr s)
    {
        std::lock_guard<std::mutex> lk(mtx);
        int32_t id = m_next_sound++;
        m_sounds[id] = std::move(s);
        return id;
    }

    SoundPtr Engine::sound_get(int32_t id)
    {
        std::lock_guard<std::mutex> lk(mtx);
        auto it = m_sounds.find(id);
        return it == m_sounds.end() ? nullptr : it->second;
    }

    Err Engine::sound_destroy(int32_t id)
    {
        if (!m_running) return NotInitialized;
        std::lock_guard<std::mutex> lk(mtx);
        auto it = m_sounds.find(id);
        if (it == m_sounds.end()) return InvalidHandle;
        for (auto& kv : m_sources)
        {
            if (kv.second->d.sound == it->second)
            {
                kv.second->d.sound = nullptr;
                kv.second->d.state = State::Stopped;
                kv.second->d.cursor = 0.0;
            }
        }
        m_sounds.erase(it);   // a block in flight keeps its own reference
        return Ok;
    }

    int Engine::sound_count()
    {
        std::lock_guard<std::mutex> lk(mtx);
        return (int)m_sounds.size();
    }

    static SoundPtr decode_all(ma_decoder& dec, Err& err)
    {
        auto snd = std::make_shared<Sound>();
        snd->channels = (int)dec.outputChannels;
        ma_uint64 total = 0;
        if (ma_decoder_get_length_in_pcm_frames(&dec, &total) == MA_SUCCESS && total > 0)
            snd->pcm.reserve((size_t)total * (size_t)snd->channels);
        float chunk[4096 * 2];
        const ma_uint64 chunk_frames = 4096;
        for (int guard = 0; guard < 1 << 20; ++guard)
        {
            ma_uint64 got = 0;
            ma_result r = ma_decoder_read_pcm_frames(&dec, chunk, chunk_frames, &got);
            if (got > 0) snd->pcm.insert(snd->pcm.end(), chunk, chunk + (size_t)got * (size_t)snd->channels);
            if (r != MA_SUCCESS || got < chunk_frames) break;
        }
        snd->frames = snd->pcm.size() / (size_t)snd->channels;
        if (snd->frames == 0) { err = DecodeFailed; return nullptr; }
        err = Ok;
        return snd;
    }

    SoundPtr Engine::decode_file(const std::string& path, Err& err)
    {
        if (!m_running) { err = NotInitialized; return nullptr; }
#ifdef __ANDROID__
        // relative names: the save area first (as GameMaker does), then the included files
        if (!path.empty() && path[0] != '/' && !g_folder.empty())
        {
            if (std::FILE* f = std::fopen((g_folder + path).c_str(), "rb")) { std::fclose(f); return decode_file(g_folder + path, err); }
            std::string bytes;
            if (read_asset(path, bytes)) return decode_memory(bytes.data(), bytes.size(), err);
        }
#endif
        for (int pass = 0; pass < 2; ++pass)
        {
            ma_decoder_config cfg = ma_decoder_config_init(ma_format_f32, pass == 0 ? 0 : 2, (ma_uint32)m_set.sample_rate);
            ma_decoder dec;
#ifdef _WIN32
            int wn = MultiByteToWideChar(CP_UTF8, 0, path.c_str(), -1, nullptr, 0);
            std::wstring wpath((size_t)std::max(wn, 1), L'\0');
            MultiByteToWideChar(CP_UTF8, 0, path.c_str(), -1, &wpath[0], wn);
            ma_result r = ma_decoder_init_file_w(wpath.c_str(), &cfg, &dec);
#else
            ma_result r = ma_decoder_init_file(path.c_str(), &cfg, &dec);
#ifndef __ANDROID__
            if (r == MA_DOES_NOT_EXIST) // GameMaker ships included files with lower-case names on Linux and iOS
            {
                std::string lower = path;
                const size_t slash = lower.find_last_of('/');
                for (size_t i = slash == std::string::npos ? 0 : slash + 1; i < lower.size(); ++i)
                    if (lower[i] >= 'A' && lower[i] <= 'Z') lower[i] = char(lower[i] - 'A' + 'a');
                if (lower != path) r = ma_decoder_init_file(lower.c_str(), &cfg, &dec);
            }
#endif
#endif
            if (r != MA_SUCCESS)
            {
                err = (r == MA_DOES_NOT_EXIST || r == MA_INVALID_FILE) ? FileNotFound : DecodeFailed;
                set_error((err == FileNotFound ? "file not found: " : "can't decode: ") + path);
                return nullptr;
            }
            if (pass == 0 && dec.outputChannels > 2) { ma_decoder_uninit(&dec); continue; }   // downmix to stereo
            SoundPtr s = decode_all(dec, err);
            ma_decoder_uninit(&dec);
            if (!s) set_error("can't decode: " + path);
            return s;
        }
        err = DecodeFailed;
        return nullptr;
    }

    SoundPtr Engine::decode_memory(const void* data, size_t size, Err& err)
    {
        if (!m_running) { err = NotInitialized; return nullptr; }
        if (!data || size == 0) { err = InvalidArgument; return nullptr; }
        for (int pass = 0; pass < 2; ++pass)
        {
            ma_decoder_config cfg = ma_decoder_config_init(ma_format_f32, pass == 0 ? 0 : 2, (ma_uint32)m_set.sample_rate);
            ma_decoder dec;
            if (ma_decoder_init_memory(data, size, &cfg, &dec) != MA_SUCCESS)
            {
                err = DecodeFailed;
                set_error("can't decode the buffer (WAV, OGG, MP3 or FLAC expected)");
                return nullptr;
            }
            if (pass == 0 && dec.outputChannels > 2) { ma_decoder_uninit(&dec); continue; }
            SoundPtr s = decode_all(dec, err);
            ma_decoder_uninit(&dec);
            return s;
        }
        err = DecodeFailed;
        return nullptr;
    }

    SoundPtr Engine::from_pcm(const void* data, uint64_t frames, int channels, int rate, bool f32, Err& err)
    {
        if (!m_running) { err = NotInitialized; return nullptr; }
        if (!data || frames == 0 || (channels != 1 && channels != 2) || rate < 1000) { err = InvalidArgument; return nullptr; }

        // to float
        std::vector<float> src((size_t)frames * (size_t)channels);
        if (f32) std::memcpy(src.data(), data, src.size() * sizeof(float));
        else
        {
            const int16_t* p = static_cast<const int16_t*>(data);
            for (size_t i = 0; i < src.size(); ++i) src[i] = (float)p[i] / 32768.0f;
        }

        auto snd = std::make_shared<Sound>();
        snd->channels = channels;
        if (rate == m_set.sample_rate)
        {
            snd->pcm = std::move(src);
        }
        else
        {
            ma_resampler_config rc = ma_resampler_config_init(ma_format_f32, (ma_uint32)channels, (ma_uint32)rate,
                                                              (ma_uint32)m_set.sample_rate, ma_resample_algorithm_linear);
            ma_resampler rs;
            if (ma_resampler_init(&rc, nullptr, &rs) != MA_SUCCESS) { err = DecodeFailed; return nullptr; }
            ma_uint64 out_frames = 0;
            ma_resampler_get_expected_output_frame_count(&rs, frames, &out_frames);
            snd->pcm.resize((size_t)(out_frames + 16) * (size_t)channels);
            ma_uint64 in_n = frames, out_n = out_frames + 16;
            ma_resampler_process_pcm_frames(&rs, src.data(), &in_n, snd->pcm.data(), &out_n);
            snd->pcm.resize((size_t)out_n * (size_t)channels);
            ma_resampler_uninit(&rs, nullptr);
        }
        snd->frames = snd->pcm.size() / (size_t)channels;
        if (snd->frames == 0) { err = DecodeFailed; return nullptr; }
        err = Ok;
        return snd;
    }

    // ------------------------------------------------------------------------------------------------------------------
    // Sources
    // ------------------------------------------------------------------------------------------------------------------

    bool Engine::create_source_objects(Source& s)
    {
        IPLSourceSettings ss{};
        ss.flags = IPL_SIMULATIONFLAGS_DIRECT;
        if (iplSourceCreate(m_sim, &ss, &s.sim) != IPL_STATUS_SUCCESS) return false;

        IPLDirectEffectSettings ds{};
        ds.numChannels = 1;
        if (iplDirectEffectCreate(m_ctx, &m_audio, &ds, &s.direct) != IPL_STATUS_SUCCESS) return false;

        IPLBinauralEffectSettings bs{};
        bs.hrtf = m_default_hrtf;
        if (iplBinauralEffectCreate(m_ctx, &m_audio, &bs, &s.binaural) != IPL_STATUS_SUCCESS) return false;

        IPLPanningEffectSettings ps{};
        ps.speakerLayout.type = IPL_SPEAKERLAYOUTTYPE_STEREO;
        if (iplPanningEffectCreate(m_ctx, &m_audio, &ps, &s.panning) != IPL_STATUS_SUCCESS) return false;
        return true;
    }

    void Engine::free_source_objects(Source& s)
    {
        if (s.sim_added && m_sim) { iplSourceRemove(s.sim, m_sim); s.sim_added = false; }
        if (s.sim) iplSourceRelease(&s.sim);
        if (s.direct) iplDirectEffectRelease(&s.direct);
        if (s.binaural) iplBinauralEffectRelease(&s.binaural);
        if (s.panning) iplPanningEffectRelease(&s.panning);
        s.d.end_cb = nullptr;
    }

    int32_t Engine::source_create(int32_t sound)
    {
        if (!m_running) return NotInitialized;
        SoundPtr snd;
        if (sound != 0)
        {
            snd = sound_get(sound);
            if (!snd) { set_error("unknown sound"); return InvalidHandle; }
        }
        auto s = std::make_unique<Source>();
        if (!create_source_objects(*s))
        {
            free_source_objects(*s);
            set_error("can't create the Steam Audio effects for a source");
            return SdkFailed;
        }
        s->d.sound = snd;
        std::lock_guard<std::mutex> lk(mtx);
        if ((int)m_sources.size() >= m_set.max_sources)
        {
            free_source_objects(*s);
            set_error("too many sources (max_sources)");
            return Busy;
        }
        int32_t id = m_next_source++;
        s->id = id;
        m_sources[id] = std::move(s);
        return id;
    }

    Err Engine::source_destroy(int32_t id)
    {
        if (!m_running) return NotInitialized;
        std::lock_guard<std::mutex> lk(mtx);
        auto it = m_sources.find(id);
        if (it == m_sources.end()) return InvalidHandle;
        it->second->d.state = State::Stopped;
        it->second->dead_at = m_blocks_done.load();
        m_dead.push_back(std::move(it->second));
        m_sources.erase(it);
        return Ok;
    }
}
