sa_draw_header("5. Sounds & playback", "Load your own audio four ways, then play it on one source. SPACE plays / pauses.");
var _filter = "Audio (wav, ogg, mp3, flac)|*.wav;*.ogg;*.mp3;*.flac";

// --- loading
var _x = 24, _y = 80;
sa_ui_text(_x, _y, "Load", SA_COL_DIM);
if (sa_ui_button(_x, _y + 24, 260, 34, "sound_load (file, now)"))
{
    var _f = get_open_filename(_filter, "");
    if (_f != "") add_sound(sa_check(steam_audio_sound_load(_f), "sound_load"), "sound_load", filename_name(_f));
}
if (sa_ui_button(_x, _y + 66, 260, 34, "sound_load_async (callback)"))
{
    var _f = get_open_filename(_filter, "");
    if (_f != "")
    {
        async_status = "decoding " + filename_name(_f) + " on a worker thread...";
        var _name = filename_name(_f);
        steam_audio_sound_load_async(_f, method({ demo: id, name: _name }, function(_handle)
        {
            if (!instance_exists(demo))
            {
                if (_handle > 0) steam_audio_sound_destroy(_handle);
                return;
            }
            if (_handle > 0)
            {
                demo.async_status = "loaded " + name;
                demo.add_sound(_handle, "sound_load_async", name);
            }
            else demo.async_status = "failed (" + string(_handle) + "): " + steam_audio_last_error();
        }));
    }
}
if (sa_ui_button(_x, _y + 108, 260, 34, "sound_decode (from a buffer)"))
{
    var _f = get_open_filename(_filter, "");
    if (_f != "")
    {
        var _b = buffer_load(_f);
        if (_b >= 0)
        {
            add_sound(sa_check(steam_audio_sound_decode(_b, 0, buffer_get_size(_b)), "sound_decode"), "sound_decode", filename_name(_f));
            buffer_delete(_b);
        }
    }
}
if (sa_ui_button(_x, _y + 150, 260, 34, "sound_from_pcm (made in GML)"))
{
    // a rising sweep, 1.5 s, 16-bit at 22050 Hz (resampled by the engine)
    var _rate = 22050, _frames = floor(1.5 * _rate);
    var _b = buffer_create(_frames * 2, buffer_fixed, 1);
    var _ph = 0;
    for (var _i = 0; _i < _frames; _i++)
    {
        var _t = _i / _rate;
        _ph += 2 * pi * (200 + 800 * _t) / _rate;
        buffer_write(_b, buffer_s16, round(sin(_ph) * 9000 * min(1, (1.5 - _t) * 20)));
    }
    add_sound(sa_check(steam_audio_sound_from_pcm(_b, 0, _frames, 1, _rate, SteamAudioPcmFormat.S16), "sound_from_pcm"), "sound_from_pcm", "sweep (S16, 22050 Hz)");
    buffer_delete(_b);
}
if (async_status != "") sa_ui_text(_x, _y + 192, async_status, SA_COL_DIM);

// --- loaded sounds
sa_ui_text(_x, _y + 230, "Sounds (click to use)", SA_COL_DIM);
for (var _i = 0; _i < min(array_length(loaded), 8); _i++)
{
    var _s = loaded[_i];
    var _lbl = $"{_s[2]}  {string_format(steam_audio_sound_get_length(_s[0]), 1, 2)} s  {steam_audio_sound_get_channels(_s[0]) == 2 ? "stereo" : "mono"}";
    if (sa_ui_button(_x, _y + 254 + _i * 38, 420, 32, _lbl, _i == current))
    {
        current = _i;
        steam_audio_source_set_sound(src, _s[0]);
        steam_audio_source_play(src);
    }
}

// --- player
_x = 480; _y = 80;
sa_ui_text(_x, _y, "Source", SA_COL_DIM);
var _state = steam_audio_source_get_state(src);
if (sa_ui_button(_x, _y + 24, 90, 34, "Play", _state == SteamAudioSourceState.Playing)) steam_audio_source_play(src);
if (sa_ui_button(_x + 96, _y + 24, 90, 34, "Pause", _state == SteamAudioSourceState.Paused)) steam_audio_source_pause(src);
if (sa_ui_button(_x + 192, _y + 24, 90, 34, "Stop", _state == SteamAudioSourceState.Stopped)) steam_audio_source_stop(src);
if (sa_ui_button(_x + 288, _y + 24, 90, 34, "Loop", looping)) { looping = !looping; steam_audio_source_set_loop(src, looping); }
if (sa_ui_button(_x + 384, _y + 24, 130, 34, spatial ? "3D: orbit" : "3D: off", spatial))
{
    spatial = !spatial;
    steam_audio_source_set_spatialize(src, spatial ? SteamAudioSpatialize.Binaural : SteamAudioSpatialize.Off);
}

// seek bar
var _len = current < array_length(loaded) ? steam_audio_sound_get_length(loaded[current][0]) : 0;
var _t = steam_audio_source_get_time(src);
var _bx = _x, _by = _y + 80, _bw = 600;
sa_ui_text(_bx, _by, $"Time {string_format(_t, 1, 2)} / {string_format(_len, 1, 2)} s   (click the bar to seek)   ended: {end_count}", SA_COL_TEXT);
draw_set_colour(SA_COL_BTN);
draw_rectangle(_bx, _by + 24, _bx + _bw, _by + 40, false);
draw_set_colour(SA_COL_ACCENT);
if (_len > 0) draw_rectangle(_bx, _by + 24, _bx + _bw * clamp(_t / _len, 0, 1), _by + 40, false);
if (_len > 0 && mouse_check_button_pressed(mb_left) && sa_ui_mouse_in(_bx, _by + 20, _bx + _bw, _by + 44))
{
    steam_audio_source_set_time(src, clamp((device_mouse_x_to_gui(0) - _bx) / _bw, 0, 1) * _len);
}

volume = sa_ui_slider(_x, _y + 140, 600, "Volume", volume, 0, 2);
steam_audio_source_set_volume(src, volume);
pitch = sa_ui_slider(_x, _y + 196, 600, "Pitch (speed)", pitch, 0.25, 3);
steam_audio_source_set_pitch(src, pitch);
if (sa_ui_button(_x, _y + 250, 120, 30, "Pitch 1.0")) pitch = 1;

// --- devices
_y = 400;
sa_ui_text(_x, _y, "Output device", SA_COL_DIM);
if (sa_ui_button(_x, _y + 24, 200, 30, "System default", device_current == -1))
{
    if (sa_check(steam_audio_device_set(-1), "device_set") == SteamAudioError.Ok) device_current = -1;
}
if (sa_ui_button(_x + 210, _y + 24, 120, 30, "Refresh")) refresh_devices();
for (var _i = 0; _i < min(array_length(devices), 5); _i++)
{
    if (sa_ui_button(_x, _y + 62 + _i * 36, 600, 30, devices[_i], device_current == _i))
    {
        if (sa_check(steam_audio_device_set(_i), "device_set") == SteamAudioError.Ok) device_current = _i;
    }
}
