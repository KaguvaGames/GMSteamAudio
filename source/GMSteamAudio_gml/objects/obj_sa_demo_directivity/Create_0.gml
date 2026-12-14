/// Directivity demo: a speaker that is louder in front of it. The listener stays still; the speaker turns.
sa_demo_set_scale(60);

lx = 640;
ly = 400;
sx = 640;
sy = 200;
facing = 270;                   // degrees; 270 = facing down the screen, at the listener
spin = 30;                      // degrees per second
spinning = true;
weight = 0.5;                   // 0 = omni, 0.5 = cardioid, 1 = figure-eight dipole
dpow = 1;
info = undefined;
dragging = false;

src = sa_check(steam_audio_source_create(global.sa_snd.music), "source_create");
steam_audio_source_set_loop(src, true);
steam_audio_source_set_distance_model(src, SteamAudioDistanceModel.None, 1, 100);
steam_audio_source_play(src);
sa_demo_listener(lx, ly, 90);
