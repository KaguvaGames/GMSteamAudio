// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include "core/GMExtUtils.h"

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMSteamAudio_invocation_handler(char* __ret_buffer, double __ret_buffer_length);

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMSteamAudio_queue_buffer(char* __arg_buffer, double __arg_buffer_length);

GMEXPORT double __EXT_NATIVE__steam_audio_init(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__steam_audio_shutdown();
GMEXPORT double __EXT_NATIVE__steam_audio_is_initialized();
GMEXPORT char* __EXT_NATIVE__steam_audio_last_error();
GMEXPORT char* __EXT_NATIVE__steam_audio_get_version();
GMEXPORT double __EXT_NATIVE__steam_audio_get_stats(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__steam_audio_set_master_volume(double volume);
GMEXPORT double __EXT_NATIVE__steam_audio_get_master_volume();
GMEXPORT double __EXT_NATIVE__steam_audio_set_paused(double paused);
GMEXPORT double __EXT_NATIVE__steam_audio_set_units(double meters_per_unit);
GMEXPORT double __EXT_NATIVE__steam_audio_set_left_handed(double left_handed);
GMEXPORT double __EXT_NATIVE__steam_audio_device_count();
GMEXPORT char* __EXT_NATIVE__steam_audio_device_name(double index);
GMEXPORT double __EXT_NATIVE__steam_audio_device_set(double index);
GMEXPORT double __EXT_NATIVE__steam_audio_listener_set_position(double x, double y, double z);
GMEXPORT double __EXT_NATIVE__steam_audio_listener_set_orientation(double forward_x, double forward_y, double forward_z, double up_x, double up_y, double up_z);
GMEXPORT double __EXT_NATIVE__steam_audio_hrtf_load_sofa(char* path, double volume, double normalize);
GMEXPORT double __EXT_NATIVE__steam_audio_hrtf_set(double hrtf);
GMEXPORT double __EXT_NATIVE__steam_audio_hrtf_get();
GMEXPORT double __EXT_NATIVE__steam_audio_hrtf_destroy(double hrtf);
GMEXPORT double __EXT_NATIVE__steam_audio_sound_load(char* path);
GMEXPORT double __EXT_NATIVE__steam_audio_sound_load_async(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__steam_audio_sound_decode(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__steam_audio_sound_from_pcm(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__steam_audio_sound_destroy(double sound);
GMEXPORT double __EXT_NATIVE__steam_audio_sound_get_length(double sound);
GMEXPORT double __EXT_NATIVE__steam_audio_sound_get_channels(double sound);
GMEXPORT double __EXT_NATIVE__steam_audio_source_create(double sound);
GMEXPORT double __EXT_NATIVE__steam_audio_source_destroy(double source);
GMEXPORT double __EXT_NATIVE__steam_audio_play_at(double sound, double x, double y, double z, double volume);
GMEXPORT double __EXT_NATIVE__steam_audio_source_set_sound(double source, double sound);
GMEXPORT double __EXT_NATIVE__steam_audio_source_play(double source);
GMEXPORT double __EXT_NATIVE__steam_audio_source_pause(double source);
GMEXPORT double __EXT_NATIVE__steam_audio_source_stop(double source);
GMEXPORT double __EXT_NATIVE__steam_audio_source_get_state(double source);
GMEXPORT double __EXT_NATIVE__steam_audio_source_set_end_callback(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__steam_audio_source_set_position(double source, double x, double y, double z);
GMEXPORT double __EXT_NATIVE__steam_audio_source_set_orientation(double source, double forward_x, double forward_y, double forward_z, double up_x, double up_y, double up_z);
GMEXPORT double __EXT_NATIVE__steam_audio_source_set_volume(double source, double volume);
GMEXPORT double __EXT_NATIVE__steam_audio_source_set_pitch(double source, double pitch);
GMEXPORT double __EXT_NATIVE__steam_audio_source_set_loop(double source, double loop);
GMEXPORT double __EXT_NATIVE__steam_audio_source_set_time(double source, double seconds);
GMEXPORT double __EXT_NATIVE__steam_audio_source_get_time(double source);
GMEXPORT double __EXT_NATIVE__steam_audio_source_set_spatialize(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__steam_audio_source_set_spatial_blend(double source, double blend);
GMEXPORT double __EXT_NATIVE__steam_audio_source_set_hrtf_interpolation(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__steam_audio_source_set_distance_model(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__steam_audio_source_set_air_absorption(double source, double enabled);
GMEXPORT double __EXT_NATIVE__steam_audio_source_set_air_absorption_coefficients(double source, double low, double mid, double high);
GMEXPORT double __EXT_NATIVE__steam_audio_source_set_directivity(double source, double dipole_weight, double dipole_power);
GMEXPORT double __EXT_NATIVE__steam_audio_source_get_info(double source, char* __ret_buffer, double __ret_buffer_length);

