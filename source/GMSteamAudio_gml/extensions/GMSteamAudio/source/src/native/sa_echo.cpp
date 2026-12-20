// GMSteamAudio: echo and paths (the echo thread), probes and baking, and rendering without a device.
#include "sa_engine.h"

#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstring>

namespace sa
{
    using Clock = std::chrono::steady_clock;

    // ------------------------------------------------------------------------------------------------------------------
    // Objects
    // ------------------------------------------------------------------------------------------------------------------

    void Widener::create(int rate)
    {
        // milliseconds; different and without common factors, so the ears never hear the same thing
        static const float ms[2][3] = {{3.1f, 8.3f, 13.9f}, {4.3f, 7.1f, 15.7f}};
        for (int e = 0; e < 2; ++e)
            for (int i = 0; i < 3; ++i) s[e][i].buf.assign((size_t)std::max(1.0f, ms[e][i] * (float)rate / 1000.0f), 0.0f);
    }

    void Widener::run(float* l, float* r, int n)
    {
        float* ch[2] = {l, r};
        for (int e = 0; e < 2; ++e)
            for (Stage& st : s[e])
                for (int i = 0; i < n; ++i)
                {
                    const float g = 0.55f, x = ch[e][i], d = st.buf[st.at];
                    const float y = d - g * x;
                    st.buf[st.at] = x + g * y;
                    if (++st.at == st.buf.size()) st.at = 0;
                    ch[e][i] = y;
                }
    }

    Echo::~Echo()
    {
        if (listener)
        {
            iplSourceRemove(listener, sim);
            iplSourceRelease(&listener);
        }
        if (sim) for (ProbesPtr& p : probes) iplSimulatorRemoveProbeBatch(sim, p->batch);
        if (sim) iplSimulatorRelease(&sim);
        side.destroy();
        if (reverb) iplReflectionEffectRelease(&reverb);
        if (mixer) iplReflectionMixerRelease(&mixer);
        if (decode) iplAmbisonicsDecodeEffectRelease(&decode);
    }

    SourceEcho::~SourceEcho()
    {
        if (sim)
        {
            if (added) iplSourceRemove(sim, echo->sim);
            iplSourceRelease(&sim);
        }
        if (fx) iplReflectionEffectRelease(&fx);
        if (path) iplPathEffectRelease(&path);
    }

    static IPLReflectionEffectSettings effect_settings(const Echo& e)
    {
        IPLReflectionEffectSettings rs{};
        rs.type = e.type;
        rs.irSize = e.ir_size;
        rs.numChannels = e.channels;
        return rs;
    }

    // ------------------------------------------------------------------------------------------------------------------
    // Start / stop (the game's thread)
    // ------------------------------------------------------------------------------------------------------------------

    Err Engine::reflections_start(const EchoSettings& s)
    {
        if (!m_running) return NotInitialized;
        auto e = std::make_shared<Echo>();
        e->set = s;
        e->type = s.kind == 1 ? IPL_REFLECTIONEFFECTTYPE_PARAMETRIC : s.kind == 2 ? IPL_REFLECTIONEFFECTTYPE_HYBRID : IPL_REFLECTIONEFFECTTYPE_CONVOLUTION;
        e->channels = (s.order + 1) * (s.order + 1);
        e->ir_size = (int)std::ceil(s.duration * (float)m_set.sample_rate);

        IPLSimulationSettings sim{};
        sim.flags = (IPLSimulationFlags)(IPL_SIMULATIONFLAGS_REFLECTIONS | IPL_SIMULATIONFLAGS_PATHING);
        sim.sceneType = IPL_SCENETYPE_DEFAULT;
        sim.reflectionType = e->type;
        sim.maxNumOcclusionSamples = 16;
        sim.maxNumRays = s.rays;
        sim.numDiffuseSamples = 1024;
        sim.maxDuration = s.duration;
        sim.maxOrder = s.order;
        sim.maxNumSources = s.max_sources + 1;
        sim.numThreads = s.threads;
        sim.rayBatchSize = 1;
        sim.numVisSamples = 4;
        sim.samplingRate = m_set.sample_rate;
        sim.frameSize = m_set.frame_size;
        if (iplSimulatorCreate(m_ctx, &sim, &e->sim) != IPL_STATUS_SUCCESS || !e->side.create(m_ctx))
        {
            set_error("can't create the echo simulator");
            return SdkFailed;
        }
        iplSimulatorSetScene(e->sim, e->side.scene());

        IPLSourceSettings ss{};
        ss.flags = IPL_SIMULATIONFLAGS_REFLECTIONS;
        IPLReflectionEffectSettings rs = effect_settings(*e);
        IPLAmbisonicsDecodeEffectSettings ds{};
        ds.speakerLayout.type = IPL_SPEAKERLAYOUTTYPE_STEREO;
        ds.hrtf = m_default_hrtf;
        ds.maxOrder = s.order;
        bool ok = iplSourceCreate(e->sim, &ss, &e->listener) == IPL_STATUS_SUCCESS;
        if (ok) iplSourceAdd(e->listener, e->sim);
        ok = ok && iplReflectionEffectCreate(m_ctx, &m_audio, &rs, &e->reverb) == IPL_STATUS_SUCCESS;
        ok = ok && iplAmbisonicsDecodeEffectCreate(m_ctx, &m_audio, &ds, &e->decode) == IPL_STATUS_SUCCESS;
        if (ok && e->type == IPL_REFLECTIONEFFECTTYPE_CONVOLUTION)
            ok = iplReflectionMixerCreate(m_ctx, &m_audio, &rs, &e->mixer) == IPL_STATUS_SUCCESS;
        if (!ok)
        {
            set_error("can't create the echo effects");
            return SdkFailed;
        }
        const size_t n = (size_t)m_set.frame_size;
        e->bus.assign(n * (size_t)e->channels, 0.0f);
        e->tmp.assign(n * (size_t)e->channels, 0.0f);
        e->send.assign(n, 0.0f);
        e->wide.create(m_set.sample_rate);
        {
            std::lock_guard<std::mutex> lk(mtx);
            m_echoes.push_back(e);
            m_echo = e;
            m_echo_version = 0;
        }
        m_echo_due = 0;
        if (!m_set.offline && !m_echo_thread.joinable()) m_echo_thread = std::thread([this] { echo_loop(); });
        return Ok;
    }

    void Engine::reflections_stop()
    {
        std::lock_guard<std::mutex> lk(mtx);
        m_echo.reset();      // the echo thread frees it when the audio thread has let go of it
    }

    bool Engine::reverb_info(int& kind, float times[3], int& runs)
    {
        std::lock_guard<std::mutex> lk(mtx);
        if (!m_echo) return false;
        kind = m_echo->set.kind;
        runs = m_echo->runs;
        for (int b = 0; b < 3; ++b)
            times[b] = m_echo->reverb_ok && m_echo->type != IPL_REFLECTIONEFFECTTYPE_CONVOLUTION ? m_echo->reverb_params.reverbTimes[b] : 0.0f;
        return true;
    }

    bool Engine::scene_ready()
    {
        std::lock_guard<std::mutex> lk(mtx);
        return m_running && m_side_version == m_world.version && (!m_echo || m_echo_version == m_world.version);
    }

    // ------------------------------------------------------------------------------------------------------------------
    // Echo thread
    // ------------------------------------------------------------------------------------------------------------------

    void Engine::echo_loop()
    {
        auto window = Clock::now();
        int runs = 0;
        while (!m_sim_quit)
        {
            const auto t0 = Clock::now();
            if (echo_step())
            {
                ++runs;
                m_echo_ms = std::chrono::duration<double, std::milli>(Clock::now() - t0).count();
            }
            const double secs = std::chrono::duration<double>(Clock::now() - window).count();
            if (secs >= 1.0)
            {
                m_echo_rate = runs / secs;
                runs = 0;
                window = Clock::now();
            }
            float rate = 20.0f;
            {
                std::lock_guard<std::mutex> lk(mtx);
                if (m_echo) rate = m_echo->set.rate;
            }
            const auto next = t0 + std::chrono::microseconds((int64_t)(1e6f / rate));
            std::unique_lock<std::mutex> lk(m_sim_mtx);
            m_sim_cv.wait_until(lk, std::max(next, Clock::now() + std::chrono::milliseconds(1)), [this] { return m_sim_quit.load(); });
        }
    }

    void Engine::echo_bury()
    {
        std::vector<std::shared_ptr<SourceEcho>> dead_sources;
        std::vector<std::shared_ptr<Echo>> dead;
        {
            std::lock_guard<std::mutex> lk(mtx);
            for (size_t i = 0; i < m_source_echoes.size();)
            {
                if (m_source_echoes[i].use_count() > 1) { ++i; continue; }
                dead_sources.push_back(std::move(m_source_echoes[i]));
                m_source_echoes.erase(m_source_echoes.begin() + (std::ptrdiff_t)i);
            }
            for (size_t i = 0; i < m_echoes.size();)
            {
                if (m_echoes[i].use_count() > 1) { ++i; continue; }
                dead.push_back(std::move(m_echoes[i]));
                m_echoes.erase(m_echoes.begin() + (std::ptrdiff_t)i);
            }
        }
        std::atomic_thread_fence(std::memory_order_acquire);
        for (auto& s : dead_sources) s->echo->commit = true;
    }   // freed here, on this thread, outside the lock

    std::shared_ptr<SourceEcho> Engine::make_source_echo(const std::shared_ptr<Echo>& e)
    {
        auto se = std::make_shared<SourceEcho>();
        se->echo = e;
        IPLSourceSettings ss{};
        ss.flags = (IPLSimulationFlags)(IPL_SIMULATIONFLAGS_REFLECTIONS | IPL_SIMULATIONFLAGS_PATHING);
        if (iplSourceCreate(e->sim, &ss, &se->sim) != IPL_STATUS_SUCCESS) return nullptr;
        IPLReflectionEffectSettings rs = effect_settings(*e);
        if (iplReflectionEffectCreate(m_ctx, &m_audio, &rs, &se->fx) != IPL_STATUS_SUCCESS) return nullptr;
        IPLPathEffectSettings ps{};
        ps.maxOrder = e->set.order;
        ps.spatialize = IPL_TRUE;
        ps.speakerLayout.type = IPL_SPEAKERLAYOUTTYPE_STEREO;
        ps.hrtf = m_default_hrtf;
        if (iplPathEffectCreate(m_ctx, &m_audio, &ps, &se->path) != IPL_STATUS_SUCCESS) return nullptr;
        iplSourceAdd(se->sim, e->sim);
        se->added = true;
        e->commit = true;
        return se;
    }

    bool Engine::echo_step()
    {
        echo_bury();

        std::shared_ptr<Echo> e;
        std::vector<int32_t> need;
        {
            std::lock_guard<std::mutex> lk(mtx);
            if (!m_running) return false;
            e = m_echo;
            int have = 0;
            for (auto& kv : m_sources)
            {
                Source& s = *kv.second;
                if (s.echo && s.echo->echo != e) s.echo.reset();
                const bool wants = e && (s.d.refl_mode != 0 || s.d.pathing);
                if (s.echo && !wants && s.echo->idle) s.echo.reset();
                if (s.echo) ++have;
                else if (wants) need.push_back(kv.first);
            }
            for (auto& s : m_dead) if (s->echo && s->echo->echo != e) s->echo.reset();
            if (!e) return false;
            const int room = std::max(0, e->set.max_sources - have);
            std::sort(need.begin(), need.end());
            if ((int)need.size() > room) need.resize((size_t)room);
        }
        for (int32_t id : need)
        {
            std::shared_ptr<SourceEcho> se = make_source_echo(e);
            if (!se) { set_error("can't create the echo of a source"); break; }
            std::lock_guard<std::mutex> lk(mtx);
            m_source_echoes.push_back(se);
            auto it = m_sources.find(id);
            if (it != m_sources.end()) it->second->echo = se;
        }

        struct Work
        {
            std::shared_ptr<SourceEcho> se;
            IPLSimulationInputs in;
            bool refl, path;
        };
        std::vector<Work> work;
        std::vector<float> inputs;                  // everything that decides the result
        std::vector<ProbesPtr> probes;
        SceneCopy walls;
        bool new_walls = false;
        Vec3 ears;
        IPLSimulationSharedInputs shared{};
        IPLSimulationInputs me{};
        bool me_on = false;
        static IPLDeviationModel deviation{IPL_DEVIATIONTYPE_DEFAULT, nullptr, nullptr};
        const EchoSettings& set = e->set;
        auto common = [&](IPLSimulationInputs& in)
        {
            for (float& r : in.reverbScale) r = 1.0f;
            in.hybridReverbTransitionTime = std::min(1.0f, set.duration * 0.5f);
            in.hybridReverbOverlapPercent = 0.25f;
            in.visRadius = 0.5f;
            in.visThreshold = 0.1f;
            in.visRange = 50.0f;
            in.pathingOrder = set.order;
            in.enableValidation = IPL_TRUE;
            in.findAlternatePaths = IPL_TRUE;
            in.deviationModel = &deviation;
        };
        {
            std::lock_guard<std::mutex> lk(mtx);
            if (m_world.version != e->side.version())
            {
                walls = m_world.snapshot();
                new_walls = true;
            }
            shared.listener = listener_space();
            const IPLVector3 at = shared.listener.origin;
            ears = {m_lis_pos.x * m_world.frame.units, m_lis_pos.y * m_world.frame.units, m_lis_pos.z * m_world.frame.units};
            inputs = {at.x, at.y, at.z, (float)m_reverb_mode.load(), (float)m_probes_version};

            for (auto& kv : m_probes) if (kv.second->in_use) probes.push_back(kv.second);
            ProbesPtr paths;
            bool reverb_probes = false;
            for (const ProbesPtr& p : probes)
            {
                if (p->baked_pathing && !paths) paths = p;
                reverb_probes = reverb_probes || p->baked_reverb;
            }

            SourceDesc plain;                       // the listener's echo: a source that stands where the listener is
            static LinearRange unused;
            plain.pos = m_lis_pos;
            fill_inputs(me, plain, unused);
            common(me);
            me.flags = IPL_SIMULATIONFLAGS_REFLECTIONS;
            const int mode = m_reverb_mode.load();
            me_on = mode == 1 || (mode == 2 && reverb_probes);
            if (mode == 2)
            {
                me.baked = IPL_TRUE;
                me.bakedDataIdentifier = reverb_layer();
            }
            if (!me_on) me.flags = (IPLSimulationFlags)0;

            for (auto& kv : m_sources)
            {
                Source& s = *kv.second;
                if (!s.echo || s.echo->echo != e) continue;
                Work w{};
                w.se = s.echo;
                fill_inputs(w.in, s.d, s.echo->linear);
                common(w.in);
                int flags = 0;
                if (s.d.refl_mode == 1) flags |= IPL_SIMULATIONFLAGS_REFLECTIONS;
                if (s.d.refl_mode == 2)
                {
                    // the nearest place whose echo was baked
                    float best = 1e30f;
                    for (const ProbesPtr& p : probes)
                        for (int i = 0; i < p->baked_sources; ++i)
                        {
                            const IPLSphere& c = p->sources[(size_t)i];
                            const IPLVector3& o = w.in.source.origin;
                            const float dx = c.center.x - o.x, dy = c.center.y - o.y, dz = c.center.z - o.z;
                            const float d = std::sqrt(dx * dx + dy * dy + dz * dz);
                            if (d > c.radius || d >= best) continue;
                            best = d;
                            w.in.baked = IPL_TRUE;
                            w.in.bakedDataIdentifier = source_layer(c.center);
                            flags |= IPL_SIMULATIONFLAGS_REFLECTIONS;
                        }
                }
                w.refl = flags != 0;
                w.path = s.d.pathing && paths;
                if (w.path)
                {
                    flags |= IPL_SIMULATIONFLAGS_PATHING;
                    w.in.pathingProbes = paths->batch;
                }
                w.in.flags = (IPLSimulationFlags)flags;
                const IPLVector3& o = w.in.source.origin;
                const IPLVector3& a = w.in.source.ahead;
                for (float v : {(float)kv.first, (float)flags, (float)s.d.refl_mode, o.x, o.y, o.z, a.x, a.y, a.z, s.d.dipole_weight, s.d.dipole_power,
                                (float)s.d.dist_model, s.d.min_dist, s.d.max_dist, s.d.air_coeffs[0], s.d.air_coeffs[1], s.d.air_coeffs[2], s.d.air_custom ? 1.0f : 0.0f})
                    inputs.push_back(v);
                work.push_back(std::move(w));
            }
        }

        // ---- the walls and the probes
        if (new_walls && e->side.sync(walls)) e->commit = true;
        if (e->type == IPL_REFLECTIONEFFECTTYPE_PARAMETRIC)
        {
            if (new_walls) e->room.walls(walls);
            bool moved = inputs.size() < 3 || e->last_inputs.size() < 3;
            for (size_t i = 0; !moved && i < 3; ++i) moved = std::fabs(inputs[i] - e->last_inputs[i]) >= 0.01f;
            if (moved) e->room.again();
            e->room.step(ears);
            // a room of 2700 cubic meters needs no change: measured against the convolution of the same rooms
            const float gain = std::sqrt(2700.0f / std::max(8.0f, e->room.volume()));
            std::lock_guard<std::mutex> lk(mtx);
            e->room_gain = gain;
        }
        const bool walls_moved = e->commit;
        if (probes != e->probes)
        {
            for (ProbesPtr& p : e->probes) iplSimulatorRemoveProbeBatch(e->sim, p->batch);
            for (ProbesPtr& p : probes) iplSimulatorAddProbeBatch(e->sim, p->batch);
            e->probes = probes;
            e->commit = true;
        }
        m_echo_version = e->side.version();

        // ---- nothing to do when nothing has moved more than a centimeter
        bool same = !walls_moved && !e->commit && inputs.size() == e->last_inputs.size();
        for (size_t i = 0; same && i < inputs.size(); ++i) same = std::fabs(inputs[i] - e->last_inputs[i]) < 0.01f;
        if (same && e->still >= 1) return false;
        e->still = same ? e->still + 1 : 0;
        if (!same) e->last_inputs = inputs;

        if (e->commit) iplSimulatorCommit(e->sim);
        e->commit = false;

        shared.numRays = set.rays;
        shared.numBounces = set.bounces;
        shared.duration = set.duration;
        shared.order = set.order;
        shared.irradianceMinDistance = 1.0f;
        const IPLSimulationFlags both = (IPLSimulationFlags)(IPL_SIMULATIONFLAGS_REFLECTIONS | IPL_SIMULATIONFLAGS_PATHING);
        iplSimulatorSetSharedInputs(e->sim, both, &shared);
        iplSourceSetInputs(e->listener, IPL_SIMULATIONFLAGS_REFLECTIONS, &me);
        bool refl = me_on, path = false;
        for (Work& w : work)
        {
            iplSourceSetInputs(w.se->sim, both, &w.in);
            refl = refl || w.refl;
            path = path || w.path;
        }
        if (refl) iplSimulatorRunReflections(e->sim);
        if (path) iplSimulatorRunPathing(e->sim);

        {
            std::lock_guard<std::mutex> lk(mtx);
            auto finish = [&](IPLReflectionEffectParams& p)
            {
                p.type = e->type;
                p.numChannels = e->channels;
                p.irSize = e->ir_size;
            };
            if (me_on)
            {
                IPLSimulationOutputs o{};
                iplSourceGetOutputs(e->listener, IPL_SIMULATIONFLAGS_REFLECTIONS, &o);
                e->reverb_params = o.reflections;
                finish(e->reverb_params);
            }
            e->reverb_ok = me_on;
            for (Work& w : work)
            {
                IPLSimulationOutputs o{};
                iplSourceGetOutputs(w.se->sim, both, &o);
                if (w.refl)
                {
                    w.se->params = o.reflections;
                    finish(w.se->params);
                }
                w.se->refl_ok = w.refl;
                if (w.path && o.pathing.shCoeffs)
                {
                    for (int b = 0; b < 3; ++b) w.se->path_eq[b] = o.pathing.eqCoeffs[b];
                    for (int c = 0; c < e->channels; ++c) w.se->path_sh[c] = o.pathing.shCoeffs[c];
                }
                w.se->path_ok = w.path;
            }
            ++e->runs;
        }
        return true;
    }

    // ------------------------------------------------------------------------------------------------------------------
    // Rendering without a device
    // ------------------------------------------------------------------------------------------------------------------

    Err Engine::render_offline(float* out, uint32_t frames)
    {
        if (!m_running) return NotInitialized;
        if (!m_set.offline) return Unsupported;
        render(out, frames);
        return Ok;
    }

    // ------------------------------------------------------------------------------------------------------------------
    // Probes
    // ------------------------------------------------------------------------------------------------------------------

    int32_t Engine::probes_add(ProbesPtr p)
    {
        std::lock_guard<std::mutex> lk(mtx);
        const int32_t id = m_next_probes++;
        m_probes[id] = std::move(p);
        return id;
    }

    int32_t Engine::probes_create()
    {
        if (!m_running) return NotInitialized;
        auto p = std::make_shared<Probes>();
        if (iplProbeBatchCreate(m_ctx, &p->batch) != IPL_STATUS_SUCCESS) { p->batch = nullptr; set_error("can't create the probes"); return SdkFailed; }
        {
            std::lock_guard<std::mutex> lk(mtx);
            p->frame = m_world.frame;
        }
        return probes_add(std::move(p));
    }

    ProbesPtr Engine::probes_get(int32_t id)
    {
        std::lock_guard<std::mutex> lk(mtx);
        auto it = m_probes.find(id);
        return it == m_probes.end() ? nullptr : it->second;
    }

    Err Engine::probes_use(int32_t id, bool on)
    {
        if (!m_running) return NotInitialized;
        std::lock_guard<std::mutex> lk(mtx);
        auto it = m_probes.find(id);
        if (it == m_probes.end()) return InvalidHandle;
        Probes& p = *it->second;
        if (p.baking) return Busy;
        if (on && !p.baked_reverb && !p.baked_pathing && p.baked_sources == 0) return InvalidArgument;
        if (p.in_use != on) ++m_probes_version;
        p.in_use = on;
        return Ok;
    }

    Err Engine::probes_destroy(int32_t id)
    {
        if (!m_running) return NotInitialized;
        std::lock_guard<std::mutex> lk(mtx);
        auto it = m_probes.find(id);
        if (it == m_probes.end()) return InvalidHandle;
        if (it->second->baking) return Busy;
        if (it->second->in_use) ++m_probes_version;
        m_probes.erase(it);     // the echo thread keeps it until its next run
        return Ok;
    }

    Err Engine::bake(int32_t id, const BakeSettings& s, gm::wire::GMFunction progress, gm::wire::GMFunction done)
    {
        if (!m_running) return NotInitialized;
        if (m_baking) return Busy;
        if (m_bake_thread.joinable()) m_bake_thread.join();   // the last one, already finished
        ProbesPtr p;
        SceneCopy scene;
        {
            std::lock_guard<std::mutex> lk(mtx);
            auto it = m_probes.find(id);
            if (it == m_probes.end()) return InvalidHandle;
            p = it->second;
            if (p->in_use) return Busy;
            if (p->points.empty()) return InvalidArgument;
            p->baking = true;
            scene = m_world.snapshot();
        }
        m_baking = true;
        m_bake_cancel = false;
        m_bake_thread = std::thread([this, p, s, scene, progress, done] { bake_run(p, s, scene, progress, done); });
        return Ok;
    }

    void Engine::bake_cancel()
    {
        if (!m_baking) return;
        m_bake_cancel = true;
        iplReflectionsBakerCancelBake(m_ctx);
        iplPathBakerCancelBake(m_ctx);
    }

    namespace
    {
        struct Progress
        {
            gm::wire::GMFunction call;
            std::atomic<bool>* cancel;
            IPLContext ctx;
            int part = 0, parts = 1;
            float last = -1.0f;
            Clock::time_point when{};
        };

        void IPLCALL bake_progress(IPLfloat32 v, void* user)
        {
            Progress& p = *static_cast<Progress*>(user);
            if (*p.cancel) { iplReflectionsBakerCancelBake(p.ctx); iplPathBakerCancelBake(p.ctx); return; }
            const float all = ((float)p.part + std::clamp(v, 0.0f, 1.0f)) / (float)p.parts;
            const auto now = Clock::now();
            if (!p.call || all <= p.last || now - p.when < std::chrono::milliseconds(100)) return;
            p.last = all;
            p.when = now;
            p.call.call((double)all);
        }
    }

    void Engine::bake_run(ProbesPtr p, BakeSettings s, SceneCopy scene, gm::wire::GMFunction progress, gm::wire::GMFunction done)
    {
        int32_t result = Ok;
        SceneSide side;
        Progress pr;
        pr.call = progress;
        pr.cancel = &m_bake_cancel;
        pr.ctx = m_ctx;
        pr.parts = (s.reverb ? 1 : 0) + (s.pathing ? 1 : 0) + (int)p->sources.size();
        const int threads = s.threads > 0 ? s.threads : std::max(1, (int)std::thread::hardware_concurrency() / 2);
        bool reverb = false, pathing = false;
        int sources = 0;
        if (!side.create(m_ctx)) { result = SdkFailed; set_error("can't copy the walls for the bake"); }
        else
        {
            side.sync(scene);
            if (p->dirty) iplProbeBatchCommit(p->batch);
            p->dirty = false;

            IPLReflectionsBakeParams rp{};
            rp.scene = side.scene();
            rp.probeBatch = p->batch;
            rp.sceneType = IPL_SCENETYPE_DEFAULT;
            rp.bakeFlags = (IPLReflectionsBakeFlags)(IPL_REFLECTIONSBAKEFLAGS_BAKECONVOLUTION | IPL_REFLECTIONSBAKEFLAGS_BAKEPARAMETRIC);
            rp.numRays = s.rays;
            rp.numDiffuseSamples = 1024;
            rp.numBounces = s.bounces;
            rp.simulatedDuration = s.duration;
            rp.savedDuration = s.duration;
            rp.order = s.order;
            rp.numThreads = threads;
            rp.rayBatchSize = 1;
            rp.irradianceMinDistance = 1.0f;
            rp.bakeBatchSize = 1;
            if (s.reverb && !m_bake_cancel)
            {
                rp.identifier = reverb_layer();
                iplReflectionsBakerBake(m_ctx, &rp, bake_progress, &pr);
                ++pr.part;
                reverb = true;
            }
            for (size_t i = 0; i < p->sources.size() && !m_bake_cancel; ++i)
            {
                rp.identifier = source_layer(p->sources[i].center);
                iplReflectionsBakerBake(m_ctx, &rp, bake_progress, &pr);
                ++pr.part;
                ++sources;
            }
            if (s.pathing && !m_bake_cancel)
            {
                IPLPathBakeParams bp{};
                bp.scene = side.scene();
                bp.probeBatch = p->batch;
                bp.identifier = pathing_layer();
                bp.numSamples = 4;
                bp.radius = 0.5f;
                bp.threshold = 0.1f;
                bp.visRange = s.sight_range;
                bp.pathRange = s.path_range;
                bp.numThreads = threads;
                iplPathBakerBake(m_ctx, &bp, bake_progress, &pr);
                pathing = true;
            }
        }
        side.destroy();
        if (m_bake_cancel && result == Ok)
        {
            result = Busy;
            set_error("the bake was cancelled");
        }
        {
            std::lock_guard<std::mutex> lk(mtx);
            p->baking = false;
            p->frame = scene.frame;
            p->baked_reverb = result == Ok && reverb;
            p->baked_sources = result == Ok ? sources : 0;
            p->baked_pathing = result == Ok && pathing;
        }
        m_baking = false;
        if (done) done.call(result);
    }

    Err Engine::probes_save(int32_t id, const std::string& path)
    {
        if (!m_running) return NotInitialized;
        ProbesPtr p;
        {
            std::lock_guard<std::mutex> lk(mtx);
            auto it = m_probes.find(id);
            if (it == m_probes.end()) return InvalidHandle;
            p = it->second;
            if (p->baking) return Busy;
        }
        if (!p->baked_reverb && !p->baked_pathing && p->baked_sources == 0) { set_error("these probes hold no data: bake them first"); return InvalidArgument; }
        const std::string data = probes_pack(m_ctx, *p);
        if (data.empty()) { set_error("can't pack the probes"); return SdkFailed; }
        if (!write_file(path, data)) { set_error("can't write the file: " + path); return FileNotFound; }
        return Ok;
    }

    int32_t Engine::probes_load(const void* data, size_t size)
    {
        if (!m_running) return NotInitialized;
        std::string why;
        ProbesPtr p = probes_unpack(m_ctx, data, size, why);
        if (!p) { set_error(why); return DecodeFailed; }
        return probes_add(std::move(p));
    }
}
