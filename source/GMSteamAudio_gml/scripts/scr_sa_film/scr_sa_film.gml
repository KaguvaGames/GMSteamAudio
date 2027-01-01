// Unattended: makes one clip with its sound. GMSA_SHOW=clip-<name>[-<one picture in N>]
// Every picture is 1/60 second. For each the scene takes one step, Steam Audio renders the sound of that step (settings.offline: nothing is
// played), and the picture shows how loud each ear really was in it. Writes film_<name>_0001.raw... (1920 x 1080, drawn at twice the size, the two
// heaviest at 1.5 times, and made smaller; PNG when only one picture in N is asked for) and film_<name>.f32 (stereo, 32-bit float, 48000 Hz) to the save folder.

function SaFilm(_mode) constructor
{
    var _p = string_split(_mode, "-");
    clip = _p[1];
    every = array_length(_p) > 2 ? max(1, real(_p[2])) : 1;
    picture = 0; saved = 0; frames = 0; small = -1; began = false; loud = 0;
    static times = { bee: 11, church: 10, horn: 11, forest: 11, door: 10, steps: 11, rain: 8, tour: 12 };
    long = times[$ clip];
    in_house = clip == "door" || clip == "steps" || clip == "rain" || clip == "tour";
    random_set_seed(5);
    switch (clip)
    {
        case "bee": scene = new SaBee(); break;
        case "church": scene = new SaChurch(); break;
        case "horn": scene = new SaHorn(); break;
        case "forest": scene = new SaForest(); break;
        default: scene = new SaHouse(true);
    }
    if (!in_house) scene.measured = true;
    static loudness = { bee: 0.40, church: 0.80, horn: 2.4, forest: 0.62, door: 0.31, steps: 0.85, rain: 2, tour: 0.36 };     // so that no clip is too loud or too quiet
    steam_audio_set_master_volume(loudness[$ clip]);
    sound = buffer_create(48000 * 8 * (long + 1), buffer_fixed, 1);
    buffer_fill(sound, 0, buffer_f32, 0, 48000 * 8 * (long + 1));       // GameMaker only saves what it wrote itself: write everything once

    /// One picture's worth of time. Returns false when the clip is over
    static step = function()
    {
        if (in_house && !scene.ready) return true;          // the bake runs on its own thread
        if (picture >= long * 60) return false;
        act(picture / 60, 1 / 60);
        var _from = frames, _sum = [0, 0], _e, _i;
        while (frames < (picture + 1) * 800)
        {
            steam_audio_render(sound, frames * 8, 256);
            frames += 256;
        }
        if (!in_house && frames > _from)
        {
            for (_e = 0; _e < 2; _e++)
            {
                for (_i = _from; _i < frames; _i += 2) _sum[_e] += sqr(buffer_peek(sound, _i * 8 + _e * 4, buffer_f32));
                _sum[_e] = sqrt(_sum[_e] * 2 / (frames - _from));
            }
            loud = max(loud, _sum[0], _sum[1]);
            scene.hear(_sum[0], _sum[1], 1 / 60);
        }
        began = true;
        picture++;
        return true;
    };
    static keep = function()
    {
        if (!began || (picture - 1) mod every != 0) return;
        if (!surface_exists(small)) small = surface_create(1920, 1080);
        var _big = scene.draw_canvas(every > 4 ? 1920 : (clip == "horn" || clip == "forest" ? 2880 : 3840)), _f = gpu_get_tex_filter();
        surface_set_target(small);
        gpu_set_tex_filter(true);
        gpu_set_blendenable(false);
        draw_surface_stretched(_big, 0, 0, 1920, 1080);
        gpu_set_blendenable(true);
        gpu_set_tex_filter(_f);
        surface_reset_target();
        saved++;
        var _name = "film_" + clip + "_" + string_replace_all(string_format(saved, 4, 0), " ", "0");
        if (every > 1) surface_save(small, _name + ".png");
        else
        {
            // the whole film: raw pictures (4 bytes each), because writing a PNG takes much longer than drawing it
            var _raw = buffer_create(1920 * 1080 * 4, buffer_fixed, 1);
            buffer_get_surface(_raw, small, 0);
            buffer_save(_raw, _name + ".raw");
            buffer_delete(_raw);
        }
        draw_surface_stretched(small, 0, 0, display_get_gui_width(), display_get_gui_height());
    };
    static done = function()
    {
        buffer_save_ext(sound, "film_" + clip + ".f32", 0, long * 48000 * 8);
        var _peak = [0, 0], _sum = [0, 0], _v, _n = long * 48000;
        for (var _i = 0; _i < _n * 2; _i++) { _v = abs(buffer_peek(sound, _i * 4, buffer_f32)); _peak[_i & 1] = max(_peak[_i & 1], _v); _sum[_i & 1] += _v * _v; }
        show_debug_message("film: " + clip + ", " + string(saved) + " pictures, peak " + string(_peak) + ", mean " + string([sqrt(_sum[0] / _n), sqrt(_sum[1] / _n)]) + ", loudest step " + string(loud));
        buffer_delete(sound);
        scene.free();
    };
    static act = function(_t, _dt)
    {
        static now = function(_t, _a) { return _t >= _a - 1 / 120 && _t < _a + 1 / 120; };
        var _s = scene, _first = picture == 0, _c, _i, _a;
        switch (clip)
        {
            case "bee":
                // round the head three times, close to one ear and then the other, and at last it sits down on the head
                _a = -2.2 + 2.25 * _t;
                _s.aim = [2.05 * sin(_a), 0.30 + 0.38 * sin(_t * 1.9), 1.85 * cos(_a)];
                if (_t > 7.9) { _c = sa_ease(7.9, 9.3, _t); _s.aim = [lerp(_s.aim[0], 0, _c), lerp(_s.aim[1], 1.42, _c), lerp(_s.aim[2], 0.25, _c)]; _s.nearest = lerp(1.66, 1.42, _c); }
                if (_first) { repeat (40) _s.step(1 / 60); _s.next_blink = 1.1; }
                _s.happy = sa_ease(9.2, 9.8, _t);
                steam_audio_source_set_volume(_s.buzz, 1.3 * (1 - 0.75 * sa_ease(9.2, 9.9, _t)));
                _c = sa_path([[0, -0.9, 0.30, 5.3], [5, 0.9, 0.55, 5.7], [8, 0.3, 0.35, 5.0], [11, 0.1, 0.25, 4.1]], _t);
                _s.eye = [_c[0], _c[1], _c[2]];
                _s.look = [0, lerp(0.15, 0.12, _t / 11), 0];
                _s.lens = 2;
                break;
            case "church":
                if (now(_t, 0.1) || now(_t, 2.8) || now(_t, 5.5)) _s.ring();
                if (_first) { _s.ago = 2.6; _s.push = 1; }
                _c = sa_path([[0, -1.9, 2.5, 6.6, 4.5, -8, 1.55], [3.5, -1.0, 1.7, 5.0, 4.1, -8, 1.32], [7, 1.2, 1.5, 3.4, 4.3, -10, 1.22], [10, 1.3, 2.1, 2.9, 5.0, -13, 1.20]], _t);
                _s.eye = [_c[0], _c[1], _c[2]];
                _s.look = [0, _c[3], _c[4]];
                _s.lens = _c[5];
                break;
            case "horn":
                _s.angle = -1.9 + 1.62 * _t;
                if (_t > 8.4) _s.angle = lerp(-1.9 + 1.62 * 8.4, 4 * pi, 1 - power(1 - clamp((_t - 8.4) / 1.3, 0, 1), 2));
                _c = sa_path([[0, -2.3, 1.75, 6.2, 1.10], [5, 1.5, 2.1, 6.9, 1.12], [8.6, 0.6, 1.85, 6.3, 1.15], [11, 0.1, 1.80, 5.9, 1.18]], _t);
                _s.eye = [_c[0], _c[1], _c[2]];
                _s.look = [0, _c[3], 0];
                _s.lens = 2.15;
                steam_audio_source_set_volume(_s.music, 3.2 * (1 - sa_ease(10.5, 11, _t)));
                break;
            case "forest":
                if (_first) { _s.fox.z = -0.8; repeat (70) _s.step(1 / 60); }
                _c = sa_path([[0, 1.9, 1.5, 3.0, 0.7], [3.5, -0.9, 2.3, 4.0, 0.7], [7.5, 1.0, 3.4, 5.0, 0.4], [11, 0.2, 5.6, 6.6, -0.6]], _t);
                _s.eye = [_c[0], _c[1], _s.fox.z + _c[2]];
                _s.look = [_c[0] * 0.1, _c[3], _s.fox.z - 2.6];
                _s.lens = 1.6;
                break;
            case "door":
                if (_first) { _s.play(); _s.time = 1; _s.fox.x = 4.3; _s.fox.z = 3.0; _s.fox.angle = 90; _s.go(7.0, 3.4); }
                if (now(_t, 2.7)) _s.use_door(0);
                if (now(_t, 6.3)) _s.use_door(1);
                _c = sa_path([[0, 8.3, 4.6, 7.6], [4, 7.5, 3.9, 6.6], [10, 6.3, 4.1, 7.2]], _t);
                _s.own_camera = 1;
                _s.eye = _c;
                _s.look = [5.5, 0.35, 2.7];
                break;
            case "steps":
                if (_first)
                {
                    _s.play(); _s.time = 1; _s.fox.x = 3.9; _s.fox.z = 6.5; _s.fox.angle = 90; _s.go(9.6, 6.8);
                    steam_audio_source_set_volume(_s.music, 0.05);
                    steam_audio_source_set_volume(_s.water, 0.25);
                    steam_audio_source_set_volume(_s.rain, 0.6);
                    steam_audio_source_set_volume(_s.steps, 2.2);
                }
                if (now(_t, 5.2)) _s.go(9.5, 2.0);
                // the camera walks along
                if (_first) { _s.look = [_s.fox.x, 0.4, _s.fox.z]; }
                _c = 1 - exp(-_dt * 3);
                _s.own_camera = 1;
                _s.look = [lerp(_s.look[0], _s.fox.x, _c), 0.35, lerp(_s.look[2], _s.fox.z - 0.2, _c)];
                _s.eye = [_s.look[0] + 1.4 - 0.25 * _t, 4.1, _s.look[2] + 4.2];
                break;
            case "rain":
                if (_first) { _s.play(); _s.time = 1; _s.fox.x = 5.0; _s.fox.z = 6.6; _s.fox.angle = -90; _s.go(0.9, 6.9); steam_audio_source_set_volume(_s.music, 0.4); }
                _s.zoom = 0.62 + 0.24 * sa_ease(0.5, 5, _t);
                break;
            case "tour":
                if (_first) { _s.play(); _s.time = 1; _s.fox.x = 3.4; _s.fox.z = 3.0; _s.fox.angle = 90; _s.go(9.05, 2.1); }
                if (now(_t, 5.0)) _s.go(9.6, 6.9);
                if (now(_t, 8.9) || now(_t, 10.5)) _s.meow();
                _s.zoom = 0.60 * (1 - sa_ease(0.4, 3.4, _t)) + 0.34 * sa_ease(7.2, 11, _t);
                break;
        }
        _s.step(_dt);
    };
}
