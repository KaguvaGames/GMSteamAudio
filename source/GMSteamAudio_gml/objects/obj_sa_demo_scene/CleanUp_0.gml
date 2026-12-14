for (var _i = 0; _i < array_length(emitters); _i++) steam_audio_source_destroy(emitters[_i].src);
// one-shots from play_at free themselves when they end; stop the ones still ringing
for (var _i = 0; _i < array_length(rings); _i++) steam_audio_source_destroy(rings[_i].id);
steam_audio_set_paused(false);
steam_audio_set_master_volume(1);
