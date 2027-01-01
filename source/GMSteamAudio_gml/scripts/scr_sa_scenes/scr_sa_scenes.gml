// Four small scenes that show what Steam Audio does: a bee round your head, a bell in a cathedral, a horn that turns, and a wood with 64 sounds
// at once. Each is a struct with step(seconds), draw_canvas(width) and free(); a shader draws the picture. 1 unit = 1 metre; x goes right,
// y up, z comes towards you: what is left in the picture is left in your headphones.
// `heard` is how loud each ear hears. The film measures it in the sound itself (scr_sa_film); on the page it is worked out from where things are.

function sa_scene_sound(_name) { return sa_house_sound("../scenes/" + _name); }

function SaScene(_shader, _gain) constructor
{
    shader = _shader;
    gain = _gain;                   // what makes `heard` reach 1
    time = 0;
    heard = [0, 0];
    measured = false;
    canvas = -1; soft = -1; soft2 = -1;
    sources = [];
    sounds = [];
    glow = [0.55, 0.55];            // what bleeds, and how much
    eye = [0, 1, 6]; look = [0, 1, 0]; lens = 1.8;
    hint = "";

    steam_audio_set_units(1);
    steam_audio_set_left_handed(false);
    steam_audio_scene_clear();

    static sound = function(_handle) { array_push(sounds, _handle); return _handle; };
    static source = function(_sound, _x, _y, _z, _loop, _volume)
    {
        var _s = sa_check(steam_audio_source_create(_sound), "source_create");
        steam_audio_source_set_loop(_s, _loop);
        steam_audio_source_set_volume(_s, _volume);
        steam_audio_source_set_position(_s, _x, _y, _z);
        array_push(sources, _s);
        return _s;
    };
    static uniform = function(_name, _a, _b = undefined, _c = 0, _d = 0)
    {
        var _u = shader_get_uniform(shader, _name);
        if (is_array(_a)) shader_set_uniform_f_array(_u, _a);
        else shader_set_uniform_f(_u, _a, _b, _c, _d);
    };
    /// The ears move to where they should be at once or bit by bit
    static hear = function(_l, _r, _dt)
    {
        _l = clamp(_l * gain, 0, 1);
        _r = clamp(_r * gain, 0, 1);
        heard[0] += (_l - heard[0]) * (1 - exp(-_dt * (_l > heard[0] ? 40 : 9)));
        heard[1] += (_r - heard[1]) * (1 - exp(-_dt * (_r > heard[1] ? 40 : 9)));
    };
    static draw_canvas = function(_pixels)
    {
        var _high = round(_pixels * 9 / 16), _i;
        if (surface_exists(canvas) && surface_get_width(canvas) != _pixels) surface_free(canvas);
        if (!surface_exists(canvas)) canvas = surface_create(_pixels, _high);
        surface_set_target(canvas);
        shader_set(shader);
        uniform("u_view", 16 / 9, time, lens, 0);
        uniform("u_eye", eye);
        uniform("u_look", look);
        put();
        gpu_set_blendenable(false);
        sa_draw_strips(_pixels, _high);
        gpu_set_blendenable(true);
        shader_reset();
        surface_reset_target();
        // the bright parts bleed
        if (!surface_exists(soft)) soft = surface_create(480, 270);
        if (!surface_exists(soft2)) soft2 = surface_create(480, 270);
        var _u = shader_get_uniform(shd_sa_glow, "u_step"), _f = gpu_get_tex_filter();
        gpu_set_tex_filter(true);
        gpu_set_blendenable(false);
        for (_i = 0; _i < 4; _i++)
        {
            surface_set_target(_i mod 2 ? soft : soft2);
            shader_set(shd_sa_glow);
            var _far = _i < 2 ? 1.3 : 3.6;
            shader_set_uniform_f(_u, _i mod 2 ? 0 : _far / 480, _i mod 2 ? _far / 270 : 0, _i == 0 ? glow[0] : 0, 1);
            draw_surface_stretched(_i == 0 ? canvas : (_i mod 2 ? soft2 : soft), 0, 0, 480, 270);
            shader_reset();
            surface_reset_target();
        }
        gpu_set_blendenable(true);
        surface_set_target(canvas);
        gpu_set_blendmode(bm_add);
        draw_surface_stretched_ext(soft, 0, 0, _pixels, _high, c_white, glow[1]);
        gpu_set_blendmode(bm_normal);
        gpu_set_colorwriteenable(false, false, false, true);        // the picture stays solid
        draw_set_colour(c_white);
        draw_rectangle(-1, -1, _pixels + 1, _high + 1, false);
        gpu_set_colorwriteenable(true, true, true, true);
        surface_reset_target();
        gpu_set_tex_filter(_f);
        return canvas;
    };
    static draw = function(_x, _y, _w, _h, _pixels)
    {
        draw_canvas(_pixels);
        gpu_set_tex_filter(true);
        draw_surface_stretched(canvas, _x, _y, _w, _h);
        gpu_set_tex_filter(false);
    };
    static press = function(_x, _y) {};
    static free_scene = function()
    {
        for (var _i = 0; _i < array_length(sources); _i++) steam_audio_source_destroy(sources[_i]);
        for (var _i = 0; _i < array_length(sounds); _i++) steam_audio_sound_destroy(sounds[_i]);
        steam_audio_reflections_stop();
        steam_audio_scene_clear();
        var _all = [canvas, soft, soft2];
        for (var _i = 0; _i < 3; _i++) if (surface_exists(_all[_i])) surface_free(_all[_i]);
    };
    static free = function() { free_scene(); };
}

/// Fills the picture in strips, one after the other. For the big pictures of a film it waits for the graphics card after each strip:
/// Windows resets a card that works on one thing for more than two seconds
function sa_draw_strips(_w, _h)
{
    static tiny = -1;
    var _film = _w > 2000, _n = max(1, ceil(_w * _h / (_film ? 150000 : 300000)));
    if (_film && !surface_exists(tiny)) tiny = surface_create(8, 8);
    for (var _i = 0; _i < _n; _i++)
    {
        var _a = _i / _n, _b = (_i + 1) / _n;
        draw_primitive_begin_texture(pr_trianglestrip, -1);
        draw_vertex_texture(0, _a * _h, 0, _a);
        draw_vertex_texture(_w, _a * _h, 1, _a);
        draw_vertex_texture(0, _b * _h, 0, _b);
        draw_vertex_texture(_w, _b * _h, 1, _b);
        draw_primitive_end();
        if (_film) { draw_flush(); surface_getpixel(tiny, 1, 1); }       // reading anything back waits until all before it is drawn
    }
}

function sa_ease(_a, _b, _t) { var _k = clamp((_t - _a) / (_b - _a), 0, 1); return _k * _k * (3 - 2 * _k); }

/// A camera through points [time, value, value...], with soft moves between them
function sa_path(_points, _t)
{
    var _i = 0, _n = array_length(_points), _r = [];
    while (_i < _n - 2 && _points[_i + 1][0] < _t) _i++;
    var _a = _points[_i], _b = _points[min(_i + 1, _n - 1)], _k = _a == _b ? 0 : sa_ease(_a[0], _b[0], _t);
    for (_i = 1; _i < array_length(_a); _i++) array_push(_r, lerp(_a[_i], _b[_i], _k));
    return _r;
}

// ---- the bee ------------------------------------------------------------------------------------------------------------------------

function SaBee() : SaScene(shd_sa_bee, 2.3) constructor
{
    hint = "Move the bee. It sounds where you see it, also behind the head (press)";
    glow = [0.62, 0.45];
    buzz = source(sound(sa_scene_sound("bee")), 0, 0, 1, true, 1.3);
    steam_audio_source_set_hrtf_interpolation(buzz, SteamAudioHrtfInterpolation.Bilinear);
    steam_audio_source_set_distance_model(buzz, SteamAudioDistanceModel.Inverse, 0.35, 100);
    steam_audio_listener_set_position(0, 0, 0);
    steam_audio_listener_set_orientation(0, 0, -1, 0, 1, 0);
    at = [-1.9, 0.3, 0.9]; was = [-1.9, 0.3, 0.9]; aim = [-1.9, 0.3, 0.9];
    turned = 0; blink = 0; next_blink = 2; happy = 0; behind = false;
    nearest = 1.66;             trail = array_create(64, 0);
    steps = 0;
    steam_audio_source_play(buzz);

    static step = function(_dt)
    {
        time += _dt;
        was = [at[0], at[1], at[2]];
        for (var _i = 0; _i < 3; _i++) at[_i] += (aim[_i] - at[_i]) * (1 - exp(-_dt * 7));
        var _far = point_distance_3d(0, 0, 0, at[0], at[1], at[2]);
        if (_far < nearest) for (var _i = 0; _i < 3; _i++) at[_i] *= nearest / _far;
        var _vx = (at[0] - was[0]) / _dt, _vz = (at[2] - was[2]) / _dt;
        if (abs(_vx) + abs(_vz) > 0.15) turned += degtorad(angle_difference(radtodeg(-arctan2(_vx, _vz)), radtodeg(turned))) * (1 - exp(-_dt * 9));
        next_blink -= _dt;
        if (next_blink < 0) next_blink = 1.6 + random(2.4);
        blink = next_blink < 0.14 ? sin(next_blink / 0.14 * pi) : 0;
        // one world unit of the picture is a third of a metre
        steam_audio_source_set_position(buzz, at[0] / 3, at[1] / 3, at[2] / 3);
        steam_audio_source_set_pitch(buzz, 1 + 0.02 * sin(time * 3.1) + clamp(point_distance(0, 0, _vx, _vz) * 0.012, 0, 0.06));
        if (!measured)
        {
            var _side = at[0] / max(_far, 1), _k = 0.50 / _far;
            hear(_k * (0.55 - 0.45 * _side), _k * (0.55 + 0.45 * _side), _dt);
        }
        if (++steps mod 2 == 0)
        {
            array_delete(trail, 60, 4);
            array_insert(trail, 0, at[0], at[1], at[2], 0.9);
            for (var _i = 0; _i < 16; _i++) trail[_i * 4 + 3] = 0.85 * (1 - _i / 16) * (_i > 1);
        }
    };
    static put = function()
    {
        uniform("u_bee", at[0], at[1], at[2], turned);
        uniform("u_heard", heard[0], heard[1], blink, happy);
        uniform("u_trail", trail);
    };
    static play = function(_dt, _mx, _my, _held)
    {
        eye = [0.25 * sin(time * 0.4), 0.35, 5.9]; look = [0, 0.15, 0]; lens = 2;
        var _x = (_mx * 2 - 1) * 16 / 9 * 2.95, _y = (1 - _my * 2) * 2.95;
        aim = [clamp(_x, -3.6, 3.6), clamp(_y + 0.15, -1.1, 1.9), _held ? -1.7 : 1.55 - 0.35 * min(3, abs(_x))];
        step(_dt);
    };
}

// ---- the bell ------------------------------------------------------------------------------------------------------------------------

function SaChurch() : SaScene(shd_sa_church, 2.6) constructor
{
    hint = "Press: the bell rings. The fox walks where you press the floor";
    glow = [0.60, 0.50];
    fox = { x: 0.35, z: 1.5, angle: 180, step: 0, goal: -2.6 };
    swing = 0; push = 0; ago = 100; before = 100; strokes = [];
    var _st = SteamAudioMaterial.Stone, _all = [[-9, -0.4, -33.5, 9, 0, 11], [-9, 12.6, -33.5, 9, 13, 11], [-9, 0, -33.5, -8.6, 12.6, 11], [8.6, 0, -33.5, 9, 12.6, 11],
        [-8.6, 0, -33.5, 8.6, 12.6, -33], [-8.6, 0, 10.6, 8.6, 12.6, 11]];
    for (var _i = 0; _i < 6; _i++) { var _b = _all[_i]; sa_check(steam_audio_mesh_create_box(_b[0], _b[1], _b[2], _b[3], _b[4], _b[5], _st), "mesh_create_box"); }
    // the piers, and the wall over the arches
    for (var _z = -30; _z <= 10; _z += 5) for (var _s = -1; _s <= 1; _s += 2) steam_audio_mesh_create_box(_s * 4.35 - 0.5, 0, _z - 0.7, _s * 4.35 + 0.5, 6.2, _z + 0.7, _st);
    for (var _s = -1; _s <= 1; _s += 2) steam_audio_mesh_create_box(_s * 4.35 - 0.3, 6.2, -33, _s * 4.35 + 0.3, 12.6, 10.6, _st);
    var _o = new SteamAudioReflectionSettings();
    _o.kind = SteamAudioReflectionType.Convolution;
    _o.quality = SteamAudioQuality.High;
    sa_check(steam_audio_reflections_start(_o), "reflections_start");
    bell = source(sound(sa_scene_sound("bell")), 0, 5.4, -8, false, 2.2);
    bell2 = source(sounds[0], 0, 5.4, -8, false, 2.2);      // the next stroke does not cut the last one off
    steps = source(sound(sa_house_sound("step")), 0, 0.1, 0, false, 0.5);
    for (var _i = 0; _i < 3; _i++) { steam_audio_source_set_reflections(sources[_i], SteamAudioReflections.Realtime, _i < 2 ? 0.9 : 1.4); steam_audio_source_set_distance_model(sources[_i], SteamAudioDistanceModel.Inverse, 2, 1000); }
    turn_bell = false;

    static ring = function()
    {
        var _s = turn_bell ? bell2 : bell;
        turn_bell = !turn_bell;
        steam_audio_source_stop(_s);
        steam_audio_source_play(_s);
        before = ago;
        ago = 0;
        push = 1;
    };
    static step = function(_dt)
    {
        time += _dt;
        ago += _dt;
        before += _dt;
        push *= exp(-_dt * 0.30);
        swing = 0.36 * push * cos(ago * 2 * pi / 2.7);
        var _far = fox.goal - fox.z;
        if (abs(_far) > 0.05)
        {
            fox.angle += clamp(angle_difference(_far > 0 ? 0 : 180, fox.angle), -360 * _dt, 360 * _dt);
            var _go = sign(_far) * min(abs(_far), 1.35 * _dt), _was = floor(fox.step * 2);
            fox.z += _go;
            fox.step += abs(_go) / 1.3;
            if (floor(fox.step * 2) != _was)
            {
                steam_audio_source_stop(steps);
                steam_audio_source_set_position(steps, fox.x, 0.1, fox.z);
                steam_audio_source_play(steps);
            }
        }
        else fox.step = round(fox.step * 2) / 2;
        steam_audio_listener_set_position(fox.x, 1.1, fox.z);
        steam_audio_listener_set_orientation(0, 0, -1, 0, 1, 0);
        if (!measured) { var _k = 0.37 * exp(-ago * 0.9); hear(_k, _k, _dt); }
    };
    static put = function()
    {
        uniform("u_who", fox.x, fox.z, -degtorad(fox.angle), fox.step);
        uniform("u_heard", heard[0], heard[1], 0, 0);
        uniform("u_bell", swing, min(ago, 50), min(before, 50), -0.75 * push * cos(ago * 2 * pi / 2.7 - 0.6));
    };
    static play = function(_dt, _mx, _my, _held)
    {
        if (time == 0) ring();
        eye = [-1.1 + 0.5 * sin(time * 0.15), 1.8, fox.z + 5.0]; look = [0, 3.9, fox.z - 7.5]; lens = 1.35;
        step(_dt);
    };
    static press = function(_x, _y) { if (_y > 0.72) fox.goal = clamp(fox.goal + (_x < 0.5 ? -3 : 3), -9, 4); else ring(); };
}

// ---- the horn ------------------------------------------------------------------------------------------------------------------------

function SaHorn() : SaScene(shd_sa_horn, 3.6) constructor
{
    hint = "Drag to turn the horn: it sounds forwards, like a lamp";
    glow = [0.66, 0.50];
    angle = -2.2; drag = undefined; spin = 0.9;
    eye = [0.6, 1.9, 7.6]; look = [0, 1.35, 0]; lens = 1.75;
    music = source(sound(sa_house_sound("waltz")), 0, 1.95, 0, true, 3.2);
    steam_audio_source_set_distance_model(music, SteamAudioDistanceModel.Inverse, 2, 1000);
    steam_audio_source_set_directivity(music, 0.42, 2.4);
    steam_audio_source_play(music);

    static step = function(_dt)
    {
        time += _dt;
        steam_audio_source_set_orientation(music, -sin(angle), 0.1, cos(angle), 0, 1, 0);
        steam_audio_listener_set_position(eye[0], eye[1], eye[2]);
        steam_audio_listener_set_orientation(look[0] - eye[0], look[1] - eye[1], look[2] - eye[2], 0, 1, 0);
        if (!measured)
        {
            var _c = (-sin(angle) * eye[0] + cos(angle) * eye[2]) / max(0.1, point_distance(0, 0, eye[0], eye[2])), _k = 0.27 * power(abs(0.58 + 0.42 * _c), 2.4);
            hear(_k, _k, _dt);
        }
    };
    static put = function() { uniform("u_horn", angle, 0.42, 2.4, max(heard[0], heard[1])); };
    static play = function(_dt, _mx, _my, _held)
    {
        eye = [0.6 * sin(time * 0.2), 1.9, 7.6];
        if (_held && !is_undefined(drag)) spin = (_mx - drag) * -7 / max(_dt, 0.005);
        else if (!_held) spin += (0.9 - spin) * (1 - exp(-_dt * 0.8));
        drag = _held ? _mx : undefined;
        angle += spin * _dt;
        step(_dt);
    };
}

// ---- the wood ------------------------------------------------------------------------------------------------------------------------

function SaForest() : SaScene(shd_sa_forest, 2.6) constructor
{
    hint = "64 sounds at once, each in its own place. Press left or right of the fox, or use A, D and W, S";
    glow = [0.50, 0.55];
    fox = { x: 0, z: -1.2, angle: 180, step: 0 };
    wood = []; beat = 0; count = 0; notes = -1;
    bits = buffer_create(256, buffer_fixed, 1);
    static BEAT = 0.15;
    var _snd = sound(sa_scene_sound("note"));
    static scale = [12, 10, 7, 5, 3, 0, -2, -5, -7, -9, -12, -14];      // half tones from A4: a pentatonic scale, so that everything fits together
    for (var _k = 0; _k < 64; _k++)
    {
        // the same sums as in the shader: whole numbers, so that both agree
        var _cx = _k mod 8 - 4, _cz = _k div 8 - 8, _deep = pick(_k, 28, 29, 17);
        var _x = (_cx + 0.25 + 0.5 * pick(_k, 12, 37, 11)) * 2.5, _z = (_cz + 0.25 + 0.5 * pick(_k, 20, 23, 5)) * 2.5;
        _x += _x < 0 ? -0.75 : 0.75;
        var _n = floor(_deep * 12), _s = source(_snd, _x, 0.5, _z, false, 0.9);
        steam_audio_source_set_pitch(_s, power(2, scale[_n] / 12));
        steam_audio_source_set_distance_model(_s, SteamAudioDistanceModel.Inverse, 1.5, 1000);
        array_push(wood, { s: _s, px: _x, pz: _z, note: _n, ago: 100 });
    }
    static pick = function(_k, _a, _b, _d) { return ((_k * _k * _a + _k * _b + _d) mod 64) / 64; };

    /// Lets the mushroom sound that fits best: near the fox, near the note we look for, and not one that has just sounded
    static sing = function(_note, _ahead)
    {
        var _best = undefined, _v = 1000000;
        for (var _i = 0; _i < 64; _i++)
        {
            var _w = wood[_i], _k = abs(_w.note - _note) * 0.8 + point_distance(_w.px, _w.pz, fox.x, fox.z - _ahead) * 0.55 + (_w.ago < 1.6 ? 100 : 0);
            if (_k < _v) { _v = _k; _best = _w; }
        }
        steam_audio_source_stop(_best.s);
        steam_audio_source_play(_best.s);
        _best.ago = 0;
    };
    static step = function(_dt, _gx = 0, _gz = -1)
    {
        time += _dt;
        for (var _i = 0; _i < 64; _i++) wood[_i].ago += _dt;
        beat -= _dt;
        if (beat <= 0)
        {
            beat += BEAT;
            // up and down the scale in waves; a deep one on every eighth, and sometimes two at once
            sing(5.5 - 5 * sin(count * 2 * pi / 16) + 1.5 * sin(count * 2 * pi / 5), 1.6);
            if (count mod 8 == 0) sing(11, 3);
            if (count mod 8 == 4) sing(9, 3);
            if (count mod 4 == 2) sing(2, 4);
            count++;
        }
        if (_gx != 0 || _gz != 0)
        {
            var _go = 1.3 * _dt;
            fox.x = clamp(fox.x + _gx * _go, -0.75, 0.75);
            fox.z = clamp(fox.z + _gz * _go, -18.5, -0.8);
            fox.step += _go / 1.25;
            fox.angle += clamp(angle_difference(radtodeg(arctan2(_gx, _gz)), fox.angle), -240 * _dt, 240 * _dt);
        }
        steam_audio_listener_set_position(fox.x, 1.1, fox.z);
        steam_audio_listener_set_orientation(0, 0, -1, 0, 1, 0);
        if (!measured)
        {
            var _l = 0, _r = 0;
            for (var _i = 0; _i < 64; _i++)
            {
                var _w = wood[_i], _far = max(1.5, point_distance(_w.px, _w.pz, fox.x, fox.z)), _k = 0.3 * exp(-_w.ago * 2.6) / _far, _side = (_w.px - fox.x) / _far;
                _l += _k * (0.55 - 0.45 * _side);
                _r += _k * (0.55 + 0.45 * _side);
            }
            hear(_l, _r, _dt);
        }
    };
    static put = function()
    {
        buffer_seek(bits, buffer_seek_start, 0);
        for (var _i = 0; _i < 64; _i++)
        {
            var _v = floor(min(wood[_i].ago, 7.9) * 8192);
            buffer_write(bits, buffer_u8, _v div 256);
            buffer_write(bits, buffer_u8, _v mod 256);
            buffer_write(bits, buffer_u8, 0);
            buffer_write(bits, buffer_u8, 255);
        }
        if (!surface_exists(notes)) notes = surface_create(8, 8);
        buffer_set_surface(bits, notes, 0);
        var _stage = shader_get_sampler_index(shader, "u_notes");
        texture_set_stage(_stage, surface_get_texture(notes));
        gpu_set_tex_filter_ext(_stage, false);
        gpu_set_tex_repeat_ext(_stage, false);
        uniform("u_who", fox.x, fox.z, -degtorad(fox.angle), fox.step);
        uniform("u_heard", heard[0], heard[1], 0, 0);
    };
    going = [0, 0];
    static play = function(_dt, _mx, _my, _held)
    {
        var _gx = keyboard_check(ord("D")) - keyboard_check(ord("A")), _gz = keyboard_check(ord("S")) - keyboard_check(ord("W"));
        if (_held) { _gx = _mx < 0.4 ? -1 : (_mx > 0.6 ? 1 : 0); _gz = _my > 0.75 ? 1 : -1; }
        eye = [0.9 * sin(time * 0.15), 2.0, fox.z + 3.9]; look = [0, 0.8, fox.z - 2.6]; lens = 1.7;
        step(_dt, _gx, _gz);
    };
    static free = function()
    {
        free_scene();
        buffer_delete(bits);
        if (surface_exists(notes)) surface_free(notes);
    };
}
