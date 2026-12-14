/// Distance demo: drag a source away from the listener; distance models and air absorption.
sa_demo_set_scale(20);           // 20 px = 1 m: the field is ~55 m wide

lx = 100;
ly = 300;
sx = 300;
sy = 300;
dragging = false;

model = SteamAudioDistanceModel.Default;
min_m = 1;
max_m = 40;
air = true;
air_custom = false;              // exaggerated coefficients make the effect obvious at short range
info = undefined;
sound_names = ["noise", "music", "engine"];
sound_index = 0;

src = sa_check(steam_audio_source_create(global.sa_snd.noise), "source_create");
steam_audio_source_set_loop(src, true);
steam_audio_source_play(src);
sa_demo_listener(lx, ly, 0);     // facing right, toward the field
