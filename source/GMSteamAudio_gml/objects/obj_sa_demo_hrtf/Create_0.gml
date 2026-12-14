/// Binaural demo: one source orbits the listener's head.
sa_demo_set_scale(100);          // 100 px = 1 m

cx = 640;
cy = 390;
radius_m = 2;
angle = 90;                     // degrees, 90 = in front (up the screen)
speed_deg = 45;                 // degrees per second
height_m = 0;
orbiting = true;
dragging = false;

mode = SteamAudioSpatialize.Binaural;
interp = SteamAudioHrtfInterpolation.Bilinear;
blend = 1;
sound_names = ["noise", "music", "engine"];
sound_index = 0;
sofa = 0;                       // 0 = Steam Audio's default HRTF
sofa_name = "default";
info = undefined;

src = sa_check(steam_audio_source_create(global.sa_snd.noise), "source_create");
steam_audio_source_set_loop(src, true);
steam_audio_source_set_distance_model(src, SteamAudioDistanceModel.None, 1, 100);   // same loudness at any radius
steam_audio_source_play(src);
sa_demo_listener(cx, cy, 90);
