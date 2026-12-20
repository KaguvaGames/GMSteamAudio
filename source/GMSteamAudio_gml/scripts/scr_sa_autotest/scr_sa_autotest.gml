// GMSteamAudio self-test: renders sound into a buffer (settings.offline) and measures it. Nothing is played.
// The app object runs one step per frame: sa_test_begin(), then sa_test_step() until it returns true.

#macro SAT_RATE 48000
#macro SAT_FRAME 1024

function sa_test_log(_line) { global.sa_autotest_log(_line); }

function sa_test_check(_ok, _what)
{
    if (_ok) { global.sat.passed++; return; }
    global.sat.failed++;
    sa_test_log("FAIL " + _what);
}

/// a is b, give or take _by
function sa_test_near(_a, _b, _by, _what)
{
    sa_test_check(is_numeric(_a) && abs(_a - _b) <= _by, $"{_what}: {_a}, expected {_b} +- {_by}");
}

function sa_test_start()
{
    steam_audio_shutdown();
    var _s = new SteamAudioSettings();
    _s.sample_rate = SAT_RATE;
    _s.frame_size = SAT_FRAME;
    _s.max_sources = 64;
    _s.offline = true;
    var _r = steam_audio_init(_s);
    sa_test_check(_r == SteamAudioError.Ok, $"offline init {_r} {steam_audio_last_error()}");
    steam_audio_listener_set_position(0, 0, 0);
    steam_audio_listener_set_orientation(0, 0, 1, 0, 1, 0);
    steam_audio_set_units(1);
    steam_audio_set_left_handed(true);
}

/// Renders whole blocks, at least _seconds, into a new buffer (stereo f32)
function sa_test_render(_seconds)
{
    var _frames = ceil(_seconds * SAT_RATE / SAT_FRAME) * SAT_FRAME;
    var _b = buffer_create(_frames * 8, buffer_fixed, 1);
    var _r = steam_audio_render(_b, 0, _frames);
    if (_r != 0) sa_test_check(false, $"steam_audio_render {_r} {steam_audio_last_error()}");
    return _b;
}

function sa_test_skip(_seconds) { buffer_delete(sa_test_render(_seconds)); }

/// Level in dB of a buffer (both ears) between two moments
function sa_test_level(_b, _from = 0, _to = infinity)
{
    var _n = buffer_get_size(_b) div 8, _a = floor(_from * SAT_RATE), _z = min(_n, _to == infinity ? _n : floor(_to * SAT_RATE)), _e = 0, _c = 0;
    for (var _i = _a; _i < _z; _i += 3)
    {
        var _l = buffer_peek(_b, _i * 8, buffer_f32), _r = buffer_peek(_b, _i * 8 + 4, buffer_f32);
        _e += _l * _l + _r * _r;
        _c += 2;
    }
    return 10 * log10(_e / max(1, _c) + 0.00000000000001);
}

function sa_test_render_level(_seconds)
{
    var _b = sa_test_render(_seconds), _l = sa_test_level(_b);
    buffer_delete(_b);
    return _l;
}

/// The sharpest bend in the sound: a click shows as a bend far above the tone's own
function sa_test_bend(_b)
{
    var _n = buffer_get_size(_b) div 8, _m = 0, _p = 0, _q = 0;
    for (var _i = 0; _i < _n; _i++)
    {
        var _v = buffer_peek(_b, _i * 8, buffer_f32);
        if (_i > 1) _m = max(_m, abs(_v - 2 * _p + _q));
        _q = _p;
        _p = _v;
    }
    return _m;
}

/// Seconds an echo takes to fall by 60 dB, from its fall between -5 and -25 dB, after _from
function sa_test_decay(_b, _from)
{
    var _w = 0.02, _k = floor((buffer_get_size(_b) / 8 / SAT_RATE - _from) / _w), _sum = array_create(_k + 1, 0);
    for (var _i = _k - 1; _i >= 0; _i--) _sum[_i] = _sum[_i + 1] + power(10, sa_test_level(_b, _from + _i * _w, _from + (_i + 1) * _w) / 10);
    var _t5 = -1, _t25 = -1;
    for (var _i = 0; _i < _k; _i++)
    {
        var _d = 10 * log10(_sum[_i] / _sum[0] + 0.0000000001);
        if (_t5 < 0 && _d <= -5) _t5 = _i;
        if (_d <= -25) { _t25 = _i; break; }
    }
    return _t25 < 0 ? -1 : 3 * (_t25 - _t5) * _w;
}

/// kind 0: a tone of _f Hz; 1: noise; 2: a burst of noise of 0.2 s in _seconds; 3: a hand clap
function sa_test_sound(_kind, _seconds, _f = 0)
{
    var _n = floor(_seconds * SAT_RATE), _b = buffer_create(_n * 4, buffer_fixed, 1), _x = 12345, _w = 2 * pi * _f / SAT_RATE;
    for (var _i = 0; _i < _n; _i++)
    {
        var _v = 0;
        if (_kind == 0) _v = 0.3 * sin(_w * _i);
        else if (_kind == 1 || (_kind == 2 && _i < 0.2 * SAT_RATE) || (_kind == 3 && _i < 0.05 * SAT_RATE))
        {
            _x = (_x * 16807) mod 2147483647;
            _v = (_x / 2147483647 - 0.5) * (_kind == 3 ? 1.8 * exp(-_i / 500) : 0.6);
        }
        buffer_write(_b, buffer_f32, _v);
    }
    var _s = steam_audio_sound_from_pcm(_b, 0, _n, 1, SAT_RATE, SteamAudioPcmFormat.F32);
    buffer_delete(_b);
    sa_test_check(_s > 0, $"test sound {_s}");
    return _s;
}

function sa_test_source(_sound, _x, _y, _z, _loop = true)
{
    var _s = steam_audio_source_create(_sound);
    steam_audio_source_set_position(_s, _x, _y, _z);
    steam_audio_source_set_loop(_s, _loop);
    return _s;
}

/// A closed room, sizes are inner half sizes
function sa_test_room(_x, _y, _z, _m, _t = 0.3)
{
    steam_audio_mesh_create_box(-_x - _t, -_y - _t, -_z - _t, _x + _t, -_y, _z + _t, _m);
    steam_audio_mesh_create_box(-_x - _t, _y, -_z - _t, _x + _t, _y + _t, _z + _t, _m);
    steam_audio_mesh_create_box(-_x - _t, -_y, -_z - _t, -_x, _y, _z + _t, _m);
    steam_audio_mesh_create_box(_x, -_y, -_z - _t, _x + _t, _y, _z + _t, _m);
    steam_audio_mesh_create_box(-_x, -_y, -_z - _t, _x, _y, -_z, _m);
    return steam_audio_mesh_create_box(-_x, -_y, _z, _x, _y, _z + _t, _m);
}

/// Saves a recording as a wav file (16 bit) in the save folder: autotest_<name>.wav
function sa_test_wav(_b, _name)
{
    var _n = buffer_get_size(_b) div 8, _o = buffer_create(44 + _n * 4, buffer_fixed, 1);
    buffer_write(_o, buffer_text, "RIFF"); buffer_write(_o, buffer_u32, 36 + _n * 4);
    buffer_write(_o, buffer_text, "WAVEfmt "); buffer_write(_o, buffer_u32, 16);
    buffer_write(_o, buffer_u16, 1); buffer_write(_o, buffer_u16, 2);
    buffer_write(_o, buffer_u32, SAT_RATE); buffer_write(_o, buffer_u32, SAT_RATE * 4);
    buffer_write(_o, buffer_u16, 4); buffer_write(_o, buffer_u16, 16);
    buffer_write(_o, buffer_text, "data"); buffer_write(_o, buffer_u32, _n * 4);
    for (var _i = 0; _i < _n * 2; _i++) buffer_write(_o, buffer_s16, clamp(buffer_peek(_b, _i * 4, buffer_f32), -1, 1) * 32767);
    buffer_save(_o, game_save_id + "autotest_" + _name + ".wav");
    buffer_delete(_o);
}

/// Renders a scene bit by bit, calling _move(seconds) before each 1/47 s, and returns the whole sound
function sa_test_film(_seconds, _move)
{
    var _k = ceil(_seconds * SAT_RATE / SAT_FRAME), _b = buffer_create(_k * SAT_FRAME * 8, buffer_fixed, 1);
    for (var _i = 0; _i < _k; _i++)
    {
        _move(_i * SAT_FRAME / SAT_RATE);
        steam_audio_render(_b, _i * SAT_FRAME * 8, SAT_FRAME);
    }
    return _b;
}

function sa_test_echo(_kind, _quality = SteamAudioQuality.Medium)
{
    var _o = new SteamAudioReflectionSettings();
    _o.kind = _kind;
    _o.quality = _quality;
    var _r = steam_audio_reflections_start(_o);
    sa_test_check(_r == 0, $"reflections_start {_r} {steam_audio_last_error()}");
}

// ------------------------------------------------------------------------------------------------------------------ steps

/// Every call before init and after shutdown: an answer, never a crash
function sa_test_order()
{
    steam_audio_shutdown();
    sa_test_check(steam_audio_mesh_create_box(0, 0, 0, 1, 1, 1, 0) == SteamAudioError.NotInitialized, "mesh before init");
    sa_test_check(steam_audio_material_create(0, 0, 0, 0, 0, 0, 0) == SteamAudioError.NotInitialized, "material before init");
    sa_test_check(steam_audio_reflections_start() == SteamAudioError.NotInitialized, "reflections before init");
    sa_test_check(steam_audio_reflections_stop() == SteamAudioError.NotInitialized, "reflections_stop before init");
    sa_test_check(steam_audio_probes_create() == SteamAudioError.NotInitialized, "probes before init");
    sa_test_check(steam_audio_probes_use(1, true) == SteamAudioError.NotInitialized, "probes_use before init");
    sa_test_check(steam_audio_scene_clear() == SteamAudioError.NotInitialized, "scene_clear before init");
    sa_test_check(steam_audio_bake_cancel() == SteamAudioError.NotInitialized, "bake_cancel before init");
    sa_test_check(is_undefined(steam_audio_reverb_get_info()), "reverb_get_info before init");
    sa_test_check(!steam_audio_scene_is_ready(), "scene_is_ready before init");
    sa_test_check(string_length(steam_audio_last_error()) > 0, "last_error before init");
    sa_test_start();
    return true;
}

function sa_test_bad_input()
{
    var _bad = SteamAudioError.InvalidArgument, _no = SteamAudioError.InvalidHandle, _m = SteamAudioMaterial.Wood;
    var _is = function(_got, _want, _what) { sa_test_check(_got == _want, $"{_what}: {_got}, expected {_want}"); };
    _is(steam_audio_mesh_create_box(0, 0, 0, 1, 1, 0, _m), _bad, "flat box");
    _is(steam_audio_mesh_create_box(NaN, 0, 0, 1, 1, 1, _m), _bad, "box with NaN");
    _is(steam_audio_mesh_create_box(0, 0, 0, infinity, 1, 1, _m), _bad, "endless box");
    _is(steam_audio_mesh_create_box(0, 0, 0, 1, 1, 1, 99), _no, "unknown material");
    _is(steam_audio_mesh_create_box(0, 0, 0, 1, 1, 1, 12345), _no, "unknown own material");
    _is(steam_audio_material_create(0, 0, 0, 0, 0, 0, 1.5), _bad, "material above 1");
    _is(steam_audio_material_create(-0.1, 0, 0, 0, 0, 0, 0), _bad, "material below 0");
    _is(steam_audio_material_set(_m, 0, 0, 0, 0, 0, 0, 0), _no, "change a preset");
    _is(steam_audio_material_destroy(5000), _no, "destroy unknown material");
    var _b = buffer_create(36, buffer_fixed, 1);
    _is(steam_audio_mesh_create_buffer(_b, 0, 4, 12, 0, _m), _bad, "4 vertices");
    _is(steam_audio_mesh_create_buffer(_b, 0, 0, 12, 0, _m), _bad, "no vertices");
    _is(steam_audio_mesh_create_buffer(_b, 0, 6, 12, 0, _m), _bad, "triangles after the end");
    _is(steam_audio_mesh_create_buffer(_b, 0, 2147483646, 2147483647, 0, _m), _bad, "huge counts");
    _is(steam_audio_mesh_create_buffer(_b, 4, 3, 12, 0, _m), _bad, "offset over the end");
    _is(steam_audio_mesh_create_buffer(_b, -4, 3, 12, 0, _m), _bad, "offset below 0");
    _is(steam_audio_mesh_create_buffer(_b, 0, 3, 8, 0, _m), _bad, "stride 8");
    _is(steam_audio_mesh_create_buffer(_b, 0, 3, 12, 4, _m), _bad, "position outside the vertex");
    buffer_poke(_b, 0, buffer_f32, NaN);
    _is(steam_audio_mesh_create_buffer(_b, 0, 3, 12, 0, _m), _bad, "a NaN vertex");
    _is(steam_audio_render(_b, 0, 1024), _bad, "render over the end");
    buffer_delete(_b);
    var _box = steam_audio_mesh_create_box(0, 0, 0, 1, 1, 1, _m);
    _is(steam_audio_mesh_set_transform(_box, 0, 0, 0, 0, 0, 0, 1, 0, 1), _bad, "size 0");
    _is(steam_audio_mesh_set_transform(_box, 0, NaN, 0, 0, 0, 0, 1, 1, 1), _bad, "transform with NaN");
    _is(steam_audio_mesh_set_transform(777, 0, 0, 0, 0, 0, 0, 1, 1, 1), _no, "transform of no mesh");
    _is(steam_audio_mesh_create_instance(777), _no, "instance of no mesh");
    _is(steam_audio_mesh_destroy(_box), 0, "destroy");
    _is(steam_audio_mesh_destroy(_box), _no, "destroy twice");
    _is(steam_audio_source_set_occlusion(1, 7, 1, 8), _bad, "occlusion mode 7");
    _is(steam_audio_source_set_occlusion(1, SteamAudioOcclusion.Volumetric, 0, 8), _bad, "radius 0");
    _is(steam_audio_source_set_occlusion(1, SteamAudioOcclusion.Volumetric, 1, 1000), _bad, "1000 samples");
    _is(steam_audio_source_set_occlusion(999, SteamAudioOcclusion.Ray, 1, 8), _no, "occlusion of no source");
    _is(steam_audio_source_set_transmission(1, SteamAudioTransmission.Full, 0), _bad, "0 walls");
    _is(steam_audio_source_set_reverb(999, 1), _no, "reverb of no source");
    _is(steam_audio_source_set_reverb(1, -1), _bad, "reverb below 0");
    _is(steam_audio_source_set_reflections(1, 5, 1), _bad, "reflections mode 5");
    _is(steam_audio_reverb_set_mode(9), _bad, "reverb mode 9");
    var _o = new SteamAudioReflectionSettings();
    _o.rays = 1;
    _is(steam_audio_reflections_start(_o), _bad, "1 ray");
    _o.rays = undefined; _o.duration = 100;
    _is(steam_audio_reflections_start(_o), _bad, "100 seconds");
    _o.duration = undefined; _o.kind = 8;
    _is(steam_audio_reflections_start(_o), _bad, "kind 8");
    var _p = steam_audio_probes_create();
    _is(steam_audio_probes_add(_p, 0, 0, 0, 0), _bad, "probe of size 0");
    _is(steam_audio_probes_add_floor(_p, 0, 0, 0, 9, 9, 9, 0, 1, 0, 1, 0), _bad, "spacing 0");
    _is(steam_audio_probes_add_floor(_p, 0, 0, 0, 100000, 9, 100000, 0.01, 1, 0, 1, 0), _bad, "spacing far too small");
    _is(steam_audio_probes_use(_p, true), _bad, "use probes without data");
    _is(steam_audio_probes_save(_p, game_save_id + "autotest_none.probes"), _bad, "save probes without data");
    _is(steam_audio_probes_bake(_p, undefined, undefined, function(_r) {}), _bad, "bake no probes");
    _is(steam_audio_probes_load(game_save_id + "no_such_file.probes"), SteamAudioError.FileNotFound, "load no file");
    _is(steam_audio_probes_get_count(999), _no, "count of no probes");
    sa_test_check(is_undefined(steam_audio_probes_get_position(_p, 0)), "position of no probe");
    _is(steam_audio_probes_destroy(_p), 0, "destroy probes");
    _is(steam_audio_probes_destroy(_p), _no, "destroy probes twice");
    return true;
}

/// set_transform has to mean the same as matrix_build: rays through points of a turned panel, and just beside it
function sa_test_matrix()
{
    sa_test_start();
    var _s = sa_test_source(sa_test_sound(1, 0.1), 0, 0, 0), _ok = 0;
    steam_audio_source_set_occlusion(_s, SteamAudioOcclusion.Ray, 1, 1);
    steam_audio_source_play(_s);
    var _mesh = steam_audio_mesh_create_box(-1, -0.6, -0.02, 1, 0.6, 0.02, SteamAudioMaterial.Wood);
    var _sets = [[1, 2, 3, 30, 0, 0, 1, 1, 1], [0, -1, 4, 0, 50, 0, 2, 1, 1], [5, 0, 0, 0, 0, 40, 1, 2, 1], [-3, 2, 8, 25, 130, 70, 1.5, 0.8, 2],
                 [10, 4, -6, -60, 200, 15, 1, 1, 1], [0, 0, 0, 80, -35, 300, 2, 3, 1]];
    for (var _h = 0; _h < 2; _h++)
    {
        steam_audio_set_left_handed(_h == 0);
        for (var _i = 0; _i < array_length(_sets); _i++)
        {
            var _t = _sets[_i], _m = matrix_build(_t[0], _t[1], _t[2], _t[3], _t[4], _t[5], _t[6], _t[7], _t[8]);
            steam_audio_mesh_set_transform(_mesh, _t[0], _t[1], _t[2], _t[3], _t[4], _t[5], _t[6], _t[7], _t[8]);
            // three points near the panel's corners inside, three just outside
            var _pts = [[0.9, 0.5, 0], [-0.9, 0.5, 0], [0.9, -0.5, 0], [1.1, 0.5, 1], [0.9, 0.7, 1], [-1.1, -0.7, 1]];
            for (var _k = 0; _k < 6; _k++)
            {
                var _a = matrix_transform_vertex(_m, _pts[_k][0], _pts[_k][1], -3), _b = matrix_transform_vertex(_m, _pts[_k][0], _pts[_k][1], 3);
                steam_audio_listener_set_position(_a[0], _a[1], _a[2]);
                steam_audio_source_set_position(_s, _b[0], _b[1], _b[2]);
                sa_test_skip(0.01);
                var _got = steam_audio_source_get_info(_s).occlusion;
                if (_got == _pts[_k][2]) _ok++;
                else sa_test_log($"left handed {_h == 0}, set {_i}, ray {_k}: {_got}; from {_a} to {_b}; matrix {_m}");
            }
        }
    }
    sa_test_check(_ok == 72, $"set_transform like matrix_build: {_ok} of 72 rays");
    return true;
}

/// A wall lowers each tone by what its material says; a door that opens gives all of it back
function sa_test_walls()
{
    sa_test_start();
    var _tones = [200, 3000, 14000], _wood = [0.070, 0.014, 0.005], _src = [];
    for (var _i = 0; _i < 3; _i++)
    {
        _src[_i] = sa_test_source(sa_test_sound(0, 1, _tones[_i]), 0, 0, 4);
        steam_audio_source_set_occlusion(_src[_i], SteamAudioOcclusion.Ray, 1, 1);
        steam_audio_source_set_transmission(_src[_i], SteamAudioTransmission.Full, 4);
    }
    // a wall with a doorway, and a door in it: a thin box that turns around its hinge
    steam_audio_mesh_create_box(-20, -5, 2, -0.5, 5, 2.2, SteamAudioMaterial.Wood);
    steam_audio_mesh_create_box(0.5, -5, 2, 20, 5, 2.2, SteamAudioMaterial.Wood);
    var _door = steam_audio_mesh_create_box(0, -5, 0, 1, 5, 0.1, SteamAudioMaterial.Wood);
    var _line = "wood door, dB for 200 / 3000 / 14000 Hz:";
    for (var _i = 0; _i < 3; _i++)
    {
        steam_audio_mesh_set_transform(_door, -0.5, 0, 2, 0, 0, 0, 1, 1, 1);
        steam_audio_mesh_set_enabled(_door, false);
        steam_audio_source_play(_src[_i]);
        sa_test_skip(0.3);
        var _free = sa_test_render_level(0.2);
        steam_audio_mesh_set_enabled(_door, true);
        sa_test_skip(0.5);
        var _shut = sa_test_render_level(0.2), _info = steam_audio_source_get_info(_src[_i]);
        steam_audio_mesh_set_transform(_door, -0.5, 0, 2, 0, 90, 0, 1, 1, 1);
        sa_test_skip(0.5);
        var _open = sa_test_render_level(0.2);
        var _want = 20 * log10(_wood[_i]);
        _line += $" closed {string_format(_shut - _free, 1, 1)} (material {string_format(_want, 1, 1)}) open {string_format(_open - _free, 1, 2)};";
        sa_test_near(_shut - _free, _want, 3, $"closed door at {_tones[_i]} Hz");
        sa_test_near(_open - _free, 0, 0.1, $"open door at {_tones[_i]} Hz");
        sa_test_near(_info.occlusion, 0, 0.001, "occlusion of the closed door");
        sa_test_near(_i == 0 ? _info.transmission_low : (_i == 1 ? _info.transmission_mid : _info.transmission_high), _wood[_i], 0.0005, "transmission in the info");
        steam_audio_source_stop(_src[_i]);
    }
    sa_test_log(_line);

    // walls of every material, own materials, instances, triangles from a vertex buffer
    var _s = _src[0];
    steam_audio_scene_clear();
    steam_audio_source_play(_s);
    var _own = steam_audio_material_create(0.1, 0.1, 0.1, 0.1, 0.5, 0.25, 0.125);
    var _wall = steam_audio_mesh_create_box(-20, -5, 2, 23, 5, 2.2, _own);
    sa_test_skip(0.05);
    sa_test_near(steam_audio_source_get_info(_s).transmission_mid, 0.25, 0.001, "own material");
    steam_audio_material_set(_own, 0.1, 0.1, 0.1, 0.1, 0.5, 0.75, 0.125);
    sa_test_skip(0.05);
    sa_test_near(steam_audio_source_get_info(_s).transmission_mid, 0.75, 0.001, "own material changed");
    steam_audio_mesh_set_material(_wall, SteamAudioMaterial.Glass);
    sa_test_skip(0.05);
    sa_test_near(steam_audio_source_get_info(_s).transmission_mid, 0.044, 0.001, "wall of glass");
    steam_audio_mesh_set_transform(_wall, 0, 0, 50, 0, 0, 0, 1, 1, 1);
    var _copy = steam_audio_mesh_create_instance(_wall);
    sa_test_skip(0.05);
    sa_test_near(steam_audio_source_get_info(_s).occlusion, 1, 0.001, "wall moved away");
    steam_audio_mesh_set_transform(_copy, 0, 0, 1, 0, 0, 0, 1, 1, 1);
    sa_test_skip(0.05);
    sa_test_near(steam_audio_source_get_info(_s).occlusion, 0, 0.001, "its copy in the way");
    steam_audio_mesh_destroy(_wall);
    sa_test_skip(0.05);
    sa_test_near(steam_audio_source_get_info(_s).occlusion, 0, 0.001, "copy without the first one");
    steam_audio_mesh_destroy(_copy);

    vertex_format_begin();
    vertex_format_add_position_3d();
    vertex_format_add_colour();
    var _format = vertex_format_end(), _vb = vertex_create_buffer();
    vertex_begin(_vb, _format);
    var _quad = [[-9, -9], [9, -9], [9, 11], [-9, -9], [9, 11], [-9, 11]];
    for (var _i = 0; _i < 6; _i++) { vertex_position_3d(_vb, _quad[_i][0], _quad[_i][1], 2); vertex_colour(_vb, c_white, 1); }
    vertex_end(_vb);
    var _sheet = steam_audio_mesh_create_vertex_buffer(_vb, 16, 0, SteamAudioMaterial.Curtain);
    vertex_delete_buffer(_vb);
    vertex_format_delete(_format);
    sa_test_check(_sheet > 0, $"mesh from a vertex buffer {_sheet}");
    sa_test_skip(0.05);
    var _info = steam_audio_source_get_info(_s);
    sa_test_near(_info.occlusion, 0, 0.001, "sheet in the way");
    sa_test_near(_info.transmission_low, 0.7, 0.001, "sheet of curtain");

    // volumetric: a wall that hides half of a big source
    steam_audio_scene_clear();
    steam_audio_mesh_create_box(-20, -20, 2, 0, 20, 2.1, SteamAudioMaterial.Stone);
    steam_audio_source_set_occlusion(_s, SteamAudioOcclusion.Volumetric, 1, 128);
    sa_test_skip(0.05);
    sa_test_near(steam_audio_source_get_info(_s).occlusion, 0.5, 0.1, "half hidden");
    var _st = steam_audio_get_stats();
    sa_test_check(_st.meshes == 1 && _st.triangles == 12, $"stats {_st.meshes} meshes {_st.triangles} triangles");
    sa_test_check(steam_audio_scene_is_ready(), "scene_is_ready");
    return true;
}

/// A tone while a wall jumps in and out and the source walks: nothing sharper than the tone itself
function sa_test_clicks()
{
    var _sound = undefined;
    for (var _kind = 0; _kind < 4; _kind += (_kind == 1 ? 2 : 1))     // dry, parametric, convolution
    {
        sa_test_start();
        sa_test_room(6, 3, 8, SteamAudioMaterial.Brick);
        var _s = sa_test_source(sa_test_sound(0, 1, 300), 0, 0, 4);
        global.sat.wall = steam_audio_mesh_create_box(-2, -3, 2, 2, 3, 2.2, SteamAudioMaterial.Wood);
        global.sat.src = _s;
        steam_audio_source_set_volume(_s, 0.1);                         // quiet, so that the limiter stays out of it
        steam_audio_mesh_set_enabled(global.sat.wall, false);
        steam_audio_source_set_occlusion(_s, SteamAudioOcclusion.Ray, 1, 1);
        steam_audio_source_set_transmission(_s, SteamAudioTransmission.Full, 4);
        if (_kind > 0)
        {
            sa_test_echo(_kind);
            steam_audio_source_set_reverb(_s, 1);
            steam_audio_source_set_reflections(_s, SteamAudioReflections.Realtime, 1);
        }
        steam_audio_source_play(_s);
        sa_test_skip(1.5);
        var _b = sa_test_render(0.3), _still = sa_test_bend(_b);
        buffer_delete(_b);
        _b = sa_test_film(1.2, function(_t)
        {
            steam_audio_mesh_set_enabled(global.sat.wall, frac(_t * 4) > 0.5);
            steam_audio_source_set_position(global.sat.src, 3 * sin(_t * 4), 0, 4 + _t);
        });
        var _move = sa_test_bend(_b);
        buffer_delete(_b);
        sa_test_log($"clicks, echo kind {_kind}: sharpest bend still {string_format(_still, 1, 6)} moving {string_format(_move, 1, 6)}");
        sa_test_check(_move < _still * 1.8 + 0.00005 && _still < 0.001, $"a click with echo kind {_kind}");
    }
    // far too loud: bent smoothly, never past 1 and without a step
    sa_test_start();
    _sound = sa_test_source(sa_test_sound(0, 1, 300), 0, 0, 1);
    steam_audio_source_set_volume(_sound, 5);
    steam_audio_source_play(_sound);
    sa_test_skip(0.2);
    var _loud = sa_test_render(0.2), _bend = sa_test_bend(_loud), _top = 0;
    for (var _i = 0; _i < buffer_get_size(_loud); _i += 8) _top = max(_top, abs(buffer_peek(_loud, _i, buffer_f32)));
    buffer_delete(_loud);
    sa_test_log($"too loud on purpose: highest {_top}, sharpest bend {string_format(_bend, 1, 6)}");
    sa_test_check(_top > 0.8 && _top <= 1 && _bend < 0.05, "the limiter");
    return true;
}

/// A clap in a big stone hall and in a small curtained room
function sa_test_rooms(_kind)
{
    var _t = [], _rooms = [[10, 5, 10, SteamAudioMaterial.Stone, "stone_hall"], [2, 1.3, 2, SteamAudioMaterial.Curtain, "curtain_room"]], _names = ["", "parametric", "hybrid", "convolution"];
    for (var _i = 0; _i < 2; _i++)
    {
        var _r = _rooms[_i];
        sa_test_start();
        sa_test_room(_r[0], _r[1], _r[2], _r[3]);
        var _s = sa_test_source(sa_test_sound(3, 2.5), 1, 0, 1.5, false);
        sa_test_echo(_kind);
        steam_audio_source_set_reverb(_s, 1);
        sa_test_skip(0.5);
        steam_audio_source_play(_s);
        var _b = sa_test_render(2.5);
        _t[_i] = sa_test_decay(_b, 0.12);
        if (_kind != 2) sa_test_wav(_b, $"clap_{_r[4]}_{_names[_kind]}");
        buffer_delete(_b);
        var _info = steam_audio_reverb_get_info();
        sa_test_check(!is_undefined(_info) && _info.kind == _kind && _info.runs >= 2, "reverb_get_info");
        if (_kind == 1) sa_test_check(_i == 0 ? _info.time_mid > 1.5 && _info.time_mid < 2.8 : _info.time_mid < 0.4, $"reverb time of {_r[4]}: {_info.time_mid}");
    }
    sa_test_log($"echo {_names[_kind]}: stone hall {string_format(_t[0], 1, 2)} s, curtained room {string_format(_t[1], 1, 2)} s");
    sa_test_check(_t[0] > 1 && _t[0] < 3.2 && _t[1] < 0.5 && _t[0] > 4 * _t[1], $"echo times with {_names[_kind]}: {_t[0]} {_t[1]}");
    return true;
}

/// Outdoors nothing comes back; and level 0, volume 0 and stop give silence
function sa_test_no_echo()
{
    sa_test_start();
    var _s = sa_test_source(sa_test_sound(1, 1), 0, 0, 3);
    steam_audio_source_play(_s);
    sa_test_skip(0.2);
    var _dry = sa_test_render_level(0.3);
    sa_test_echo(SteamAudioReflectionType.Parametric);
    steam_audio_source_set_reverb(_s, 1);
    sa_test_skip(0.5);
    sa_test_near(sa_test_render_level(0.3), _dry, 0.2, "outdoors");
    sa_test_room(4, 2, 4, SteamAudioMaterial.Concrete);
    sa_test_skip(1);
    var _wet = sa_test_render_level(0.3);
    sa_test_check(_wet > _dry + 1, $"indoors: {_wet} dB, dry {_dry} dB");
    steam_audio_reflections_set_volume(0);
    sa_test_skip(0.1);
    sa_test_near(sa_test_render_level(0.3), _dry, 0.2, "echo volume 0");
    steam_audio_reflections_set_volume(1);
    steam_audio_reverb_set_mode(SteamAudioReflections.Off);
    sa_test_skip(3);
    sa_test_near(sa_test_render_level(0.3), _dry, 0.2, "reverb off");
    steam_audio_reverb_set_mode(SteamAudioReflections.Realtime);
    steam_audio_source_set_reflections(_s, SteamAudioReflections.Realtime, 1);
    sa_test_skip(0.5);
    sa_test_echo(SteamAudioReflectionType.Convolution);     // a second start replaces the first
    sa_test_skip(0.5);
    sa_test_check(sa_test_render_level(0.3) > _dry + 1, "started again as convolution");
    steam_audio_source_destroy(_s);                         // its echo may still ring
    sa_test_skip(0.3);
    steam_audio_reflections_stop();
    sa_test_skip(0.1);
    sa_test_check(sa_test_render_level(0.2) < -100, "silence after stop");
    sa_test_check(is_undefined(steam_audio_reverb_get_info()), "reverb_get_info after stop");
    return true;
}

/// Two rooms with a doorway at the right: bake
function sa_test_bake_start()
{
    sa_test_start();
    sa_test_room(5, 1.5, 6, SteamAudioMaterial.Plaster);
    steam_audio_mesh_create_box(-5, -1.5, 0, 3, 1.5, 0.2, SteamAudioMaterial.Concrete);
    steam_audio_mesh_create_box(4.5, -1.5, 0, 5, 1.5, 0.2, SteamAudioMaterial.Concrete);
    var _t = global.sat;
    _t.probes = steam_audio_probes_create();
    var _n = steam_audio_probes_add_floor(_t.probes, -4.8, -1.6, -5.8, 4.8, 1.6, 5.8, 1.5, 1.5, 0, 1, 0);
    sa_test_check(_n > 20 && _n < 60 && _n == steam_audio_probes_get_count(_t.probes), $"probes on the floor: {_n}");
    var _p = steam_audio_probes_get_position(_t.probes, 0);
    sa_test_near(_p.y, 0, 0.01, "height of a probe");
    steam_audio_probes_add_source_point(_t.probes, -3, 0, 3, 3);
    var _b = new SteamAudioBakeSettings();
    _b.pathing = true;
    _b.rays = 1024;
    _t.steps = 0; _t.last = 0; _t.rising = true; _t.bake = undefined; _t.t0 = get_timer();
    var _progress = function(_v) { var _g = global.sat; _g.steps++; if (_v < _g.last || _v > 1) _g.rising = false; _g.last = _v; };
    // first one that is cancelled
    var _done = function(_r) { global.sat.bake = _r; };
    sa_test_check(steam_audio_probes_bake(_t.probes, _b, _progress, _done) == 0, "bake " + steam_audio_last_error());
    sa_test_check(steam_audio_probes_bake(_t.probes, _b, _progress, _done) == SteamAudioError.Busy, "two bakes at once");
    sa_test_check(steam_audio_probes_add(_t.probes, 0, 0, 0, 1) == SteamAudioError.Busy, "add while baking");
    sa_test_check(steam_audio_probes_destroy(_t.probes) == SteamAudioError.Busy, "destroy while baking");
    steam_audio_bake_cancel();
    _t.bake_settings = _b; _t.on_progress = _progress; _t.on_done = _done;
    return true;
}

function sa_test_bake_cancelled()
{
    var _t = global.sat;
    if (is_undefined(_t.bake)) return get_timer() - _t.t0 > 60000000;
    sa_test_check(_t.bake == SteamAudioError.Busy || _t.bake == 0, $"cancelled bake says {_t.bake}");
    _t.steps = 0; _t.last = 0; _t.rising = true; _t.bake = undefined; _t.t0 = get_timer();
    var _r = steam_audio_probes_bake(_t.probes, _t.bake_settings, _t.on_progress, _t.on_done);
    sa_test_check(_r == 0, $"bake again {_r} {steam_audio_last_error()}");
    return true;
}

function sa_test_baked()
{
    var _t = global.sat;
    if (is_undefined(_t.bake)) { if (get_timer() - _t.t0 > 180000000) { sa_test_check(false, "the bake never ended"); return true; } return false; }
    sa_test_check(_t.bake == 0, $"bake ended with {_t.bake}");
    sa_test_check(_t.rising, "progress only grows, up to 1");
    sa_test_log($"bake of {steam_audio_probes_get_count(_t.probes)} probes: {(get_timer() - _t.t0) / 1000} ms, {_t.steps} progress calls");

    // save, load, broken files
    var _path = game_save_id + "autotest_rooms.probes";
    sa_test_check(steam_audio_probes_save(_t.probes, _path) == 0, "probes_save " + steam_audio_last_error());
    var _b = buffer_load(_path), _size = buffer_get_size(_b);
    sa_test_check(_size > 1000, $"file of {_size} bytes");
    sa_test_check(steam_audio_probes_load_buffer(_b, 0, _size - 10) == SteamAudioError.DecodeFailed, "file cut short");
    sa_test_check(steam_audio_probes_load_buffer(_b, 0, 10) == SteamAudioError.DecodeFailed, "10 bytes");
    sa_test_check(steam_audio_probes_load_buffer(_b, 0, _size + 10) == SteamAudioError.InvalidArgument, "more than the buffer");
    var _at = _size div 2;
    buffer_poke(_b, _at, buffer_u8, buffer_peek(_b, _at, buffer_u8) ^ 255);
    sa_test_check(steam_audio_probes_load_buffer(_b, 0, _size) == SteamAudioError.DecodeFailed, "one wrong byte");
    buffer_poke(_b, _at, buffer_u8, buffer_peek(_b, _at, buffer_u8) ^ 255);
    var _second = steam_audio_probes_load_buffer(_b, 0, _size);
    sa_test_check(_second > 0, "probes_load_buffer " + steam_audio_last_error());
    steam_audio_probes_destroy(_second);
    buffer_delete(_b);
    var _set = steam_audio_probes_load(_path);
    sa_test_check(_set > 0 && steam_audio_probes_get_count(_set) == steam_audio_probes_get_count(_t.probes), "probes_load");
    steam_audio_probes_destroy(_t.probes);
    sa_test_check(steam_audio_probes_use(_set, true) == 0, "probes_use " + steam_audio_last_error());
    sa_test_check(steam_audio_probes_add(_set, 0, 0, 0, 1) == SteamAudioError.Busy, "add while in use");

    // the way round through the doorway
    steam_audio_listener_set_position(-3, 0, -3);
    var _s = sa_test_source(sa_test_sound(0, 1, 250), -3, 0, 3);
    steam_audio_source_play(_s);
    sa_test_skip(0.2);
    var _free = sa_test_render_level(0.2);
    steam_audio_source_set_occlusion(_s, SteamAudioOcclusion.Ray, 1, 1);
    sa_test_skip(0.6);
    var _hidden = sa_test_render_level(0.2);
    sa_test_echo(SteamAudioReflectionType.Parametric);
    steam_audio_reverb_set_mode(SteamAudioReflections.Off);
    steam_audio_source_set_pathing(_s, true, 1);
    sa_test_skip(0.6);
    var _b2 = sa_test_render(0.2), _round = sa_test_level(_b2);
    buffer_delete(_b2);
    var _doorway = steam_audio_mesh_create_box(3, -1.5, 0, 4.5, 1.5, 0.2, SteamAudioMaterial.Wood);
    sa_test_skip(1);
    var _shut = sa_test_render_level(0.2);
    steam_audio_mesh_destroy(_doorway);
    sa_test_log($"paths, 250 Hz: in the open {_free} dB, behind the wall {_hidden}, round through the doorway {_round}, doorway shut {_shut}");
    sa_test_check(_round < _free - 5 && _round > _free - 25 && _round > _hidden + 20 && _shut < _round - 20, "the way round");
    steam_audio_source_set_pathing(_s, false, 0);

    // reverb from the file against live reverb
    steam_audio_source_set_occlusion(_s, SteamAudioOcclusion.Off, 1, 1);
    steam_audio_source_set_reverb(_s, 1);
    var _live = [], _got = [];
    for (var _m = 1; _m <= 2; _m++)
    {
        steam_audio_reverb_set_mode(_m);
        sa_test_skip(0.5);
        _got[_m] = steam_audio_reverb_get_info().time_mid;
    }
    sa_test_log($"reverb time live {_got[1]} s, from the probes {_got[2]} s");
    sa_test_check(_got[1] > 0.4 && abs(_got[2] / _got[1] - 1) < 0.35, $"baked reverb {_got[2]}, live {_got[1]}");
    // a source's own echo from the file
    steam_audio_source_set_reverb(_s, 0);
    steam_audio_source_set_occlusion(_s, SteamAudioOcclusion.Ray, 1, 1);
    sa_test_skip(3);
    steam_audio_source_set_reflections(_s, SteamAudioReflections.Baked, 1);
    sa_test_skip(0.6);
    var _own = sa_test_render_level(0.3);
    sa_test_check(_own > _hidden + 20, $"own echo from the file {_own}");
    steam_audio_probes_use(_set, false);
    sa_test_skip(4);
    var _none = sa_test_render_level(0.3);
    sa_test_check(_none < _own - 20, $"own echo without the file {_none}");
    sa_test_check(steam_audio_probes_destroy(_set) == 0, "destroy used probes");
    return true;
}

/// Music while a door opens and closes, and a walk past a doorway: for listening
function sa_test_recordings()
{
    var _songs = [["door_wood", SteamAudioMaterial.Wood], ["door_curtain", SteamAudioMaterial.Curtain]];
    for (var _i = 0; _i < 2; _i++)
    {
        sa_test_start();
        var _m = _songs[_i][1];
        sa_test_room(6, 1.5, 6, SteamAudioMaterial.Plaster);
        steam_audio_mesh_create_box(-6, -1.5, 0, -0.6, 1.5, 0.2, SteamAudioMaterial.Brick);
        steam_audio_mesh_create_box(0.6, -1.5, 0, 6, 1.5, 0.2, SteamAudioMaterial.Brick);
        global.sat.wall = steam_audio_mesh_create_box(0, -1.5, 0, 1.2, 1.5, 0.08, _m);
        steam_audio_listener_set_position(0.5, 0, -3);
        var _song = steam_audio_sound_load(game_save_id + "autotest_song.wav");
        var _s = sa_test_source(_song, 0, 0, 3);
        steam_audio_source_set_occlusion(_s, SteamAudioOcclusion.Volumetric, 0.4, 64);
        steam_audio_source_set_transmission(_s, SteamAudioTransmission.Full, 4);
        sa_test_echo(SteamAudioReflectionType.Convolution);
        steam_audio_reverb_set_mode(SteamAudioReflections.Off);
        steam_audio_source_set_reflections(_s, SteamAudioReflections.Realtime, 1);
        steam_audio_source_play(_s);
        var _b = sa_test_film(6, function(_t)
        {
            var _open = clamp(min(_t - 2, 5 - _t) * 2, 0, 1);     // opens at 2 s, shut again at 5 s
            steam_audio_mesh_set_transform(global.sat.wall, -0.6, 0, 0.05, 0, _open * 85, 0, 1, 1, 1);
        });
        var _shut = sa_test_level(_b, 1, 2), _open = sa_test_level(_b, 3, 4);
        sa_test_check(_open > _shut + 3, $"{_songs[_i][0]}: open {_open} dB, shut {_shut} dB");
        sa_test_log($"{_songs[_i][0]}: shut {_shut} dB, open {_open} dB");
        sa_test_wav(_b, _songs[_i][0]);
        buffer_delete(_b);
    }
    return true;
}

/// How much of one second the work for one second of sound takes. Walls: a room with 60 boxes
function sa_test_cpu(_mode)
{
    var _counts = [1, 16, 64], _names = ["walls only", "walls + parametric reverb", "walls + parametric echo of each (8 at most)", "walls + convolution reverb"];
    var _line = $"cpu, {_names[_mode]}:";
    for (var _c = 0; _c < 3; _c++)
    {
        sa_test_start();
        sa_test_room(12, 3, 12, SteamAudioMaterial.Brick);
        for (var _i = 0; _i < 54; _i++)
        {
            var _x = -10 + (_i mod 9) * 2.4, _z = -10 + (_i div 9) * 4;
            steam_audio_mesh_create_box(_x, -3, _z, _x + 0.4, 2, _z + 0.4, SteamAudioMaterial.Wood);
        }
        var _sound = sa_test_sound(1, 0.5);
        if (_mode > 0) sa_test_echo(_mode == 3 ? SteamAudioReflectionType.Convolution : SteamAudioReflectionType.Parametric, _mode == 3 ? SteamAudioQuality.Medium : SteamAudioQuality.Low);
        if (_mode == 2) steam_audio_reverb_set_mode(SteamAudioReflections.Off);
        var _src = [];
        for (var _i = 0; _i < _counts[_c]; _i++)
        {
            var _s = sa_test_source(_sound, 8 * sin(_i), 0, 8 * cos(_i * 1.7));
            steam_audio_source_set_occlusion(_s, SteamAudioOcclusion.Volumetric, 0.5, 16);
            steam_audio_source_set_transmission(_s, SteamAudioTransmission.Full, 4);
            if (_mode == 1 || _mode == 3) steam_audio_source_set_reverb(_s, 1);
            if (_mode == 2) steam_audio_source_set_reflections(_s, SteamAudioReflections.Realtime, 1);
            steam_audio_source_play(_s);
            _src[_i] = _s;
        }
        sa_test_skip(0.3);
        var _k = 47, _b = buffer_create(SAT_FRAME * 8, buffer_fixed, 1), _t0 = get_timer();
        for (var _i = 0; _i < _k; _i++)
        {
            steam_audio_listener_set_position(sin(_i / 10), 0, _i / 40);      // always moving: the echo runs every time
            steam_audio_render(_b, 0, SAT_FRAME);
        }
        var _ms = (get_timer() - _t0) / 1000, _st = steam_audio_get_stats();
        buffer_delete(_b);
        _line += $" {_counts[_c]} sources {string_format(_ms / 10, 1, 1)}% (mixing {string_format(_st.dsp_load * 100, 1, 1)}%, walls {string_format(_st.simulation_ms, 1, 2)} ms a run, echo {string_format(_st.reflections_ms, 1, 1)} ms a run);";
    }
    sa_test_log(_line);
    return true;
}

/// Stopping everything in the middle of everything
function sa_test_cleanup()
{
    for (var _i = 0; _i < 5; _i++)
    {
        sa_test_start();
        sa_test_room(5, 2, 5, SteamAudioMaterial.Wood);
        var _s = sa_test_source(sa_test_sound(1, 0.3), 0, 0, 2);
        sa_test_echo(1 + _i mod 3);
        steam_audio_source_set_reflections(_s, SteamAudioReflections.Realtime, 1);
        steam_audio_source_play(_s);
        sa_test_skip(0.2);
        var _p = steam_audio_probes_create();
        steam_audio_probes_add(_p, 0, 0, 0, 5);
        steam_audio_probes_bake(_p, undefined, undefined, function(_r) {});
        steam_audio_shutdown();      // with a bake running
    }
    // the same with the real threads
    for (var _i = 0; _i < 4; _i++)
    {
        var _r = steam_audio_init();
        if (_r != 0) { sa_test_log($"no sound device for the thread test ({_r})"); break; }
        sa_test_room(5, 2, 5, SteamAudioMaterial.Wood);
        var _s = sa_test_source(sa_test_sound(1, 0.3), 0, 0, 2);
        steam_audio_source_set_volume(_s, 0);
        sa_test_echo(1 + _i mod 3);
        steam_audio_source_set_reflections(_s, SteamAudioReflections.Realtime, 1);
        steam_audio_source_play(_s);
        sa_test_check(steam_audio_render(buffer_create(8192, buffer_fixed, 1), 0, 1024) == SteamAudioError.Unsupported, "render without offline");
        var _t0 = get_timer();
        while (get_timer() - _t0 < 150000 * _i) {}
        if (_i == 2) steam_audio_reflections_stop();
        if (_i == 3) sa_test_check(steam_audio_scene_is_ready(), "scene ready in 0.45 s");
        steam_audio_shutdown();
    }
    return true;
}

function sa_test_begin()
{
    // a short tune as a file, for the recordings
    global.sat = { passed: 0, failed: 0, at: 0, wall: 0, src: 0, probes: 0, bake: undefined };
    var _seconds = 4, _n = _seconds * SAT_RATE, _o = buffer_create(44 + _n * 2, buffer_fixed, 1);
    buffer_write(_o, buffer_text, "RIFF"); buffer_write(_o, buffer_u32, 36 + _n * 2);
    buffer_write(_o, buffer_text, "WAVEfmt "); buffer_write(_o, buffer_u32, 16);
    buffer_write(_o, buffer_u16, 1); buffer_write(_o, buffer_u16, 1);
    buffer_write(_o, buffer_u32, SAT_RATE); buffer_write(_o, buffer_u32, SAT_RATE * 2);
    buffer_write(_o, buffer_u16, 2); buffer_write(_o, buffer_u16, 16);
    buffer_write(_o, buffer_text, "data"); buffer_write(_o, buffer_u32, _n * 2);
    var _notes = [262, 330, 392, 523, 440, 392, 330, 294], _x = 1;
    for (var _i = 0; _i < _n; _i++)
    {
        var _t = _i / SAT_RATE, _k = floor(_t * 4), _u = _t * 4 - _k, _f = 2 * pi * _notes[_k mod 8] * _t;
        _x = (_x * 16807) mod 2147483647;
        var _v = (sin(_f) + 0.5 * sin(2 * _f) + 0.3 * sin(3 * _f) + 0.2 * sin(5 * _f)) * exp(-_u * 2.5) * min(1, _u * 100) * 0.25;
        _v += (_x / 2147483647 - 0.5) * exp(-frac(_t * 2) * 30) * 0.5;       // a brush on every second note: high tones
        buffer_write(_o, buffer_s16, clamp(_v, -1, 1) * 32767);
    }
    buffer_save(_o, game_save_id + "autotest_song.wav");
    buffer_delete(_o);
    global.sat.steps_list = [
        ["order", sa_test_order], ["bad input", sa_test_bad_input], ["matrix", sa_test_matrix], ["walls", sa_test_walls], ["clicks", sa_test_clicks],
        ["rooms parametric", function() { return sa_test_rooms(1); }], ["rooms hybrid", function() { return sa_test_rooms(2); }], ["rooms convolution", function() { return sa_test_rooms(3); }],
        ["no echo", sa_test_no_echo], ["bake", sa_test_bake_start], ["bake cancelled", sa_test_bake_cancelled], ["baked", sa_test_baked],
        ["recordings", sa_test_recordings], ["cleanup", sa_test_cleanup],
        ["cpu 1", function() { return sa_test_cpu(0); }], ["cpu 2", function() { return sa_test_cpu(1); }],
        ["cpu 3", function() { return sa_test_cpu(2); }], ["cpu 4", function() { return sa_test_cpu(3); }],
    ];
}

/// Runs a step. Returns true when all are done
function sa_test_step()
{
    var _t = global.sat;
    if (_t.at >= array_length(_t.steps_list)) return true;
    var _step = _t.steps_list[_t.at], _t0 = get_timer(), _done = true;
    try { _done = _step[1](); }
    catch (_e) { sa_test_check(false, $"{_step[0]} stopped: {_e.message}"); }
    if (!_done) return false;
    sa_test_log($"-- {_step[0]}: {_t.passed} passed, {_t.failed} failed, {round((get_timer() - _t0) / 1000)} ms");
    _t.at++;
    if (_t.at < array_length(_t.steps_list)) return false;
    steam_audio_shutdown();
    return true;
}
