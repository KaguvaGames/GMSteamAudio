// GMSteamAudio scene: the walls (meshes, materials) and the probes.
//
// The game thread only writes down what it wants (World, guarded by Engine::mtx). Each simulation thread keeps its own
// Steam Audio scene (SceneSide) and brings it up to date before a run, so no call of the game waits for a simulation and
// a slow echo run never holds back a moving door.
#pragma once

#include <cstdint>
#include <map>
#include <memory>
#include <string>
#include <unordered_map>
#include <vector>

#include <phonon.h>

namespace sa
{
    struct Vec3
    {
        float x = 0, y = 0, z = 0;
    };

    // How the game's world maps to Steam Audio's (meters, right-handed)
    struct Frame
    {
        float units = 1.0f;          // meters per world unit
        bool left_handed = true;

        IPLVector3 to_ipl(Vec3 v) const { return {v.x * units, v.y * units, (left_handed ? -v.z : v.z) * units}; }
        Vec3 to_world(IPLVector3 v) const { return {v.x / units, v.y / units, (left_handed ? -v.z : v.z) / units}; }
        bool operator==(const Frame& o) const { return units == o.units && left_handed == o.left_handed; }
    };

    // Three vertices per triangle, in the mesh's own space. Never changed once made
    struct Geometry
    {
        std::vector<Vec3> verts;
        bool solid = false;          // a box: nothing fits inside it
    };

    struct MeshDesc
    {
        std::shared_ptr<const Geometry> geo;
        int32_t material = 0;
        IPLMaterial mat{};           // filled in by World::snapshot
        bool enabled = true;
        bool moving = false;         // has been placed with set_transform
        float m[12] = {1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0};   // 3 rows of 4: turn and size, then place
    };

    constexpr int32_t kPresetMaterials = 12;
    constexpr int32_t kFirstMaterial = 1000;    // handles of the game's own materials start here

    struct SceneCopy
    {
        std::map<int32_t, MeshDesc> meshes;     // only the enabled ones
        Frame frame;
        uint64_t version = 0;
    };

    // What the game wants. Guarded by Engine::mtx
    struct World
    {
        std::map<int32_t, MeshDesc> meshes;
        std::unordered_map<int32_t, IPLMaterial> materials;
        int32_t next_mesh = 1;
        int32_t next_material = kFirstMaterial;
        Frame frame;
        uint64_t version = 1;        // grows with every change

        bool material_ok(int32_t id) const { return (id >= 0 && id < kPresetMaterials) || materials.count(id) != 0; }
        IPLMaterial material(int32_t id) const;
        SceneCopy snapshot() const;
        int triangles() const;
        void clear();
    };

    // One Steam Audio scene. Belongs to one thread
    class SceneSide
    {
    public:
        bool create(IPLContext ctx);
        void destroy();
        // Makes the scene equal to the copy. Returns true when anything changed (the simulator has to be committed then)
        bool sync(const SceneCopy& want);
        IPLScene scene() const { return m_scene; }
        uint64_t version() const { return m_version; }

    private:
        struct Obj
        {
            MeshDesc d;
            IPLStaticMesh mesh = nullptr;
            IPLScene sub = nullptr;              // moving meshes: a scene with the mesh in it...
            IPLInstancedMesh inst = nullptr;     // ...and its place in the big one
        };
        bool add(Obj& o);
        void remove(Obj& o);

        IPLContext m_ctx = nullptr;
        IPLScene m_scene = nullptr;
        std::map<int32_t, Obj> m_objs;
        Frame m_frame;
        uint64_t m_version = 0;
    };

    // How big the room around a point is, from rays in all directions. The parametric echo knows how long a room rings but
    // not how loud: that goes with 1 / volume
    class RoomSize
    {
    public:
        void walls(const SceneCopy& scene);
        // A few rays more, from `at` (meters, the game's axes). Returns true while there are directions left to try
        bool step(Vec3 at);
        float volume() const;                    // cubic meters
        void again() { m_left = kRays; }
    private:
        static constexpr int kRays = 96;
        static constexpr float kFar = 60.0f;     // meters; nothing hit = this far
        std::vector<Vec3> m_tris;
        float m_dist[kRays] = {};
        int m_next = 0, m_left = kRays;
    };

    // matrix_build(x, y, z, rx, ry, rz, sx, sy, sz) as 3 rows of 4
    void matrix_build(float out[12], double x, double y, double z, double rx, double ry, double rz, double sx, double sy, double sz);

    // Where the floors inside a box are, every `spacing` units: points `height` above them with nothing solid in between
    std::vector<Vec3> floor_points(const std::map<int32_t, MeshDesc>& meshes, Vec3 a, Vec3 b, float spacing, float height, Vec3 up);

    // ------------------------------------------------------------------------------------------------------------------
    // Probes
    // ------------------------------------------------------------------------------------------------------------------

    struct BakeSettings
    {
        bool reverb = true, pathing = false;
        int rays = 8192, bounces = 128, order = 1, threads = 0;
        float duration = 2.0f;
        float sight_range = 50.0f, path_range = 100.0f;   // meters
    };

    struct Probes
    {
        IPLProbeBatch batch = nullptr;
        std::vector<IPLSphere> points;                  // meters, Steam Audio's axes
        std::vector<IPLSphere> sources;                 // places a source's echo is baked for
        int baked_sources = 0;                          // how many of `sources` have data
        bool baked_reverb = false, baked_pathing = false;
        Frame frame;
        bool dirty = true;                              // points were added since the last commit
        bool in_use = false;
        bool baking = false;

        ~Probes() { if (batch) iplProbeBatchRelease(&batch); }
    };
    using ProbesPtr = std::shared_ptr<Probes>;

    constexpr float kSourceBakeRange = 100.0f;          // meters around a source point whose probes get its data

    IPLBakedDataIdentifier reverb_layer();
    IPLBakedDataIdentifier source_layer(IPLVector3 at);
    IPLBakedDataIdentifier pathing_layer();

    // File format: a header of our own with a checksum around Steam Audio's data, which it loads without any checks
    std::string probes_pack(IPLContext ctx, Probes& p);
    ProbesPtr probes_unpack(IPLContext ctx, const void* data, size_t size, std::string& why_not);

    // ------------------------------------------------------------------------------------------------------------------
    // Files (names as GameMaker gives them: see read_file)
    // ------------------------------------------------------------------------------------------------------------------
    bool read_file(const std::string& path, std::string& out);
    bool write_file(const std::string& path, const std::string& data);
}
