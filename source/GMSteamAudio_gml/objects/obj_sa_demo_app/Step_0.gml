if (keyboard_check_pressed(vk_escape))
{
    if (room != rm_sa_menu) room_goto(rm_sa_menu);
    else game_end();
}

if (global.sa_ok && --stats_timer <= 0)
{
    stats = steam_audio_get_stats();
    stats_timer = 15;
}

if (autotest && --autotest_timer <= 0)
{
    if (autotest_index >= -1)
    {
        var _name = room_get_name(room);
        screen_save(game_save_id + "autotest_" + _name + ".png");
        global.sa_autotest_log($"{_name}: sources={stats.sources} playing={stats.sources_playing} dsp={stats.dsp_load} sim_hz={stats.simulation_rate} underruns={stats.underruns} error='{global.sa_last_message}'");
    }
    autotest_index++;
    if (autotest_index < array_length(autotest_rooms))
    {
        room_goto(autotest_rooms[autotest_index]);
        autotest_timer = 150;
    }
    else
    {
        // sa_last_message is the last call that failed: a load that should work and did not makes the whole test fail
        global.sa_autotest_log("done ok=" + string(global.sa_ok && global.sa_last_message == ""));
        game_end();
    }
}
