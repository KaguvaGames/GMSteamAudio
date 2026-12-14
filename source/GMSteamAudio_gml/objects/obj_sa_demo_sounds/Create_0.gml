/// Sounds & playback: the ways to get audio in, the controls of one source, and the output devices.
sa_demo_set_scale(64);
sa_demo_listener(640, 400, 90);

// The bundled WAV, loaded synchronously from the included files (the extension needs a full path)
melody = sa_check(steam_audio_sound_load(working_directory + "sa_demo_melody.wav"), "sound_load");
loaded = [];                      // sounds this page loaded: [handle, how, name]
if (melody > 0) array_push(loaded, [melody, "sound_load (bundled)", "sa_demo_melody.wav"]);
current = 0;                      // index into `loaded`
async_status = "";

src = sa_check(steam_audio_source_create(melody > 0 ? melody : global.sa_snd.music), "source_create");
steam_audio_source_set_spatialize(src, SteamAudioSpatialize.Off);   // a plain stereo player
end_count = 0;
steam_audio_source_set_end_callback(src, method({ demo: id }, function(_source)
{
    if (instance_exists(demo)) demo.end_count++;
}));
spatial = false;
looping = false;
volume = 1;
pitch = 1;
orbit = 0;

devices = [];
device_current = -1;
refresh_devices = function()
{
    devices = [];
    var _n = steam_audio_device_count();
    for (var _i = 0; _i < _n; _i++) array_push(devices, steam_audio_device_name(_i));
};
refresh_devices();

/// Adds a freshly loaded sound to the list and makes it current
add_sound = function(_handle, _how, _name)
{
    if (_handle <= 0) return;
    array_push(loaded, [_handle, _how, _name]);
    current = array_length(loaded) - 1;
    steam_audio_source_set_sound(src, _handle);
    steam_audio_source_play(src);
};
autotest_t = 0;
