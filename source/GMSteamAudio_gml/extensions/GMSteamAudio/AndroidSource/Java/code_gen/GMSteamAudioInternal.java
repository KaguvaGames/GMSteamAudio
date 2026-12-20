package ${YYAndroidPackageName};
import static com.gamemaker.ExtensionCore.ExtBridge.GMSteamAudioBridge.*;
import java.lang.String;
import java.nio.ByteBuffer;

public class GMSteamAudioInternal extends RunnerSocial {
    public double __EXT_NATIVE__GMSteamAudio_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__GMSteamAudio_invocation_handler(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__GMSteamAudio_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__GMSteamAudio_queue_buffer(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__steam_audio_init(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__steam_audio_init(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__steam_audio_shutdown()
    {
        return __EXT_JNI__steam_audio_shutdown();
    }
    public double __EXT_NATIVE__steam_audio_is_initialized()
    {
        return __EXT_JNI__steam_audio_is_initialized();
    }
    public String __EXT_NATIVE____steam_audio_last_error()
    {
        return __EXT_JNI____steam_audio_last_error();
    }
    public String __EXT_NATIVE__steam_audio_get_version()
    {
        return __EXT_JNI__steam_audio_get_version();
    }
    public double __EXT_NATIVE__steam_audio_get_stats(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__steam_audio_get_stats(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__steam_audio_set_master_volume(double volume)
    {
        return __EXT_JNI__steam_audio_set_master_volume(volume);
    }
    public double __EXT_NATIVE__steam_audio_get_master_volume()
    {
        return __EXT_JNI__steam_audio_get_master_volume();
    }
    public double __EXT_NATIVE__steam_audio_set_paused(double paused)
    {
        return __EXT_JNI__steam_audio_set_paused(paused);
    }
    public double __EXT_NATIVE__steam_audio_set_units(double meters_per_unit)
    {
        return __EXT_JNI__steam_audio_set_units(meters_per_unit);
    }
    public double __EXT_NATIVE__steam_audio_set_left_handed(double left_handed)
    {
        return __EXT_JNI__steam_audio_set_left_handed(left_handed);
    }
    public double __EXT_NATIVE__steam_audio_render(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__steam_audio_render(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__steam_audio_device_count()
    {
        return __EXT_JNI__steam_audio_device_count();
    }
    public String __EXT_NATIVE__steam_audio_device_name(double index)
    {
        return __EXT_JNI__steam_audio_device_name(index);
    }
    public double __EXT_NATIVE__steam_audio_device_set(double index)
    {
        return __EXT_JNI__steam_audio_device_set(index);
    }
    public double __EXT_NATIVE__steam_audio_listener_set_position(double x, double y, double z)
    {
        return __EXT_JNI__steam_audio_listener_set_position(x, y, z);
    }
    public double __EXT_NATIVE__steam_audio_listener_set_orientation(double forward_x, double forward_y, double forward_z, double up_x, double up_y, double up_z)
    {
        return __EXT_JNI__steam_audio_listener_set_orientation(forward_x, forward_y, forward_z, up_x, up_y, up_z);
    }
    public double __EXT_NATIVE__steam_audio_hrtf_load_sofa(String path, double volume, double normalize)
    {
        return __EXT_JNI__steam_audio_hrtf_load_sofa(path, volume, normalize);
    }
    public double __EXT_NATIVE__steam_audio_hrtf_set(double hrtf)
    {
        return __EXT_JNI__steam_audio_hrtf_set(hrtf);
    }
    public double __EXT_NATIVE__steam_audio_hrtf_get()
    {
        return __EXT_JNI__steam_audio_hrtf_get();
    }
    public double __EXT_NATIVE__steam_audio_hrtf_destroy(double hrtf)
    {
        return __EXT_JNI__steam_audio_hrtf_destroy(hrtf);
    }
    public double __EXT_NATIVE__steam_audio_sound_load(String path)
    {
        return __EXT_JNI__steam_audio_sound_load(path);
    }
    public double __EXT_NATIVE__steam_audio_sound_load_async(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__steam_audio_sound_load_async(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__steam_audio_sound_decode(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__steam_audio_sound_decode(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__steam_audio_sound_from_pcm(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__steam_audio_sound_from_pcm(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__steam_audio_sound_destroy(double sound)
    {
        return __EXT_JNI__steam_audio_sound_destroy(sound);
    }
    public double __EXT_NATIVE__steam_audio_sound_get_length(double sound)
    {
        return __EXT_JNI__steam_audio_sound_get_length(sound);
    }
    public double __EXT_NATIVE__steam_audio_sound_get_channels(double sound)
    {
        return __EXT_JNI__steam_audio_sound_get_channels(sound);
    }
    public double __EXT_NATIVE__steam_audio_source_create(double sound)
    {
        return __EXT_JNI__steam_audio_source_create(sound);
    }
    public double __EXT_NATIVE__steam_audio_source_destroy(double source)
    {
        return __EXT_JNI__steam_audio_source_destroy(source);
    }
    public double __EXT_NATIVE__steam_audio_play_at(double sound, double x, double y, double z, double volume)
    {
        return __EXT_JNI__steam_audio_play_at(sound, x, y, z, volume);
    }
    public double __EXT_NATIVE__steam_audio_source_set_sound(double source, double sound)
    {
        return __EXT_JNI__steam_audio_source_set_sound(source, sound);
    }
    public double __EXT_NATIVE__steam_audio_source_play(double source)
    {
        return __EXT_JNI__steam_audio_source_play(source);
    }
    public double __EXT_NATIVE__steam_audio_source_pause(double source)
    {
        return __EXT_JNI__steam_audio_source_pause(source);
    }
    public double __EXT_NATIVE__steam_audio_source_stop(double source)
    {
        return __EXT_JNI__steam_audio_source_stop(source);
    }
    public double __EXT_NATIVE__steam_audio_source_get_state(double source)
    {
        return __EXT_JNI__steam_audio_source_get_state(source);
    }
    public double __EXT_NATIVE__steam_audio_source_set_end_callback(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__steam_audio_source_set_end_callback(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__steam_audio_source_set_position(double source, double x, double y, double z)
    {
        return __EXT_JNI__steam_audio_source_set_position(source, x, y, z);
    }
    public double __EXT_NATIVE__steam_audio_source_set_orientation(double source, double forward_x, double forward_y, double forward_z, double up_x, double up_y, double up_z)
    {
        return __EXT_JNI__steam_audio_source_set_orientation(source, forward_x, forward_y, forward_z, up_x, up_y, up_z);
    }
    public double __EXT_NATIVE__steam_audio_source_set_volume(double source, double volume)
    {
        return __EXT_JNI__steam_audio_source_set_volume(source, volume);
    }
    public double __EXT_NATIVE__steam_audio_source_set_pitch(double source, double pitch)
    {
        return __EXT_JNI__steam_audio_source_set_pitch(source, pitch);
    }
    public double __EXT_NATIVE__steam_audio_source_set_loop(double source, double loop)
    {
        return __EXT_JNI__steam_audio_source_set_loop(source, loop);
    }
    public double __EXT_NATIVE__steam_audio_source_set_time(double source, double seconds)
    {
        return __EXT_JNI__steam_audio_source_set_time(source, seconds);
    }
    public double __EXT_NATIVE__steam_audio_source_get_time(double source)
    {
        return __EXT_JNI__steam_audio_source_get_time(source);
    }
    public double __EXT_NATIVE__steam_audio_source_set_spatialize(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__steam_audio_source_set_spatialize(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__steam_audio_source_set_spatial_blend(double source, double blend)
    {
        return __EXT_JNI__steam_audio_source_set_spatial_blend(source, blend);
    }
    public double __EXT_NATIVE__steam_audio_source_set_hrtf_interpolation(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__steam_audio_source_set_hrtf_interpolation(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__steam_audio_source_set_distance_model(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__steam_audio_source_set_distance_model(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__steam_audio_source_set_air_absorption(double source, double enabled)
    {
        return __EXT_JNI__steam_audio_source_set_air_absorption(source, enabled);
    }
    public double __EXT_NATIVE__steam_audio_source_set_air_absorption_coefficients(double source, double low, double mid, double high)
    {
        return __EXT_JNI__steam_audio_source_set_air_absorption_coefficients(source, low, mid, high);
    }
    public double __EXT_NATIVE__steam_audio_source_set_directivity(double source, double dipole_weight, double dipole_power)
    {
        return __EXT_JNI__steam_audio_source_set_directivity(source, dipole_weight, dipole_power);
    }
    public double __EXT_NATIVE__steam_audio_source_get_info(double source, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__steam_audio_source_get_info(source, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__steam_audio_material_create(double absorption_low, double absorption_mid, double absorption_high, double scattering, double transmission_low, double transmission_mid, double transmission_high)
    {
        return __EXT_JNI__steam_audio_material_create(absorption_low, absorption_mid, absorption_high, scattering, transmission_low, transmission_mid, transmission_high);
    }
    public double __EXT_NATIVE__steam_audio_material_set(double material, double absorption_low, double absorption_mid, double absorption_high, double scattering, double transmission_low, double transmission_mid, double transmission_high)
    {
        return __EXT_JNI__steam_audio_material_set(material, absorption_low, absorption_mid, absorption_high, scattering, transmission_low, transmission_mid, transmission_high);
    }
    public double __EXT_NATIVE__steam_audio_material_destroy(double material)
    {
        return __EXT_JNI__steam_audio_material_destroy(material);
    }
    public double __EXT_NATIVE__steam_audio_mesh_create_box(double x1, double y1, double z1, double x2, double y2, double z2, double material)
    {
        return __EXT_JNI__steam_audio_mesh_create_box(x1, y1, z1, x2, y2, z2, material);
    }
    public double __EXT_NATIVE__steam_audio_mesh_create_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__steam_audio_mesh_create_buffer(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__steam_audio_mesh_create_instance(double mesh)
    {
        return __EXT_JNI__steam_audio_mesh_create_instance(mesh);
    }
    public double __EXT_NATIVE__steam_audio_mesh_set_transform(double mesh, double x, double y, double z, double xrotation, double yrotation, double zrotation, double xscale, double yscale, double zscale)
    {
        return __EXT_JNI__steam_audio_mesh_set_transform(mesh, x, y, z, xrotation, yrotation, zrotation, xscale, yscale, zscale);
    }
    public double __EXT_NATIVE__steam_audio_mesh_set_material(double mesh, double material)
    {
        return __EXT_JNI__steam_audio_mesh_set_material(mesh, material);
    }
    public double __EXT_NATIVE__steam_audio_mesh_set_enabled(double mesh, double enabled)
    {
        return __EXT_JNI__steam_audio_mesh_set_enabled(mesh, enabled);
    }
    public double __EXT_NATIVE__steam_audio_mesh_destroy(double mesh)
    {
        return __EXT_JNI__steam_audio_mesh_destroy(mesh);
    }
    public double __EXT_NATIVE__steam_audio_scene_clear()
    {
        return __EXT_JNI__steam_audio_scene_clear();
    }
    public double __EXT_NATIVE__steam_audio_scene_is_ready()
    {
        return __EXT_JNI__steam_audio_scene_is_ready();
    }
    public double __EXT_NATIVE__steam_audio_source_set_occlusion(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__steam_audio_source_set_occlusion(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__steam_audio_source_set_transmission(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__steam_audio_source_set_transmission(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__steam_audio_reflections_start(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__steam_audio_reflections_start(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__steam_audio_reflections_stop()
    {
        return __EXT_JNI__steam_audio_reflections_stop();
    }
    public double __EXT_NATIVE__steam_audio_reflections_set_volume(double volume)
    {
        return __EXT_JNI__steam_audio_reflections_set_volume(volume);
    }
    public double __EXT_NATIVE__steam_audio_reverb_set_mode(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__steam_audio_reverb_set_mode(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__steam_audio_reverb_get_info(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__steam_audio_reverb_get_info(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__steam_audio_source_set_reverb(double source, double level)
    {
        return __EXT_JNI__steam_audio_source_set_reverb(source, level);
    }
    public double __EXT_NATIVE__steam_audio_source_set_reflections(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__steam_audio_source_set_reflections(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__steam_audio_source_set_pathing(double source, double enabled, double level)
    {
        return __EXT_JNI__steam_audio_source_set_pathing(source, enabled, level);
    }
    public double __EXT_NATIVE__steam_audio_probes_create()
    {
        return __EXT_JNI__steam_audio_probes_create();
    }
    public double __EXT_NATIVE__steam_audio_probes_add(double probes, double x, double y, double z, double radius)
    {
        return __EXT_JNI__steam_audio_probes_add(probes, x, y, z, radius);
    }
    public double __EXT_NATIVE__steam_audio_probes_add_floor(double probes, double x1, double y1, double z1, double x2, double y2, double z2, double spacing, double height, double up_x, double up_y, double up_z)
    {
        return __EXT_JNI__steam_audio_probes_add_floor(probes, x1, y1, z1, x2, y2, z2, spacing, height, up_x, up_y, up_z);
    }
    public double __EXT_NATIVE__steam_audio_probes_add_source_point(double probes, double x, double y, double z, double radius)
    {
        return __EXT_JNI__steam_audio_probes_add_source_point(probes, x, y, z, radius);
    }
    public double __EXT_NATIVE__steam_audio_probes_get_count(double probes)
    {
        return __EXT_JNI__steam_audio_probes_get_count(probes);
    }
    public double __EXT_NATIVE__steam_audio_probes_get_position(double probes, double index, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__steam_audio_probes_get_position(probes, index, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__steam_audio_probes_bake(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__steam_audio_probes_bake(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__steam_audio_bake_cancel()
    {
        return __EXT_JNI__steam_audio_bake_cancel();
    }
    public double __EXT_NATIVE__steam_audio_probes_use(double probes, double enabled)
    {
        return __EXT_JNI__steam_audio_probes_use(probes, enabled);
    }
    public double __EXT_NATIVE__steam_audio_probes_save(double probes, String path)
    {
        return __EXT_JNI__steam_audio_probes_save(probes, path);
    }
    public double __EXT_NATIVE__steam_audio_probes_load(String path)
    {
        return __EXT_JNI__steam_audio_probes_load(path);
    }
    public double __EXT_NATIVE__steam_audio_probes_load_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__steam_audio_probes_load_buffer(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__steam_audio_probes_destroy(double probes)
    {
        return __EXT_JNI__steam_audio_probes_destroy(probes);
    }
    public double __EXT_NATIVE____steam_audio_check_library()
    {
        return __EXT_JNI____steam_audio_check_library();
    }
}