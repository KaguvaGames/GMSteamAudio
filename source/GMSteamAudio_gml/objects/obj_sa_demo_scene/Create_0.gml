/// 3D scene: walk among looping emitters; click to fire one-shots with play_at + end callbacks.
sa_demo_set_scale(32);           // 32 px = 1 m: the room is 40 x 22 m

px = 640;
py = 400;
pdir = 90;
step_dist = 0;

// looping emitters: [x, y, sound, label, colour]
emitters = [];
var _defs = [
    [200, 160, global.sa_snd.engine, "generator", make_colour_rgb(255, 120, 90)],
    [1080, 180, global.sa_snd.music, "radio", make_colour_rgb(120, 220, 140)],
    [1000, 560, global.sa_snd.noise, "fountain", make_colour_rgb(110, 170, 255)],
];
for (var _i = 0; _i < array_length(_defs); _i++)
{
    var _d = _defs[_i];
    var _s = sa_check(steam_audio_source_create(_d[2]), "source_create");
    steam_audio_source_set_loop(_s, true);
    steam_audio_source_set_volume(_s, _d[2] == global.sa_snd.noise ? 0.6 : 1);
    steam_audio_source_set_air_absorption(_s, true);
    sa_demo_source_at(_s, _d[0], _d[1]);
    steam_audio_source_set_time(_s, random(1));   // not all in phase
    steam_audio_source_play(_s);
    array_push(emitters, { src: _s, x: _d[0], y: _d[1], label: _d[3], col: _d[4], on: true });
}

// one-shot rings: a callback removes each when its sound ends (shows end callbacks firing on the game thread)
rings = [];
ended_count = 0;
master = steam_audio_get_master_volume();
paused = false;

/// Fires a one-shot at room (x, y) with play_at; its end callback removes the ring
fire = function(_snd, _x, _y)
{
    var _id = sa_check(steam_audio_play_at(_snd, _x, 0, _y, 1), "play_at");
    if (_id <= 0) return;
    steam_audio_source_set_pitch(_id, random_range(0.8, 1.25));
    steam_audio_source_set_air_absorption(_id, true);
    var _ring = { id: _id, x: _x, y: _y, t: 0 };
    array_push(rings, _ring);
    steam_audio_source_set_end_callback(_id, method({ demo: id, ring: _ring }, function(_source)
    {
        if (!instance_exists(demo)) return;
        demo.ended_count++;
        var _i = array_get_index(demo.rings, ring);
        if (_i >= 0) array_delete(demo.rings, _i, 1);
    }));
};
autotest_t = 0;
