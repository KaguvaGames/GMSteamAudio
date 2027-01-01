/// GMSteamAudio demo app: starts the engine once, owns the shared sounds, draws the footer.
/// Persistent: lives across every demo room.

global.sa_last_message = "";
global.sa_ppm = 64;
global.sa_ok = false;
global.sa_show = os_browser == browser_not_a_browser && environment_get_variable("GMSA_SHOW") != "";     // makes the film of the house

global.sa_clip = "";            // one of the clips of scr_sa_film
if (global.sa_show && string_pos("clip-", environment_get_variable("GMSA_SHOW")) == 1) global.sa_clip = environment_get_variable("GMSA_SHOW");
global.sa_page = "bee";        // what rm_sa_show shows

/// Starts the sound engine and makes the demo's sounds
start = function()
{
    global.sa_ok = false;
    global.sa_last_message = "";
    var _settings = new SteamAudioSettings();
    _settings.frame_size = 512;     // 1024 / 256 also valid; smaller = less latency, more CPU
    _settings.max_sources = 64;
    if (global.sa_show) _settings.offline = true;       // a film takes its sound with steam_audio_render
    if (global.sa_clip != "") _settings.frame_size = 256;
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
};
start();

stats = undefined;
stats_timer = 0;

// Unattended run (CI / test machines): GMSA_AUTOTEST=1 visits every demo, saves a screenshot of each, logs stats, quits.
autotest = environment_get_variable("GMSA_AUTOTEST") != "";
autotest_rooms = [rm_sa_house, rm_sa_hrtf, rm_sa_distance, rm_sa_directivity, rm_sa_scene, rm_sa_sounds, rm_sa_walls, "bee", "church", "horn", "forest"];      // a name: that page of rm_sa_show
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

// The measuring part of the autotest comes first (scr_sa_autotest), then the tour of the pages
testing = autotest && global.sa_ok;
if (autotest && !global.sa_ok)
{
    // without the library every function still has to answer
    global.sa_autotest_log($"without the engine: create {steam_audio_source_create(1)}, box {steam_audio_mesh_create_box(0, 0, 0, 1, 1, 1, 0)}, version '{steam_audio_get_version()}', info {steam_audio_source_get_info(1)}, error '{steam_audio_last_error()}'");
}
if (testing) sa_test_begin();
global.sat_failed = 0;
