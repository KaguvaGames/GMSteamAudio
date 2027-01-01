// The house of the page "The house": what Steam Audio needs to know about it (walls, a door, a window, where the sounds are), and the picture of
// the sound waves. The house itself is drawn by the shader shd_sa_house, which has the same walls. 1 unit = 1 metre; x goes right, z comes
// towards you, y goes up.
// The rings are drawn much slower than sound travels. Their way round the corners is worked out here, once; what you HEAR is Steam Audio's work.

#macro SA_HOUSE_W 14
#macro SA_HOUSE_D 9
#macro SA_HOUSE_CELL 0.2
#macro SA_HOUSE_EAR 1.1         // how high the fox's ears are
#macro SA_HOUSE_BEAT (60 / 138) // the waltz: 138 beats a minute

/// The walls seen from above: x1, z1, x2, z2, material
function sa_house_walls()
{
    var _in = SteamAudioMaterial.Plaster, _out = SteamAudioMaterial.Brick, _st = SteamAudioMaterial.Stone;
    return [
        [-0.2, -0.2, 14.2, 0, _out], [-0.2, 9, 14.2, 9.2, _out], [14, 0, 14.2, 9, _out],
        [-0.2, 0, 0, 6.15, _out], [-0.2, 7.85, 0, 9, _out],                 // the window is between these two
        [5.9, 0, 6.1, 2.4, _in], [5.9, 3.6, 6.1, 6, _in], [5.9, 7.4, 6.1, 9, _in],
        [7.9, 0, 8.1, 1.4, _st], [7.9, 2.8, 8.1, 6, _st], [7.9, 7.4, 8.1, 9, _st],
        [0, 4.4, 5.9, 4.6, _in], [8.1, 4.4, 14, 4.6, _st],
    ];
}

/// Loads a sound of the house from the included files
function sa_house_sound(_name)
{
    var _b = buffer_load("house/" + _name + ".ogg");
    if (_b < 0) return -1;
    var _s = sa_check(steam_audio_sound_decode(_b, 0, buffer_get_size(_b)), "sound_decode");
    buffer_delete(_b);
    return _s;
}

/// The widest of `_sizes` (small to large) that the graphics card draws in time: measured once, at the start. _draw(width) draws the scene on a
/// surface that wide and returns the surface; reading a point of it makes the graphics card finish
function sa_best_width(_sizes, _draw)
{
    surface_getpixel(_draw(320), 2, 2);             // the first picture also makes the shader ready
    var _t0 = get_timer(), _s = -1;
    repeat (4) _s = _draw(480);
    surface_getpixel(_s, 2, 2);
    var _ms = (get_timer() - _t0) / 4000, _best = _sizes[0];
    for (var _i = 1; _i < array_length(_sizes); _i++) if (_ms * sqr(_sizes[_i] / 480) < 17) _best = _sizes[_i];
    return _best;
}

/// Everything of the page. Call step() every step, draw() in Draw GUI and free() at the end
function SaHouse(_offline = false) constructor
{
    fox = { x: 3.3, z: 2.9, angle: 0, step: 0, way: [] };
    door = 1;                   // 0 = shut, 1 = open
    door_want = 1;
    time = 0;
    cat_ago = 100;
    meshes = [];
    sounds = [];
    ready = false;              // the ways round the corners are baked
    zoom = 0;
    own_camera = 0; eye = [0, 9, 9]; look = [7, 0, 5];      // a film may place the camera itself
    info = array_create(4, undefined);
    canvas = -1;
    ways = -1;
    offline = _offline;

    steam_audio_set_units(1);
    steam_audio_set_left_handed(false);
    steam_audio_scene_clear();

    // ---- the walls: 3 metres high, with a floor and a ceiling (or no echo comes back)
    var _walls = sa_house_walls();
    for (var _i = 0; _i < array_length(_walls); _i++)
    {
        var _w = _walls[_i];
        array_push(meshes, sa_check(steam_audio_mesh_create_box(_w[0], 0, _w[1], _w[2], 3, _w[3], _w[4]), "mesh_create_box"));
    }
    var _floors = [[0, 0, 6, 4.5, SteamAudioMaterial.Carpet], [0, 4.5, 6, 9, SteamAudioMaterial.Carpet], [6, 0, 8, 9, SteamAudioMaterial.Wood],
                   [8, 0, 14, 4.5, SteamAudioMaterial.Ceramic], [8, 4.5, 14, 9, SteamAudioMaterial.Stone]];
    for (var _i = 0; _i < 5; _i++)
    {
        var _f = _floors[_i];
        array_push(meshes, steam_audio_mesh_create_box(_f[0], -0.2, _f[1], _f[2], 0, _f[3], _f[4]));
        array_push(meshes, steam_audio_mesh_create_box(_f[0], 3, _f[1], _f[2], 3.2, _f[3], _i < 3 ? SteamAudioMaterial.Plaster : SteamAudioMaterial.Stone));
    }
    // the books swallow the echo of the library
    array_push(meshes, steam_audio_mesh_create_box(0.25, 0, 4.6, 5.55, 1.3, 5, SteamAudioMaterial.Curtain));
    // A real door and a real window let nearly nothing through. In a game more is better: materials of our own
    glass = steam_audio_material_create(0.06, 0.03, 0.02, 0.05, 0.30, 0.16, 0.06);
    wood = steam_audio_material_create(0.11, 0.07, 0.06, 0.05, 0.22, 0.05, 0.012);
    array_push(meshes, steam_audio_mesh_create_box(-0.12, 0, 6.15, -0.08, 3, 7.85, glass));
    door_mesh = sa_check(steam_audio_mesh_create_box(-0.035, 0, 0, 0.035, 3, 1.2, wood), "mesh_create_box");      // its hinge is at 0, 0, 0

    // ---- the sounds
    static __make = function(_name, _x, _y, _z, _loop, _volume)
    {
        var _snd = sa_house_sound(_name), _s = sa_check(steam_audio_source_create(_snd), "source_create");
        array_push(sounds, _snd);
        steam_audio_source_set_loop(_s, _loop);
        steam_audio_source_set_volume(_s, _volume);
        steam_audio_source_set_position(_s, _x, _y, _z);
        steam_audio_source_set_occlusion(_s, SteamAudioOcclusion.Volumetric, 0.35, 32);
        steam_audio_source_set_transmission(_s, SteamAudioTransmission.Full, 4);
        return _s;
    };
    sa_check(steam_audio_reflections_start(), "reflections_start");
    music = __make("waltz", 2.0, 1.4, 1.8, true, 0.75);
    water = __make("water", 11.1, 0.8, 2.25, true, 2);
    cat = __make("meow", 11.95, 1.0, 6.75, false, 2);
    rain = __make("rain", -0.9, 1.2, 7, true, 4);
    hinge = __make("door", 6, 1, 3, false, 1.2);
    steps = __make("step", 0, 0, 0, false, 0.25);
    var _echo = [music, water, cat, rain, hinge, steps];
    for (var _i = 0; _i < array_length(_echo); _i++) steam_audio_source_set_reflections(_echo[_i], SteamAudioReflections.Realtime, 1);

    // ---- sound that comes round the corners: places all over the house, baked with the door open
    probes = steam_audio_probes_create();
    sa_check(steam_audio_probes_add_floor(probes, 0, -0.1, 0, SA_HOUSE_W, 2.9, SA_HOUSE_D, 1, SA_HOUSE_EAR, 0, 1, 0), "probes_add_floor");
    steam_audio_mesh_set_enabled(door_mesh, false);
    var _bake = new SteamAudioBakeSettings();
    _bake.reverb = false;
    _bake.pathing = true;
    sa_check(steam_audio_probes_bake(probes, _bake, undefined, method(self, function(_result)
    {
        if (is_undefined(probes)) return;
        ready = true;
        if (_result != SteamAudioError.Ok || steam_audio_probes_use(probes, true) != SteamAudioError.Ok) return;
        var _all = [music, water, cat, hinge];
        for (var _i = 0; _i < 4; _i++) steam_audio_source_set_pathing(_all[_i], true, 1);
    })), "probes_bake");
    steam_audio_mesh_set_enabled(door_mesh, true);

    static place_door = function() { steam_audio_mesh_set_transform(door_mesh, 6, 0, 2.4, 0, door * 86, 0, 1, 1, 1); };
    place_door();

    /// Starts the music, the water and the rain (at once, or when everything is ready)
    static play = function()
    {
        steam_audio_source_play(music);
        steam_audio_source_play(water);
        steam_audio_source_play(rain);
        time = 0;
    };
    static meow = function()
    {
        steam_audio_source_stop(cat);
        steam_audio_source_play(cat);
        cat_ago = 0;
    };
    static use_door = function(_open)
    {
        if (door_want == _open) return;
        door_want = _open;
        steam_audio_source_stop(hinge);
        steam_audio_source_play(hinge);
    };

    // ---- the fox

    /// The room of a spot: 0 music, 1 library, 2 corridor, 3 winter garden, 4 hall
    static room_of = function(_x, _z)
    {
        if (_x < 6) return _z < 4.5 ? 0 : 1;
        if (_x < 8) return 2;
        return _z < 4.5 ? 3 : 4;
    };
    /// Sends the fox somewhere: through the doorways of both rooms
    static go = function(_x, _z)
    {
        var _doors = [[5.3, 3, 6.9, 3], [5.3, 6.7, 6.9, 6.7], undefined, [8.7, 2.1, 7.1, 2.1], [8.7, 6.7, 7.1, 6.7]];
        _x = clamp(_x, 0.5, SA_HOUSE_W - 0.5);
        _z = clamp(_z, 0.5, SA_HOUSE_D - 0.5);
        var _a = room_of(fox.x, fox.z), _b = room_of(_x, _z);
        fox.way = [];
        if (_a != _b)
        {
            if (_a == 0 || _b == 0) use_door(1);
            var _d = _doors[_a], _e = _doors[_b];
            if (!is_undefined(_d)) array_push(fox.way, [_d[0], _d[1]], [_d[2], _d[3]]);
            if (!is_undefined(_e)) array_push(fox.way, [_e[2], _e[3]], [_e[0], _e[1]]);
        }
        array_push(fox.way, [_x, _z]);
    };
    /// Things the fox walks around: x, z, radius
    static things = [[1.7, 1.5, 1.05], [4.45, 0.95, 1.1], [0.55, 3.3, 1.1], [2.6, 7.4, 1.35], [2.9, 4.8, 0], [11.1, 2.25, 1.65], [11.95, 6.75, 0.95],
        [9.5, 5.45, 0.6], [12.6, 5.45, 0.6], [9.5, 8.15, 0.6], [12.6, 8.15, 0.6], [4.9, 8.3, 0.75]];
    static walk = function(_dt)
    {
        var _go = 2.1 * _dt;
        if (array_length(fox.way) == 0) { fox.step = frac(fox.step) < 0.03 ? 0 : fox.step; return; }
        var _t = fox.way[0], _far = point_distance(fox.x, fox.z, _t[0], _t[1]);
        if (_far < 0.12) { array_delete(fox.way, 0, 1); return; }
        // it waits until the door is open
        if (door < 0.8 && abs(_t[0] - 6) < 1.2 && _t[1] == 3 && abs(fox.x - 6) < 1.2 && sign(_t[0] - 6) != sign(fox.x - 6)) return;
        var _x = fox.x + (_t[0] - fox.x) / _far * min(_go, _far), _z = fox.z + (_t[1] - fox.z) / _far * min(_go, _far);
        for (var _i = 0; _i < array_length(things); _i++)
        {
            var _o = things[_i], _r = point_distance(_x, _z, _o[0], _o[1]);
            if (_r >= _o[2] || _r < 0.01) continue;
            // slide along its side, towards the goal
            var _side = sign((_x - _o[0]) * (_t[1] - _o[1]) - (_z - _o[1]) * (_t[0] - _o[0])), _a = arctan2(_z - _o[1], _x - _o[0]);
            _a += (_side == 0 ? 1 : _side) * _go * 0.7 / _o[2];
            _x = _o[0] + cos(_a) * _o[2];
            _z = _o[1] + sin(_a) * _o[2];
            if (point_distance(_t[0], _t[1], _o[0], _o[1]) < _o[2] && _far < _o[2] * 1.2) { array_delete(fox.way, 0, 1); return; }
        }
        var _turn = radtodeg(arctan2(_x - fox.x, _z - fox.z));
        var _was = floor(fox.step * 2);
        fox.step += point_distance(fox.x, fox.z, _x, _z) / 1.25;
        fox.angle += clamp(angle_difference(_turn, fox.angle), -420 * _dt, 420 * _dt);
        fox.x = _x;
        fox.z = _z;
        if (floor(fox.step * 2) != _was)
        {
            steam_audio_source_stop(steps);
            steam_audio_source_set_position(steps, _x, 0.1, _z);
            steam_audio_source_play(steps);
        }
    };

    static step = function(_dt)
    {
        time += _dt;
        cat_ago += _dt;
        walk(_dt);
        if (door != door_want)
        {
            door = clamp(door + sign(door_want - door) * _dt * 2, 0, 1);
            place_door();
        }
        // The ears look away from you, up the picture: what is left on the screen is left in your headphones
        steam_audio_listener_set_position(fox.x, SA_HOUSE_EAR, fox.z);
        steam_audio_listener_set_orientation(0, 0, -1, 0, 1, 0);
        info = [steam_audio_source_get_info(music), steam_audio_source_get_info(water), steam_audio_source_get_info(cat), steam_audio_source_get_info(rain)];
    };

    // ---- how far every spot is from each sound, round the corners

    static make_ways = function()
    {
        var _nx = round(SA_HOUSE_W / SA_HOUSE_CELL), _nz = round(SA_HOUSE_D / SA_HOUSE_CELL), _walls = sa_house_walls();
        var _from = [[1.7, 1.5], [11.1, 2.25], [11.95, 6.75]];
        way_far = [];
        way_door = [];
        ways_buffer = buffer_create(_nx * _nz * 3 * 4, buffer_fixed, 1);
        var _shut = array_create(_nx * _nz, false);
        for (var _i = 0; _i < _nx * _nz; _i++)
        {
            var _x = (_i mod _nx + 0.5) * SA_HOUSE_CELL, _z = (_i div _nx + 0.5) * SA_HOUSE_CELL;
            for (var _k = 0; _k < array_length(_walls); _k++)
            {
                var _w = _walls[_k];
                if (_x > _w[0] - 0.01 && _x < _w[2] + 0.01 && _z > _w[1] - 0.01 && _z < _w[3] + 0.01) { _shut[_i] = true; break; }
            }
        }
        for (var _s = 0; _s < 3; _s++)
        {
            var _far = array_create(_nx * _nz, 1000), _by = array_create(_nx * _nz, false);
            // around the sound itself: straight lines
            for (var _i = 0; _i < _nx * _nz; _i++)
            {
                var _r = point_distance((_i mod _nx + 0.5) * SA_HOUSE_CELL, (_i div _nx + 0.5) * SA_HOUSE_CELL, _from[_s][0], _from[_s][1]);
                if (_r < 1.2) _far[_i] = _r;
            }
            // then over and over from all four corners, until nothing changes (the "fast sweeping" way)
            for (var _turn = 0; _turn < 40; _turn++)
            {
                var _changed = false, _dx = (_turn & 1) ? -1 : 1, _dz = (_turn & 2) ? -1 : 1;
                for (var _iz = 0; _iz < _nz; _iz++)
                {
                    var _z = _dz > 0 ? _iz : _nz - 1 - _iz;
                    for (var _ix = 0; _ix < _nx; _ix++)
                    {
                        var _x = _dx > 0 ? _ix : _nx - 1 - _ix, _i = _z * _nx + _x;
                        if (_shut[_i]) continue;
                        var _l = _x > 0 && !_shut[_i - 1] ? _far[_i - 1] : 1000, _r = _x < _nx - 1 && !_shut[_i + 1] ? _far[_i + 1] : 1000;
                        var _u = _z > 0 && !_shut[_i - _nx] ? _far[_i - _nx] : 1000, _d = _z < _nz - 1 && !_shut[_i + _nx] ? _far[_i + _nx] : 1000;
                        var _a = min(_l, _r), _b = min(_u, _d), _new = 0;
                        if (_a > 900 && _b > 900) continue;
                        if (abs(_a - _b) >= SA_HOUSE_CELL) _new = min(_a, _b) + SA_HOUSE_CELL;
                        else _new = (_a + _b + sqrt(2 * SA_HOUSE_CELL * SA_HOUSE_CELL - (_a - _b) * (_a - _b))) / 2;
                        if (_new < _far[_i] - 0.0005)
                        {
                            _far[_i] = _new;
                            var _parent = _a < _b ? (_l < _r ? _i - 1 : _i + 1) : (_u < _d ? _i - _nx : _i + _nx);
                            _by[_i] = _by[_parent] || (abs((_x + 0.5) * SA_HOUSE_CELL - 6) < 0.15 && _z * SA_HOUSE_CELL < 4);
                            _changed = true;
                        }
                    }
                }
                if (!_changed && _turn > 3) break;
            }
            array_push(way_far, _far);
            array_push(way_door, _by);
            for (var _i = 0; _i < _nx * _nz; _i++)
            {
                var _known = !_shut[_i] && _far[_i] < 60, _v = _known ? round(_far[_i] * 1024) : 0;
                buffer_write(ways_buffer, buffer_u8, _v div 256);
                buffer_write(ways_buffer, buffer_u8, _v mod 256);
                buffer_write(ways_buffer, buffer_u8, _by[_i] ? 255 : 0);
                buffer_write(ways_buffer, buffer_u8, _known ? 255 : 0);
            }
        }
        way_w = _nx;
        way_h = _nz * 3;
    };
    make_ways();

    /// How a sound reaches the fox: 0 in sight, 1 round the corner, 2 through the door, 3 not at all, 4 through the glass
    static how = function(_which)
    {
        if (_which == 3) return room_of(fox.x, fox.z) == 1 ? 4 : 3;
        if (!is_undefined(info[_which]) && info[_which].occlusion > 0.5) return 0;
        var _i = clamp(floor(fox.z / SA_HOUSE_CELL), 0, way_h div 3 - 1) * way_w + clamp(floor(fox.x / SA_HOUSE_CELL), 0, way_w - 1);
        return way_door[_which][_i] && door < 0.5 ? 2 : 1;
    };
    /// About how strongly it reaches the fox (0..1), for the glow of its headphones
    static strength = function(_which)
    {
        if (is_undefined(info[_which])) return 0;
        var _how = how(_which);
        return min(1, info[_which].distance_attenuation * 2.5) * (_how == 0 ? 1 : (_how == 1 ? 0.5 : (_how == 2 ? 0.15 : (_how == 4 ? 0.4 : 0))));
    };

    // ---- the picture

    static camera = function()
    {
        var _side = 0.2 * sin(time * 0.13), _w = zoom * 0.9;
        return { side: _side, x: lerp(7 + _side * 0.55, fox.x, _w), y: lerp(0.1, 0.3, _w), z: lerp(4.75, fox.z, _w), far: lerp(17, 8.5, zoom) };
    };
    /// The spot on the floor under a point of the screen: [x, z]
    static floor_at = function(_sx, _sy)
    {
        var _c = camera(), _n = sqrt(sqr(_c.side * 0.16) + 1.3 * 1.3 + 0.92 * 0.92);
        var _bx = _c.side * 0.16 / _n, _by = 1.3 / _n, _bz = 0.92 / _n;                 // from the middle back to the camera
        var _fl = sqrt(_bx * _bx + _bz * _bz), _rx = _bz / _fl, _rz = -_bx / _fl;       // to the right
        var _ux = -_bx * _by / _fl, _uy = _fl, _uz = -_bz * _by / _fl;                  // up
        var _px = (_sx * 2 - 1) * 16 / 9, _py = 1 - _sy * 2;
        var _dx = -_bx * 2.85 + _rx * _px + _ux * _py, _dy = -_by * 2.85 + _uy * _py, _dz = -_bz * 2.85 + _rz * _px + _uz * _py;
        var _ox = _c.x + _bx * _c.far, _oy = _c.y + _by * _c.far, _oz = _c.z + _bz * _c.far, _t = -_oy / _dy;
        return [_ox + _dx * _t, _oz + _dz * _t];
    };
    static draw = function(_x, _y, _w, _h, _pixels)
    {
        draw_canvas(_pixels);
        gpu_set_tex_filter(true);
        draw_surface_stretched(canvas, _x, _y, _w, _h);
        gpu_set_tex_filter(false);
    };
    static draw_canvas = function(_pixels)
    {
        if (!surface_exists(ways))
        {
            ways = surface_create(way_w, way_h);
            buffer_set_surface(ways_buffer, ways, 0);
        }
        if (surface_exists(canvas) && surface_get_width(canvas) != _pixels) surface_free(canvas);
        if (!surface_exists(canvas)) canvas = surface_create(_pixels, round(_pixels * 9 / 16));
        surface_set_target(canvas);
        shader_set(shd_sa_house);
        var _set = function(_name, _a, _b, _c, _d) { shader_set_uniform_f(shader_get_uniform(shd_sa_house, _name), _a, _b, _c, _d); };
        _set("u_view", 16 / 9, time, 0.2 * sin(time * 0.13), zoom);
        _set("u_who", fox.x, fox.z, -degtorad(fox.angle), fox.step);
        _set("u_door", door, 1, cat_ago, cat_ago < 0.9 ? sin(cat_ago / 0.9 * pi) : 0);
        _set("u_heard", strength(0), strength(1), strength(2), strength(3));
        _set("u_eye", eye[0], eye[1], eye[2], own_camera);
        shader_set_uniform_f(shader_get_uniform(shd_sa_house, "u_look"), look[0], look[1], look[2]);
        _set("u_beat", time, SA_HOUSE_BEAT, way_w, way_h);
        var _stage = shader_get_sampler_index(shd_sa_house, "u_way");
        texture_set_stage(_stage, surface_get_texture(ways));
        gpu_set_tex_filter_ext(_stage, false);
        gpu_set_tex_repeat_ext(_stage, false);
        gpu_set_blendenable(false);
        sa_draw_strips(_pixels, surface_get_height(canvas));
        gpu_set_blendenable(true);
        shader_reset();
        surface_reset_target();
        return canvas;
    };
    static free = function()
    {
        var _all = [music, water, cat, rain, hinge, steps];
        for (var _i = 0; _i < array_length(_all); _i++) steam_audio_source_destroy(_all[_i]);
        for (var _i = 0; _i < array_length(sounds); _i++) steam_audio_sound_destroy(sounds[_i]);
        steam_audio_bake_cancel();
        steam_audio_reflections_stop();
        steam_audio_scene_clear();
        steam_audio_probes_destroy(probes);
        probes = undefined;
        steam_audio_material_destroy(glass);
        steam_audio_material_destroy(wood);
        buffer_delete(ways_buffer);
        if (surface_exists(ways)) surface_free(ways);
        if (surface_exists(canvas)) surface_free(canvas);
    };
}

// ---- the film: GMSA_SHOW=1 walks the fox through the house and writes 30 pictures a second and what it hears to the folder show

function SaHouseFilm() constructor
{
    picture = 0;
    sound = buffer_create(48000 * 8 * 40, buffer_fixed, 1);
    buffer_fill(sound, 0, buffer_u8, 0, 48000 * 8 * 40);        // GameMaker only saves what it wrote itself: write everything once
    frames = 0;
    text = "";
    more = "";
    did = 0;
    // seconds, what happens, the text
    static plan = [
        [0.0, function(_h) {}, "The house is full of sound", "Put on headphones: this is what the fox hears"],
        [4.2, function(_h) { _h.go(7.0, 4.0); }, undefined, undefined],
        [7.0, function(_h) { _h.use_door(0); }, "The door shuts", "Only the low notes still come through the wood"],
        [11.0, function(_h) { _h.go(9.05, 2.0); }, "A fountain on tiles", "Clear and close, with the bright echo of its room"],
        [15.0, function(_h) { _h.go(7.0, 2.2); }, undefined, undefined],
        [15.8, function(_h) { _h.use_door(1); }, "The door opens", "The music comes round the corner, from the doorway"],
        [18.0, function(_h) { _h.go(9.4, 6.9); }, undefined, undefined],
        [21.6, function(_h) { _h.meow(); }, "A hall of stone", "Every meow comes back from the walls"],
        [24.2, function(_h) { _h.meow(); }, undefined, undefined],
        [25.8, function(_h) { _h.go(1.0, 6.4); }, undefined, undefined],
        [29.6, function(_h) {}, "The library", "Rain behind the glass; the books swallow the echo"],
        [34.0, undefined, undefined, undefined],
    ];
    /// One picture's worth of time. Returns false when the film is over
    static step = function(_house)
    {
        var _t = picture / 30, _p = plan[did];
        if (_t >= _p[0])
        {
            if (is_undefined(_p[1])) return false;
            _p[1](_house);
            if (!is_undefined(_p[2])) { text = _p[2]; more = _p[3]; }
            did++;
        }
        _house.zoom = 0.62 * (1 - ease(clamp((_t - 2.5) / 3.5, 0, 1)));
        _house.step(1 / 30);
        while (frames < (picture + 1) * 1600)
        {
            steam_audio_render(sound, frames * 8, 512);
            frames += 512;
        }
        return true;
    };
    static ease = function(_t) { return _t * _t * (3 - 2 * _t); };
    static keep = function()
    {
        screen_save("show/" + string_replace_all(string_format(picture, 4, 0), " ", "0") + ".png");
        picture++;
    };
    static done = function()
    {
        buffer_save_ext(sound, game_save_id + "show/sound.f32", 0, frames * 8);     // stereo, 32-bit float, 48000 Hz
        buffer_delete(sound);
    };
}
