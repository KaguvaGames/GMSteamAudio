// ##### extgen :: Auto-generated file do not edit!! #####

#import <Foundation/Foundation.h>

@interface GMSteamAudioInternal : NSObject
- (double)__EXT_NATIVE__steam_audio_init:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__steam_audio_shutdown;
- (double)__EXT_NATIVE__steam_audio_is_initialized;
- (char*)__EXT_NATIVE__steam_audio_last_error;
- (char*)__EXT_NATIVE__steam_audio_get_version;
- (double)__EXT_NATIVE__steam_audio_get_stats:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__steam_audio_set_master_volume:(double)volume;
- (double)__EXT_NATIVE__steam_audio_get_master_volume;
- (double)__EXT_NATIVE__steam_audio_set_paused:(double)paused;
- (double)__EXT_NATIVE__steam_audio_set_units:(double)meters_per_unit;
- (double)__EXT_NATIVE__steam_audio_set_left_handed:(double)left_handed;
- (double)__EXT_NATIVE__steam_audio_device_count;
- (char*)__EXT_NATIVE__steam_audio_device_name:(double)index;
- (double)__EXT_NATIVE__steam_audio_device_set:(double)index;
- (double)__EXT_NATIVE__steam_audio_listener_set_position:(double)x arg1:(double)y arg2:(double)z;
- (double)__EXT_NATIVE__steam_audio_listener_set_orientation:(double)forward_x arg1:(double)forward_y arg2:(double)forward_z arg3:(double)up_x arg4:(double)up_y arg5:(double)up_z;
- (double)__EXT_NATIVE__steam_audio_hrtf_load_sofa:(char*)path arg1:(double)volume arg2:(double)normalize;
- (double)__EXT_NATIVE__steam_audio_hrtf_set:(double)hrtf;
- (double)__EXT_NATIVE__steam_audio_hrtf_get;
- (double)__EXT_NATIVE__steam_audio_hrtf_destroy:(double)hrtf;
- (double)__EXT_NATIVE__steam_audio_sound_load:(char*)path;
- (double)__EXT_NATIVE__steam_audio_sound_load_async:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__steam_audio_sound_decode:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__steam_audio_sound_from_pcm:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__steam_audio_sound_destroy:(double)sound;
- (double)__EXT_NATIVE__steam_audio_sound_get_length:(double)sound;
- (double)__EXT_NATIVE__steam_audio_sound_get_channels:(double)sound;
- (double)__EXT_NATIVE__steam_audio_source_create:(double)sound;
- (double)__EXT_NATIVE__steam_audio_source_destroy:(double)source;
- (double)__EXT_NATIVE__steam_audio_play_at:(double)sound arg1:(double)x arg2:(double)y arg3:(double)z arg4:(double)volume;
- (double)__EXT_NATIVE__steam_audio_source_set_sound:(double)source arg1:(double)sound;
- (double)__EXT_NATIVE__steam_audio_source_play:(double)source;
- (double)__EXT_NATIVE__steam_audio_source_pause:(double)source;
- (double)__EXT_NATIVE__steam_audio_source_stop:(double)source;
- (double)__EXT_NATIVE__steam_audio_source_get_state:(double)source;
- (double)__EXT_NATIVE__steam_audio_source_set_end_callback:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__steam_audio_source_set_position:(double)source arg1:(double)x arg2:(double)y arg3:(double)z;
- (double)__EXT_NATIVE__steam_audio_source_set_orientation:(double)source arg1:(double)forward_x arg2:(double)forward_y arg3:(double)forward_z arg4:(double)up_x arg5:(double)up_y arg6:(double)up_z;
- (double)__EXT_NATIVE__steam_audio_source_set_volume:(double)source arg1:(double)volume;
- (double)__EXT_NATIVE__steam_audio_source_set_pitch:(double)source arg1:(double)pitch;
- (double)__EXT_NATIVE__steam_audio_source_set_loop:(double)source arg1:(double)loop;
- (double)__EXT_NATIVE__steam_audio_source_set_time:(double)source arg1:(double)seconds;
- (double)__EXT_NATIVE__steam_audio_source_get_time:(double)source;
- (double)__EXT_NATIVE__steam_audio_source_set_spatialize:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__steam_audio_source_set_spatial_blend:(double)source arg1:(double)blend;
- (double)__EXT_NATIVE__steam_audio_source_set_hrtf_interpolation:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__steam_audio_source_set_distance_model:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__steam_audio_source_set_air_absorption:(double)source arg1:(double)enabled;
- (double)__EXT_NATIVE__steam_audio_source_set_air_absorption_coefficients:(double)source arg1:(double)low arg2:(double)mid arg3:(double)high;
- (double)__EXT_NATIVE__steam_audio_source_set_directivity:(double)source arg1:(double)dipole_weight arg2:(double)dipole_power;
- (double)__EXT_NATIVE__steam_audio_source_get_info:(double)source arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__GMSteamAudio_invocation_handler:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__GMSteamAudio_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
@end

