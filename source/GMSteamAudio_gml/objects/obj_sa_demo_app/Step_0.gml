if (testing)
{
    if (sa_test_step())
    {
        testing = false;
        global.sat_failed = global.sat.failed;
        global.sa_autotest_log($"measured: {global.sat.passed} passed, {global.sat.failed} failed");
        start();
        autotest_timer = 60;
    }
    exit;
}

if (global.sa_show && room == rm_sa_menu && global.sa_ok) { room_goto(global.sa_clip == "" ? rm_sa_house : rm_sa_show); exit; }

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
    if (autotest_index >= -1 && !is_undefined(stats))
    {
        var _name = room_get_name(room) + (room == rm_sa_show ? "_" + global.sa_page : "");
        screen_save(game_save_id + "autotest_" + _name + ".png");
        global.sa_autotest_log($"{_name}: sources={stats.sources} playing={stats.sources_playing} dsp={stats.dsp_load} sim_hz={stats.simulation_rate} underruns={stats.underruns} error='{global.sa_last_message}'");
    }
    autotest_index++;
    if (global.sa_ok && autotest_index < array_length(autotest_rooms))     // the pages need a running engine
    {
        var _next = autotest_rooms[autotest_index];
        if (is_string(_next)) { global.sa_page = _next; _next = rm_sa_show; }
        room_goto(_next);
        autotest_timer = 150;
    }
    else
    {
        // sa_last_message is the last call that failed: a load that should work and did not makes the whole test fail
        var _pass = global.sa_ok && global.sa_last_message == "" && global.sat_failed == 0;
        global.sa_autotest_log("done ok=" + string(_pass));
        global.sa_autotest_log(_pass ? "RESULT=PASS" : "RESULT=FAIL");
        autotest = false;       // iOS has no way to quit: do not finish twice
        game_end();
    }
}
