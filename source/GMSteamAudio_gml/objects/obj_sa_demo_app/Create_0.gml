/// GMSteamAudio demo app: starts the engine once, owns the shared sounds, draws the footer.
/// Persistent: lives across every demo room.

global.sa_last_message = "";
global.sa_ppm = 64;
global.sa_ok = false;

var _settings = new SteamAudioSettings();
_settings.frame_size = 512;     // 1024 / 256 also valid; smaller = less latency, more CPU
_settings.max_sources = 64;
var _r = steam_audio_init(_settings);
if (_r == SteamAudioError.Ok)
{
    global.sa_ok = true;
    sa_demo_make_sounds();
    show_debug_message("[GMSteamAudio demo] " + steam_audio_get_version());
}
else
{
    global.sa_last_message = "steam_audio_init failed (" + string(_r) + "): " + steam_audio_last_error();
    show_debug_message("[GMSteamAudio demo] " + global.sa_last_message);
}

stats = undefined;
stats_timer = 0;

// Unattended run (CI / test machines): GMSA_AUTOTEST=1 visits every demo, saves a screenshot of each, logs stats, quits.
autotest = environment_get_variable("GMSA_AUTOTEST") != "";
autotest_rooms = [rm_sa_hrtf, rm_sa_distance, rm_sa_directivity, rm_sa_scene, rm_sa_sounds];
autotest_index = -1;
autotest_timer = 60;

/// Appends a line to <save folder>/autotest_log.txt (show_debug_message does not reach -debugoutput)
global.sa_autotest_log = function(_line)
{
    show_debug_message("[GMSteamAudio autotest] " + _line);
    var _f = file_text_open_append(game_save_id + "autotest_log.txt");
    file_text_write_string(_f, _line);
    file_text_writeln(_f);
    file_text_close(_f);
};
if (autotest && file_exists(game_save_id + "autotest_log.txt")) file_delete(game_save_id + "autotest_log.txt");
global.sa_autotest = autotest;
if (autotest) global.sa_autotest_log("init ok=" + string(global.sa_ok) + " " + (global.sa_ok ? steam_audio_get_version() : global.sa_last_message));
