// GMSteamAudio demo: sounds made in code (mono float PCM -> steam_audio_sound_from_pcm), so the demo ships no audio
// except one WAV (datafiles/sa_demo_melody.wav) used to show file loading.

#macro SA_DEMO_RATE 48000

/// Builds a mono sound of `_seconds` from `_fn(t)` (returns a sample -1..1); returns the sound handle
function sa_demo_make_sound(_seconds, _fn)
{
    var _frames = floor(_seconds * SA_DEMO_RATE);
    var _buf = buffer_create(_frames * 4, buffer_fixed, 1);
    var _inv = 1 / SA_DEMO_RATE;
    for (var _i = 0; _i < _frames; _i++)
    {
        buffer_write(_buf, buffer_f32, _fn(_i * _inv));
    }
    var _snd = sa_check(steam_audio_sound_from_pcm(_buf, 0, _frames, 1, SA_DEMO_RATE, SteamAudioPcmFormat.F32), "sound_from_pcm");
    buffer_delete(_buf);
    return _snd;
}

/// Creates every demo sound once; global.sa_snd.<name> holds the handles
function sa_demo_make_sounds()
{
    global.sa_snd = {};
    var _t0 = get_timer();

    // Broadband noise loop (2 s): the easiest sound to place with an HRTF
    global.sa_snd.noise = sa_demo_make_sound(2.0, function(_t)
    {
        static __lp = 0;
        var _w = random_range(-1, 1);
        __lp = __lp * 0.6 + _w * 0.4;
        return (__lp * 0.7 + _w * 0.15) * 0.5;
    });

    // Engine hum (1 s, whole cycles so it loops without a click): 60 Hz harmonics + a 6 Hz throb
    global.sa_snd.engine = sa_demo_make_sound(1.0, function(_t)
    {
        var _v = 0;
        for (var _k = 1; _k <= 8; _k++) _v += sin(2 * pi * 60 * _k * _t) / _k;
        return _v * (0.6 + 0.4 * sin(2 * pi * 6 * _t)) * 0.3;
    });

    // Music box loop (4 s): 16 plucked notes
    global.sa_snd.music = sa_demo_make_sound(4.0, function(_t)
    {
        static __notes = [523.25, 659.25, 783.99, 659.25, 880.0, 783.99, 659.25, 587.33,
                          523.25, 587.33, 659.25, 783.99, 1046.5, 880.0, 783.99, 659.25];
        var _k = floor(_t * 4);
        var _tn = _t - _k / 4;
        var _f = __notes[_k mod 16];
        var _env = exp(-_tn * 9) * min(1, _tn * 500);
        return (sin(2 * pi * _f * _t) + 0.3 * sin(4 * pi * _f * _t) + 0.12 * sin(6 * pi * _f * _t)) * _env * 0.35;
    });

    // Chime (1.6 s one-shot): inharmonic partials
    global.sa_snd.chime = sa_demo_make_sound(1.6, function(_t)
    {
        var _v = sin(2 * pi * 660 * _t) + 0.6 * sin(2 * pi * 1821.6 * _t) * exp(-_t * 4) + 0.3 * sin(2 * pi * 3564 * _t) * exp(-_t * 8);
        return _v * exp(-_t * 3) * min(1, _t * 400) * 0.3;
    });

    // Beep (0.12 s one-shot)
    global.sa_snd.beep = sa_demo_make_sound(0.12, function(_t)
    {
        return sin(2 * pi * 1200 * _t) * min(1, _t * 300) * min(1, (0.12 - _t) * 300) * 0.4;
    });

    // Footstep (0.09 s one-shot): low-passed noise burst
    global.sa_snd.step = sa_demo_make_sound(0.09, function(_t)
    {
        static __lp = 0;
        __lp = __lp * 0.85 + random_range(-1, 1) * 0.15;
        return __lp * exp(-_t * 45) * 2.2;
    });

    show_debug_message("[GMSteamAudio demo] sounds made in " + string((get_timer() - _t0) / 1000) + " ms");
}
