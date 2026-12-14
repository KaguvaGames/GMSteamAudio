if (spatial)
{
    orbit = (orbit + 60 * delta_time / 1000000) mod 360;
    sa_demo_source_at(src, 640 + lengthdir_x(128, orbit), 400 + lengthdir_y(128, orbit));
}
if (keyboard_check_pressed(vk_space))
{
    if (steam_audio_source_get_state(src) == SteamAudioSourceState.Playing) steam_audio_source_pause(src);
    else steam_audio_source_play(src);
}

// autotest: the other loading paths on the bundled WAV, then a seek
if (global.sa_autotest)
{
    autotest_t++;
    var _wav = working_directory + "sa_demo_melody.wav";
    if (autotest_t == 2)
    {
        steam_audio_sound_load_async(_wav, method({ demo: id }, function(_handle)
        {
            sa_check(_handle, "sound_load_async");
            global.sa_autotest_log($"sounds: load_async -> {_handle} (length {steam_audio_sound_get_length(_handle)} s)");
            if (instance_exists(demo)) demo.add_sound(_handle, "sound_load_async", "async"); else steam_audio_sound_destroy(_handle);
        }));
        var _b = buffer_load(_wav);
        var _h = steam_audio_sound_decode(_b, 0, buffer_get_size(_b));
        buffer_delete(_b);
        global.sa_autotest_log($"sounds: decode from buffer -> {_h} (channels {steam_audio_sound_get_channels(_h)})");
        add_sound(_h, "sound_decode", "decoded");
        var _bad = steam_audio_sound_load(working_directory + "no_such_file.wav");
        global.sa_autotest_log($"sounds: missing file -> {_bad} '{steam_audio_last_error()}'");
    }
    if (autotest_t == 60) steam_audio_source_set_time(src, 3.5);
    if (autotest_t == 62) global.sa_autotest_log($"sounds: after seek to 3.5 s, time {steam_audio_source_get_time(src)}, state {steam_audio_source_get_state(src)}");
    if (autotest_t == 100) global.sa_autotest_log($"sounds: 0.6 s later, time {steam_audio_source_get_time(src)}, state {steam_audio_source_get_state(src)}, end callbacks {end_count}");
}
