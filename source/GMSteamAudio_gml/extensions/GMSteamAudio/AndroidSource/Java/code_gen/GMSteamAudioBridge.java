package com.gamemaker.ExtensionCore.ExtBridge;
import java.lang.String;
import java.nio.ByteBuffer;
import ${YYAndroidPackageName}.GMExtUtils;

public final class GMSteamAudioBridge {
    static {
        // this is the extension lib name
        System.loadLibrary("GMSteamAudio");
        nativeRegister();
    }
    // this registers the native functions on the C++ layer
    private static native void nativeRegister();

    public static String __EXT_JAVA__GetExtensionOption(String extName, String optName)
    {
        return GMExtUtils.GetExtensionOption(extName, optName);
    }

    public static native double __EXT_JNI__GMSteamAudio_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__GMSteamAudio_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__steam_audio_init(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__steam_audio_shutdown();
    public static native double __EXT_JNI__steam_audio_is_initialized();
    public static native String __EXT_JNI__steam_audio_last_error();
    public static native String __EXT_JNI__steam_audio_get_version();
    public static native double __EXT_JNI__steam_audio_get_stats(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__steam_audio_set_master_volume(double volume);
    public static native double __EXT_JNI__steam_audio_get_master_volume();
    public static native double __EXT_JNI__steam_audio_set_paused(double paused);
    public static native double __EXT_JNI__steam_audio_set_units(double meters_per_unit);
    public static native double __EXT_JNI__steam_audio_set_left_handed(double left_handed);
    public static native double __EXT_JNI__steam_audio_device_count();
    public static native String __EXT_JNI__steam_audio_device_name(double index);
    public static native double __EXT_JNI__steam_audio_device_set(double index);
    public static native double __EXT_JNI__steam_audio_listener_set_position(double x, double y, double z);
    public static native double __EXT_JNI__steam_audio_listener_set_orientation(double forward_x, double forward_y, double forward_z, double up_x, double up_y, double up_z);
    public static native double __EXT_JNI__steam_audio_hrtf_load_sofa(String path, double volume, double normalize);
    public static native double __EXT_JNI__steam_audio_hrtf_set(double hrtf);
    public static native double __EXT_JNI__steam_audio_hrtf_get();
    public static native double __EXT_JNI__steam_audio_hrtf_destroy(double hrtf);
    public static native double __EXT_JNI__steam_audio_sound_load(String path);
    public static native double __EXT_JNI__steam_audio_sound_load_async(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__steam_audio_sound_decode(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__steam_audio_sound_from_pcm(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__steam_audio_sound_destroy(double sound);
    public static native double __EXT_JNI__steam_audio_sound_get_length(double sound);
    public static native double __EXT_JNI__steam_audio_sound_get_channels(double sound);
    public static native double __EXT_JNI__steam_audio_source_create(double sound);
    public static native double __EXT_JNI__steam_audio_source_destroy(double source);
    public static native double __EXT_JNI__steam_audio_play_at(double sound, double x, double y, double z, double volume);
    public static native double __EXT_JNI__steam_audio_source_set_sound(double source, double sound);
    public static native double __EXT_JNI__steam_audio_source_play(double source);
    public static native double __EXT_JNI__steam_audio_source_pause(double source);
    public static native double __EXT_JNI__steam_audio_source_stop(double source);
    public static native double __EXT_JNI__steam_audio_source_get_state(double source);
    public static native double __EXT_JNI__steam_audio_source_set_end_callback(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__steam_audio_source_set_position(double source, double x, double y, double z);
    public static native double __EXT_JNI__steam_audio_source_set_orientation(double source, double forward_x, double forward_y, double forward_z, double up_x, double up_y, double up_z);
    public static native double __EXT_JNI__steam_audio_source_set_volume(double source, double volume);
    public static native double __EXT_JNI__steam_audio_source_set_pitch(double source, double pitch);
    public static native double __EXT_JNI__steam_audio_source_set_loop(double source, double loop);
    public static native double __EXT_JNI__steam_audio_source_set_time(double source, double seconds);
    public static native double __EXT_JNI__steam_audio_source_get_time(double source);
    public static native double __EXT_JNI__steam_audio_source_set_spatialize(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__steam_audio_source_set_spatial_blend(double source, double blend);
    public static native double __EXT_JNI__steam_audio_source_set_hrtf_interpolation(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__steam_audio_source_set_distance_model(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__steam_audio_source_set_air_absorption(double source, double enabled);
    public static native double __EXT_JNI__steam_audio_source_set_air_absorption_coefficients(double source, double low, double mid, double high);
    public static native double __EXT_JNI__steam_audio_source_set_directivity(double source, double dipole_weight, double dipole_power);
    public static native double __EXT_JNI__steam_audio_source_get_info(double source, ByteBuffer __ret_buffer, double __ret_buffer_length);
}