#include "sa_scene.h"

#include <algorithm>
#include <cmath>
#include <cstring>

namespace sa
{
    // ------------------------------------------------------------------------------------------------------------------
    // Materials: absorption low / mid / high, scattering, transmission low / mid / high.
    // Generic to Stone ("rock") are the values of Steam Audio's documentation. Curtain is ours: a heavy velour curtain in
    // folds swallows about half of the low and most of the higher tones, and blocks little of what goes through it.
    // ------------------------------------------------------------------------------------------------------------------
    static const IPLMaterial kPresets[kPresetMaterials] = {
        {{0.10f, 0.20f, 0.30f}, 0.05f, {0.100f, 0.050f, 0.030f}},   // Generic
        {{0.03f, 0.04f, 0.07f}, 0.05f, {0.015f, 0.015f, 0.015f}},   // Brick
        {{0.05f, 0.07f, 0.08f}, 0.05f, {0.015f, 0.002f, 0.001f}},   // Concrete
        {{0.01f, 0.02f, 0.02f}, 0.05f, {0.060f, 0.044f, 0.011f}},   // Ceramic
        {{0.60f, 0.70f, 0.80f}, 0.05f, {0.031f, 0.012f, 0.008f}},   // Gravel
        {{0.24f, 0.69f, 0.73f}, 0.05f, {0.020f, 0.005f, 0.003f}},   // Carpet
        {{0.06f, 0.03f, 0.02f}, 0.05f, {0.060f, 0.044f, 0.011f}},   // Glass
        {{0.12f, 0.06f, 0.04f}, 0.05f, {0.056f, 0.056f, 0.004f}},   // Plaster
        {{0.11f, 0.07f, 0.06f}, 0.05f, {0.070f, 0.014f, 0.005f}},   // Wood
        {{0.20f, 0.07f, 0.06f}, 0.05f, {0.200f, 0.025f, 0.010f}},   // Metal
        {{0.13f, 0.20f, 0.24f}, 0.05f, {0.015f, 0.002f, 0.001f}},   // Stone
        {{0.50f, 0.72f, 0.65f}, 0.30f, {0.700f, 0.400f, 0.200f}},   // Curtain
    };

    static Vec3 cross(Vec3 a, Vec3 b) { return {a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x}; }
    static float dot(Vec3 a, Vec3 b) { return a.x * b.x + a.y * b.y + a.z * b.z; }

    IPLMaterial World::material(int32_t id) const
    {
        if (id >= 0 && id < kPresetMaterials) return kPresets[id];
        auto it = materials.find(id);
        return it == materials.end() ? kPresets[0] : it->second;
    }

    SceneCopy World::snapshot() const
    {
        SceneCopy c;
        c.frame = frame;
        c.version = version;
        for (const auto& kv : meshes)
        {
            if (!kv.second.enabled) continue;
            MeshDesc& d = c.meshes[kv.first];
            d = kv.second;
            d.mat = material(d.material);
            // Sound goes through a box with the material's transmission, once. Steam Audio counts the surfaces it meets
            // from both ends in turn: three for a box (measured), and takes the square root
            if (d.geo->solid) for (float& v : d.mat.transmission) v = std::pow(v, 2.0f / 3.0f);
        }
        return c;
    }

    int World::triangles() const
    {
        size_t n = 0;
        for (const auto& kv : meshes) n += kv.second.geo->verts.size() / 3;
        return (int)n;
    }

    void World::clear()
    {
        meshes.clear();
        materials.clear();
        next_mesh = 1;
        next_material = kFirstMaterial;
        frame = Frame{};
        ++version;
    }

    // ------------------------------------------------------------------------------------------------------------------
    // SceneSide
    // ------------------------------------------------------------------------------------------------------------------

    static IPLScene new_scene(IPLContext ctx)
    {
        IPLSceneSettings ss{};
        ss.type = IPL_SCENETYPE_DEFAULT;
        IPLScene s = nullptr;
        return iplSceneCreate(ctx, &ss, &s) == IPL_STATUS_SUCCESS ? s : nullptr;
    }

    // The mesh's matrix in Steam Audio's world: D * M * D^-1 with D = units and the turned z axis
    // Steam Audio gets distances wrong inside an instance that also changes the size, so its matrix only turns and places
    // the mesh. The rest goes into the mesh's own points: the size, or everything but the place when the matrix is skewed
    // (matrix_build does that when it turns and stretches unevenly at once)
    struct Split { float points[9], turn[9]; };

    static Split split(const float m[12])
    {
        float l[3], most = 0.0f;
        for (int j = 0; j < 3; ++j) l[j] = std::sqrt(m[j] * m[j] + m[4 + j] * m[4 + j] + m[8 + j] * m[8 + j]);
        bool straight = l[0] > 0.0f && l[1] > 0.0f && l[2] > 0.0f;
        for (int j = 0; straight && j < 3; ++j)
        {
            const int k = (j + 1) % 3;
            most = std::max(most, std::fabs(m[j] * m[k] + m[4 + j] * m[4 + k] + m[8 + j] * m[8 + k]) / (l[j] * l[k]));
        }
        straight = straight && most < 1e-4f;
        Split s;
        for (int i = 0; i < 3; ++i)
            for (int j = 0; j < 3; ++j)
            {
                const float one = i == j ? 1.0f : 0.0f;
                s.points[i * 3 + j] = straight ? one * l[j] : m[i * 4 + j];
                s.turn[i * 3 + j] = straight ? m[i * 4 + j] / l[j] : one;
            }
        return s;
    }

    static bool same_points(const float a[12], const float b[12])
    {
        const Split p = split(a), q = split(b);
        float size = 0.0f, diff = 0.0f;
        for (int i = 0; i < 9; ++i)
        {
            size = std::max(size, std::fabs(p.points[i]));
            diff = std::max(diff, std::fabs(p.points[i] - q.points[i]));
        }
        return diff <= 1e-4f * size;
    }

    static IPLMatrix4x4 to_ipl(const float m[12], const Frame& f)
    {
        const Split s = split(m);
        IPLMatrix4x4 r{};
        const float zs = f.left_handed ? -1.0f : 1.0f;
        const float d[3] = {1.0f, 1.0f, zs};
        for (int i = 0; i < 3; ++i)
        {
            for (int j = 0; j < 3; ++j) r.elements[i][j] = s.turn[i * 3 + j] * d[i] * d[j];
            r.elements[i][3] = m[i * 4 + 3] * d[i] * f.units;
        }
        r.elements[3][3] = 1.0f;
        return r;
    }

    bool SceneSide::create(IPLContext ctx)
    {
        m_ctx = ctx;
        m_scene = new_scene(ctx);
        if (!m_scene) return false;
        iplSceneCommit(m_scene);
        return true;
    }

    void SceneSide::destroy()
    {
        for (auto& kv : m_objs) remove(kv.second);
        m_objs.clear();
        if (m_scene) iplSceneRelease(&m_scene);
        m_version = 0;
    }

    bool SceneSide::add(Obj& o)
    {
        const std::vector<Vec3>& v = o.d.geo->verts;
        std::vector<IPLVector3> verts(v.size());
        const Split s = split(o.d.m);
        const float* k = s.points;
        for (size_t i = 0; i < v.size(); ++i)
            verts[i] = m_frame.to_ipl(!o.d.moving ? v[i] : Vec3{k[0] * v[i].x + k[1] * v[i].y + k[2] * v[i].z,
                                                                k[3] * v[i].x + k[4] * v[i].y + k[5] * v[i].z,
                                                                k[6] * v[i].x + k[7] * v[i].y + k[8] * v[i].z});
        std::vector<IPLTriangle> tris(v.size() / 3);
        for (size_t i = 0; i < tris.size(); ++i)
            for (int k = 0; k < 3; ++k) tris[i].indices[k] = (IPLint32)(i * 3 + (size_t)k);
        std::vector<IPLint32> which(tris.size(), 0);
        IPLMaterial mat = o.d.mat;

        IPLStaticMeshSettings ms{};
        ms.numVertices = (IPLint32)verts.size();
        ms.numTriangles = (IPLint32)tris.size();
        ms.numMaterials = 1;
        ms.vertices = verts.data();
        ms.triangles = tris.data();
        ms.materialIndices = which.data();
        ms.materials = &mat;

        IPLScene target = m_scene;
        if (o.d.moving)
        {
            o.sub = new_scene(m_ctx);
            if (!o.sub) return false;
            target = o.sub;
        }
        if (iplStaticMeshCreate(target, &ms, &o.mesh) != IPL_STATUS_SUCCESS) { o.mesh = nullptr; remove(o); return false; }
        iplStaticMeshAdd(o.mesh, target);
        if (o.d.moving)
        {
            iplSceneCommit(o.sub);
            IPLInstancedMeshSettings is{};
            is.subScene = o.sub;
            is.transform = to_ipl(o.d.m, m_frame);
            if (iplInstancedMeshCreate(m_scene, &is, &o.inst) != IPL_STATUS_SUCCESS) { o.inst = nullptr; remove(o); return false; }
            iplInstancedMeshAdd(o.inst, m_scene);
        }
        return true;
    }

    void SceneSide::remove(Obj& o)
    {
        if (o.inst)
        {
            iplInstancedMeshRemove(o.inst, m_scene);
            iplInstancedMeshRelease(&o.inst);
        }
        if (o.mesh)
        {
            iplStaticMeshRemove(o.mesh, o.sub ? o.sub : m_scene);
            iplStaticMeshRelease(&o.mesh);
        }
        if (o.sub) iplSceneRelease(&o.sub);
    }

    bool SceneSide::sync(const SceneCopy& want)
    {
        if (want.version == m_version) return false;
        bool changed = false;
        const bool new_frame = !(want.frame == m_frame);
        for (auto it = m_objs.begin(); it != m_objs.end();)
        {
            auto w = want.meshes.find(it->first);
            const MeshDesc& d = it->second.d;
            if (new_frame || w == want.meshes.end() || w->second.geo != d.geo || w->second.moving != d.moving || (d.moving && !same_points(w->second.m, d.m)) ||
                std::memcmp(&w->second.mat, &d.mat, sizeof(IPLMaterial)) != 0)
            {
                remove(it->second);
                it = m_objs.erase(it);
                changed = true;
            }
            else ++it;
        }
        m_frame = want.frame;
        for (const auto& kv : want.meshes)
        {
            auto it = m_objs.find(kv.first);
            if (it == m_objs.end())
            {
                Obj o;
                o.d = kv.second;
                if (add(o)) m_objs[kv.first] = o;
                changed = true;
            }
            else if (std::memcmp(it->second.d.m, kv.second.m, sizeof(kv.second.m)) != 0)
            {
                std::memcpy(it->second.d.m, kv.second.m, sizeof(kv.second.m));
                if (it->second.inst) iplInstancedMeshUpdateTransform(it->second.inst, m_scene, to_ipl(kv.second.m, m_frame));
                changed = true;
            }
        }
        if (changed) iplSceneCommit(m_scene);
        m_version = want.version;
        return changed;
    }

    // ------------------------------------------------------------------------------------------------------------------
    // Geometry helpers
    // ------------------------------------------------------------------------------------------------------------------

    void RoomSize::walls(const SceneCopy& scene)
    {
        m_tris.clear();
        const float u = scene.frame.units;
        for (const auto& kv : scene.meshes)
        {
            const float* m = kv.second.m;
            for (Vec3 v : kv.second.geo->verts)
                m_tris.push_back({(m[0] * v.x + m[1] * v.y + m[2] * v.z + m[3]) * u, (m[4] * v.x + m[5] * v.y + m[6] * v.z + m[7]) * u,
                                  (m[8] * v.x + m[9] * v.y + m[10] * v.z + m[11]) * u});
        }
        again();
    }

    bool RoomSize::step(Vec3 at)
    {
        if (m_left <= 0) return false;
        // at most 200,000 triangles a step, about 2 ms
        const size_t n = m_tris.size() / 3;
        const int rays = std::min(m_left, (int)std::clamp<size_t>(200000 / std::max<size_t>(n, 1), 1, kRays));
        for (int r = 0; r < rays; ++r)
        {
            const float z = 1.0f - 2.0f * ((float)m_next + 0.5f) / (float)kRays, s = std::sqrt(1.0f - z * z), a = 2.39996323f * (float)m_next;
            const Vec3 d{s * std::cos(a), s * std::sin(a), z};
            float best = kFar;
            for (size_t i = 0; i < n; ++i)
            {
                const Vec3 &p = m_tris[i * 3], &q = m_tris[i * 3 + 1], &w = m_tris[i * 3 + 2];
                const Vec3 e1{q.x - p.x, q.y - p.y, q.z - p.z}, e2{w.x - p.x, w.y - p.y, w.z - p.z};
                const Vec3 h = cross(d, e2);
                const float det = dot(e1, h);
                if (std::fabs(det) < 1e-12f) continue;
                const Vec3 o{at.x - p.x, at.y - p.y, at.z - p.z};
                const float b = dot(o, h) / det;
                if (b < 0.0f || b > 1.0f) continue;
                const Vec3 c = cross(o, e1);
                const float g = dot(d, c) / det;
                if (g < 0.0f || b + g > 1.0f) continue;
                const float t = dot(e2, c) / det;
                if (t > 0.0f && t < best) best = t;
            }
            m_dist[m_next] = best;
            m_next = (m_next + 1) % kRays;
            --m_left;
        }
        return m_left > 0;
    }

    float RoomSize::volume() const
    {
        double sum = 0;
        for (float d : m_dist) sum += (double)d * d * d;
        return (float)(sum / kRays * 4.18879);
    }

    // GameMaker turns around y first, then x, then z, all clockwise (checked against matrix_build in the self-test)
    void matrix_build(float out[12], double x, double y, double z, double rx, double ry, double rz, double sx, double sy, double sz)
    {
        const double k = -3.14159265358979323846 / 180.0;
        const double cx = std::cos(rx * k), nx = std::sin(rx * k);
        const double cy = std::cos(ry * k), ny = std::sin(ry * k);
        const double cz = std::cos(rz * k), nz = std::sin(rz * k);
        // Rz * Rx * Ry
        const double r[3][3] = {
            {cz * cy - nz * nx * ny, -nz * cx, cz * ny + nz * nx * cy},
            {nz * cy + cz * nx * ny, cz * cx, nz * ny - cz * nx * cy},
            {-cx * ny, nx, cx * cy}};
        const double s[3] = {sx, sy, sz}, t[3] = {x, y, z};
        for (int i = 0; i < 3; ++i)
        {
            for (int j = 0; j < 3; ++j) out[i * 4 + j] = (float)(r[i][j] * s[i]);   // the size comes last, along the world's axes
            out[i * 4 + 3] = (float)t[i];
        }
    }

    static Vec3 sub(Vec3 a, Vec3 b) { return {a.x - b.x, a.y - b.y, a.z - b.z}; }
    static Vec3 along(Vec3 a, Vec3 d, float t) { return {a.x + d.x * t, a.y + d.y * t, a.z + d.z * t}; }

    std::vector<Vec3> floor_points(const std::map<int32_t, MeshDesc>& meshes, Vec3 a, Vec3 b, float spacing, float height, Vec3 up)
    {
        // all triangles in world space, mesh by mesh
        std::vector<Vec3> t;
        struct Part { size_t from, to; bool solid; };
        std::vector<Part> parts;
        for (const auto& kv : meshes)
        {
            const float* m = kv.second.m;
            if (!kv.second.enabled) continue;
            const size_t from = t.size();
            for (Vec3 v : kv.second.geo->verts)
                t.push_back({m[0] * v.x + m[1] * v.y + m[2] * v.z + m[3], m[4] * v.x + m[5] * v.y + m[6] * v.z + m[7],
                             m[8] * v.x + m[9] * v.y + m[10] * v.z + m[11]});
            parts.push_back({from, t.size(), kv.second.geo->solid});
        }
        // two directions along the floor
        const Vec3 e = std::fabs(up.x) < 0.8f ? Vec3{1, 0, 0} : Vec3{0, 1, 0};
        Vec3 u = cross(up, e);
        const float l = std::sqrt(dot(u, u));
        u = {u.x / l, u.y / l, u.z / l};
        const Vec3 w = cross(u, up);
        float lo[3], hi[3];
        const Vec3 axis[3] = {u, w, up};
        for (int k = 0; k < 3; ++k) { lo[k] = 1e30f; hi[k] = -1e30f; }
        for (int c = 0; c < 8; ++c)
        {
            const Vec3 p{c & 1 ? a.x : b.x, c & 2 ? a.y : b.y, c & 4 ? a.z : b.z};
            for (int k = 0; k < 3; ++k) { lo[k] = std::min(lo[k], dot(p, axis[k])); hi[k] = std::max(hi[k], dot(p, axis[k])); }
        }
        std::vector<Vec3> out;
        const int nu = std::max(1, (int)std::floor((hi[0] - lo[0]) / spacing)), nw = std::max(1, (int)std::floor((hi[1] - lo[1]) / spacing));
        const float gu = (hi[0] - lo[0]) / (float)nu, gw = (hi[1] - lo[1]) / (float)nw;
        std::vector<std::pair<float, float>> hits;   // where the line enters something and where it leaves it
        for (int i = 0; i < nu; ++i)
            for (int j = 0; j < nw; ++j)
            {
                // a line straight down through the box, and every surface it goes through
                const float pu = lo[0] + gu * ((float)i + 0.5f), pw = lo[1] + gw * ((float)j + 0.5f);
                Vec3 top{u.x * pu + w.x * pw + up.x * hi[2], u.y * pu + w.y * pw + up.y * hi[2], u.z * pu + w.z * pw + up.z * hi[2]};
                const Vec3 down{-up.x, -up.y, -up.z};
                hits.clear();
                for (const Part& part : parts)
                {
                    float enter = 1e30f, leave = -1e30f;
                    for (size_t k = part.from; k + 2 < part.to; k += 3)
                    {
                        const Vec3 e1 = sub(t[k + 1], t[k]), e2 = sub(t[k + 2], t[k]), pv = cross(down, e2);
                        const float det = dot(e1, pv);
                        if (std::fabs(det) < 1e-12f) continue;
                        const Vec3 tv = sub(top, t[k]);
                        const float bu = dot(tv, pv) / det;
                        if (bu < 0 || bu > 1) continue;
                        const Vec3 qv = cross(tv, e1);
                        const float bv = dot(down, qv) / det;
                        if (bv < 0 || bu + bv > 1) continue;
                        const float d = dot(e2, qv) / det;
                        if (part.solid) { enter = std::min(enter, d); leave = std::max(leave, d); }
                        else hits.push_back({d, d});
                    }
                    if (leave >= enter) hits.push_back({enter, leave});
                }
                std::sort(hits.begin(), hits.end());
                // a floor: a surface with at least `height` of free space above it
                float free_from = 0.0f;
                const float depth = hi[2] - lo[2];
                for (const auto& h : hits)
                {
                    if (h.first > depth * 1.001f) break;
                    if (h.first - free_from > height * 1.05f && out.size() < 100000) out.push_back(along(top, down, h.first - height));
                    free_from = std::max(free_from, h.second);
                }
            }
        return out;
    }

    // ------------------------------------------------------------------------------------------------------------------
    // Probes
    // ------------------------------------------------------------------------------------------------------------------

    IPLBakedDataIdentifier reverb_layer()
    {
        IPLBakedDataIdentifier id{};
        id.type = IPL_BAKEDDATATYPE_REFLECTIONS;
        id.variation = IPL_BAKEDDATAVARIATION_REVERB;
        return id;
    }

    IPLBakedDataIdentifier source_layer(IPLVector3 at)
    {
        IPLBakedDataIdentifier id{};
        id.type = IPL_BAKEDDATATYPE_REFLECTIONS;
        id.variation = IPL_BAKEDDATAVARIATION_STATICSOURCE;
        id.endpointInfluence.center = at;
        id.endpointInfluence.radius = kSourceBakeRange;
        return id;
    }

    IPLBakedDataIdentifier pathing_layer()
    {
        IPLBakedDataIdentifier id{};
        id.type = IPL_BAKEDDATATYPE_PATHING;
        id.variation = IPL_BAKEDDATAVARIATION_DYNAMIC;
        return id;
    }

    namespace
    {
        constexpr char kMagic[8] = {'G', 'M', 'S', 'A', 'P', 'R', 'B', '1'};

        uint64_t fnv(const char* p, size_t n)
        {
            uint64_t h = 1469598103934665603ull;
            for (size_t i = 0; i < n; ++i) h = (h ^ (unsigned char)p[i]) * 1099511628211ull;
            return h;
        }
        template<class T> void put(std::string& s, const T& v) { s.append(reinterpret_cast<const char*>(&v), sizeof(T)); }
        template<class T> bool take(const char*& p, const char* end, T& v)
        {
            if ((size_t)(end - p) < sizeof(T)) return false;
            std::memcpy(&v, p, sizeof(T));
            p += sizeof(T);
            return true;
        }
    }

    std::string probes_pack(IPLContext ctx, Probes& p)
    {
        IPLSerializedObjectSettings ss{};
        IPLSerializedObject so = nullptr;
        if (iplSerializedObjectCreate(ctx, &ss, &so) != IPL_STATUS_SUCCESS) return {};
        iplProbeBatchSave(p.batch, so);
        std::string body;
        put(body, (uint32_t)((p.baked_reverb ? 1 : 0) | (p.baked_pathing ? 2 : 0)));
        put(body, p.frame.units);
        put(body, (uint32_t)(p.frame.left_handed ? 1 : 0));
        put(body, (uint32_t)p.baked_sources);
        for (int i = 0; i < p.baked_sources; ++i) put(body, p.sources[(size_t)i]);
        put(body, (uint32_t)p.points.size());
        for (const IPLSphere& s : p.points) put(body, s);
        body.append(reinterpret_cast<const char*>(iplSerializedObjectGetData(so)), iplSerializedObjectGetSize(so));
        iplSerializedObjectRelease(&so);

        std::string out(kMagic, sizeof(kMagic));
        put(out, (uint64_t)body.size());
        put(out, fnv(body.data(), body.size()));
        return out + body;
    }

    ProbesPtr probes_unpack(IPLContext ctx, const void* data, size_t size, std::string& why_not)
    {
        const char* at = static_cast<const char*>(data);
        const char* end = at + size;
        uint64_t len = 0, sum = 0;
        why_not = "not a probes file of GMSteamAudio";
        if (size < sizeof(kMagic) + 16 || std::memcmp(at, kMagic, sizeof(kMagic)) != 0) return nullptr;
        at += sizeof(kMagic);
        take(at, end, len);
        take(at, end, sum);
        why_not = "the probes file is damaged";
        if (len != (uint64_t)(end - at) || fnv(at, (size_t)len) != sum) return nullptr;

        auto p = std::make_shared<Probes>();
        uint32_t flags = 0, lh = 0, n = 0;
        if (!take(at, end, flags) || !take(at, end, p->frame.units) || !take(at, end, lh) || !take(at, end, n)) return nullptr;
        p->frame.left_handed = lh != 0;
        for (uint32_t i = 0; i < n; ++i)
        {
            IPLSphere s{};
            if (!take(at, end, s)) return nullptr;
            p->sources.push_back(s);
        }
        p->baked_sources = (int)n;
        if (!take(at, end, n)) return nullptr;
        for (uint32_t i = 0; i < n; ++i)
        {
            IPLSphere s{};
            if (!take(at, end, s)) return nullptr;
            p->points.push_back(s);
        }
        std::vector<IPLbyte> copy(reinterpret_cast<const IPLbyte*>(at), reinterpret_cast<const IPLbyte*>(end));
        IPLSerializedObjectSettings ss{};
        ss.data = copy.data();
        ss.size = copy.size();
        IPLSerializedObject so = nullptr;
        if (iplSerializedObjectCreate(ctx, &ss, &so) != IPL_STATUS_SUCCESS) return nullptr;
        const IPLerror e = iplProbeBatchLoad(ctx, so, &p->batch);
        iplSerializedObjectRelease(&so);
        if (e != IPL_STATUS_SUCCESS || !p->batch) { p->batch = nullptr; return nullptr; }
        iplProbeBatchCommit(p->batch);
        p->dirty = false;
        p->baked_reverb = (flags & 1) != 0;
        p->baked_pathing = (flags & 2) != 0;
        return p;
    }
}
