steam_audio_bake_cancel();
steam_audio_source_destroy(radio);
steam_audio_reflections_stop();
steam_audio_scene_clear();
// a set that is still being baked can't go yet: steam_audio_shutdown takes it
steam_audio_probes_destroy(probes);
