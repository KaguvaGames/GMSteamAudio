steam_audio_source_destroy(src);
if (sofa > 0)
{
    steam_audio_hrtf_set(0);
    steam_audio_hrtf_destroy(sofa);
}
