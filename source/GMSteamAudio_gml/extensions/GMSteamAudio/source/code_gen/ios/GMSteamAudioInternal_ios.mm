// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMSteamAudioInternal_ios.h"
#import "native/GMSteamAudioInternal_exports.h"
#import <objc/runtime.h>


extern "C" const char* extOptGetString(char* _ext, char* _opt);

// Adapter: matches const signature expected by the C++ API
static const char* ExtOptGetString(const char* ext, const char* opt)
{
    return extOptGetString(const_cast<char*>(ext), const_cast<char*>(opt));
}

static BOOL GMIsSubclassOf(Class cls, Class base)
{
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        if (c == base) return YES;
    }
    return NO;
}

static void GMInjectSelectorsIntoSubclass(Class subclass, Class base)
{
    // Build set of methods already defined on subclass
    unsigned subCount = 0;
    Method *subList = class_copyMethodList(subclass, &subCount);

    CFMutableSetRef owned = CFSetCreateMutable(kCFAllocatorDefault, 0, NULL);
    for (unsigned i = 0; i < subCount; ++i) {
        CFSetAddValue(owned, method_getName(subList[i]));
    }

    // Walk base class methods
    unsigned baseCount = 0;
    Method *baseList = class_copyMethodList(base, &baseCount);

    for (unsigned i = 0; i < baseCount; ++i) {
        SEL sel = method_getName(baseList[i]);
        const char *name = sel_getName(sel);

        // Only inject extension selectors (methods prefixed with __EXT_NATIVE__)
        if (!name || strncmp(name, "__EXT_NATIVE__", 13) != 0) continue;

        // Add only if subclass doesn't already have it
        if (!CFSetContainsValue(owned, sel)) {
            IMP imp = method_getImplementation(baseList[i]);
            const char *types = method_getTypeEncoding(baseList[i]);
            if (class_addMethod(subclass, sel, imp, types)) {
                CFSetAddValue(owned, sel);
            }
        }
    }

    if (subList) free(subList);
    if (baseList) free(baseList);
    if (owned) CFRelease(owned);
}

@implementation GMSteamAudioInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMSteamAudioInternal class];

    for (int i = 0; i < num; ++i) {
        Class cls = classes[i];
        if (cls == base) continue;

        // We only care about direct or indirect subclasses
        if (GMIsSubclassOf(cls, base)) {
            GMInjectSelectorsIntoSubclass(cls, base);
        }
    }

    free(classes);

    gm::details::GMRTRunnerInterface ri{};
    ri.ExtOptGetString = &ExtOptGetString;
    GMExtensionInitialise(&ri, sizeof(ri));
}

- (double)__EXT_NATIVE__steam_audio_init:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__steam_audio_init(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__steam_audio_shutdown
{
    return __EXT_NATIVE__steam_audio_shutdown();
}
- (double)__EXT_NATIVE__steam_audio_is_initialized
{
    return __EXT_NATIVE__steam_audio_is_initialized();
}
- (char*)__EXT_NATIVE____steam_audio_last_error
{
    return __EXT_NATIVE____steam_audio_last_error();
}
- (char*)__EXT_NATIVE__steam_audio_get_version
{
    return __EXT_NATIVE__steam_audio_get_version();
}
- (double)__EXT_NATIVE__steam_audio_get_stats:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    return __EXT_NATIVE__steam_audio_get_stats(__ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__steam_audio_set_master_volume:(double)volume
{
    return __EXT_NATIVE__steam_audio_set_master_volume(volume);
}
- (double)__EXT_NATIVE__steam_audio_get_master_volume
{
    return __EXT_NATIVE__steam_audio_get_master_volume();
}
- (double)__EXT_NATIVE__steam_audio_set_paused:(double)paused
{
    return __EXT_NATIVE__steam_audio_set_paused(paused);
}
- (double)__EXT_NATIVE__steam_audio_set_units:(double)meters_per_unit
{
    return __EXT_NATIVE__steam_audio_set_units(meters_per_unit);
}
- (double)__EXT_NATIVE__steam_audio_set_left_handed:(double)left_handed
{
    return __EXT_NATIVE__steam_audio_set_left_handed(left_handed);
}
- (double)__EXT_NATIVE__steam_audio_render:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__steam_audio_render(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__steam_audio_device_count
{
    return __EXT_NATIVE__steam_audio_device_count();
}
- (char*)__EXT_NATIVE__steam_audio_device_name:(double)index
{
    return __EXT_NATIVE__steam_audio_device_name(index);
}
- (double)__EXT_NATIVE__steam_audio_device_set:(double)index
{
    return __EXT_NATIVE__steam_audio_device_set(index);
}
- (double)__EXT_NATIVE__steam_audio_listener_set_position:(double)x arg1:(double)y arg2:(double)z
{
    return __EXT_NATIVE__steam_audio_listener_set_position(x, y, z);
}
- (double)__EXT_NATIVE__steam_audio_listener_set_orientation:(double)forward_x arg1:(double)forward_y arg2:(double)forward_z arg3:(double)up_x arg4:(double)up_y arg5:(double)up_z
{
    return __EXT_NATIVE__steam_audio_listener_set_orientation(forward_x, forward_y, forward_z, up_x, up_y, up_z);
}
- (double)__EXT_NATIVE__steam_audio_hrtf_load_sofa:(char*)path arg1:(double)volume arg2:(double)normalize
{
    return __EXT_NATIVE__steam_audio_hrtf_load_sofa(path, volume, normalize);
}
- (double)__EXT_NATIVE__steam_audio_hrtf_set:(double)hrtf
{
    return __EXT_NATIVE__steam_audio_hrtf_set(hrtf);
}
- (double)__EXT_NATIVE__steam_audio_hrtf_get
{
    return __EXT_NATIVE__steam_audio_hrtf_get();
}
- (double)__EXT_NATIVE__steam_audio_hrtf_destroy:(double)hrtf
{
    return __EXT_NATIVE__steam_audio_hrtf_destroy(hrtf);
}
- (double)__EXT_NATIVE__steam_audio_sound_load:(char*)path
{
    return __EXT_NATIVE__steam_audio_sound_load(path);
}
- (double)__EXT_NATIVE__steam_audio_sound_load_async:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__steam_audio_sound_load_async(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__steam_audio_sound_decode:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__steam_audio_sound_decode(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__steam_audio_sound_from_pcm:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__steam_audio_sound_from_pcm(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__steam_audio_sound_destroy:(double)sound
{
    return __EXT_NATIVE__steam_audio_sound_destroy(sound);
}
- (double)__EXT_NATIVE__steam_audio_sound_get_length:(double)sound
{
    return __EXT_NATIVE__steam_audio_sound_get_length(sound);
}
- (double)__EXT_NATIVE__steam_audio_sound_get_channels:(double)sound
{
    return __EXT_NATIVE__steam_audio_sound_get_channels(sound);
}
- (double)__EXT_NATIVE__steam_audio_source_create:(double)sound
{
    return __EXT_NATIVE__steam_audio_source_create(sound);
}
- (double)__EXT_NATIVE__steam_audio_source_destroy:(double)source
{
    return __EXT_NATIVE__steam_audio_source_destroy(source);
}
- (double)__EXT_NATIVE__steam_audio_play_at:(double)sound arg1:(double)x arg2:(double)y arg3:(double)z arg4:(double)volume
{
    return __EXT_NATIVE__steam_audio_play_at(sound, x, y, z, volume);
}
- (double)__EXT_NATIVE__steam_audio_source_set_sound:(double)source arg1:(double)sound
{
    return __EXT_NATIVE__steam_audio_source_set_sound(source, sound);
}
- (double)__EXT_NATIVE__steam_audio_source_play:(double)source
{
    return __EXT_NATIVE__steam_audio_source_play(source);
}
- (double)__EXT_NATIVE__steam_audio_source_pause:(double)source
{
    return __EXT_NATIVE__steam_audio_source_pause(source);
}
- (double)__EXT_NATIVE__steam_audio_source_stop:(double)source
{
    return __EXT_NATIVE__steam_audio_source_stop(source);
}
- (double)__EXT_NATIVE__steam_audio_source_get_state:(double)source
{
    return __EXT_NATIVE__steam_audio_source_get_state(source);
}
- (double)__EXT_NATIVE__steam_audio_source_set_end_callback:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__steam_audio_source_set_end_callback(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__steam_audio_source_set_position:(double)source arg1:(double)x arg2:(double)y arg3:(double)z
{
    return __EXT_NATIVE__steam_audio_source_set_position(source, x, y, z);
}
- (double)__EXT_NATIVE__steam_audio_source_set_orientation:(double)source arg1:(double)forward_x arg2:(double)forward_y arg3:(double)forward_z arg4:(double)up_x arg5:(double)up_y arg6:(double)up_z
{
    return __EXT_NATIVE__steam_audio_source_set_orientation(source, forward_x, forward_y, forward_z, up_x, up_y, up_z);
}
- (double)__EXT_NATIVE__steam_audio_source_set_volume:(double)source arg1:(double)volume
{
    return __EXT_NATIVE__steam_audio_source_set_volume(source, volume);
}
- (double)__EXT_NATIVE__steam_audio_source_set_pitch:(double)source arg1:(double)pitch
{
    return __EXT_NATIVE__steam_audio_source_set_pitch(source, pitch);
}
- (double)__EXT_NATIVE__steam_audio_source_set_loop:(double)source arg1:(double)loop
{
    return __EXT_NATIVE__steam_audio_source_set_loop(source, loop);
}
- (double)__EXT_NATIVE__steam_audio_source_set_time:(double)source arg1:(double)seconds
{
    return __EXT_NATIVE__steam_audio_source_set_time(source, seconds);
}
- (double)__EXT_NATIVE__steam_audio_source_get_time:(double)source
{
    return __EXT_NATIVE__steam_audio_source_get_time(source);
}
- (double)__EXT_NATIVE__steam_audio_source_set_spatialize:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__steam_audio_source_set_spatialize(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__steam_audio_source_set_spatial_blend:(double)source arg1:(double)blend
{
    return __EXT_NATIVE__steam_audio_source_set_spatial_blend(source, blend);
}
- (double)__EXT_NATIVE__steam_audio_source_set_hrtf_interpolation:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__steam_audio_source_set_hrtf_interpolation(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__steam_audio_source_set_distance_model:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__steam_audio_source_set_distance_model(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__steam_audio_source_set_air_absorption:(double)source arg1:(double)enabled
{
    return __EXT_NATIVE__steam_audio_source_set_air_absorption(source, enabled);
}
- (double)__EXT_NATIVE__steam_audio_source_set_air_absorption_coefficients:(double)source arg1:(double)low arg2:(double)mid arg3:(double)high
{
    return __EXT_NATIVE__steam_audio_source_set_air_absorption_coefficients(source, low, mid, high);
}
- (double)__EXT_NATIVE__steam_audio_source_set_directivity:(double)source arg1:(double)dipole_weight arg2:(double)dipole_power
{
    return __EXT_NATIVE__steam_audio_source_set_directivity(source, dipole_weight, dipole_power);
}
- (double)__EXT_NATIVE__steam_audio_source_get_info:(double)source arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__steam_audio_source_get_info(source, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__steam_audio_material_create:(double)absorption_low arg1:(double)absorption_mid arg2:(double)absorption_high arg3:(double)scattering arg4:(double)transmission_low arg5:(double)transmission_mid arg6:(double)transmission_high
{
    return __EXT_NATIVE__steam_audio_material_create(absorption_low, absorption_mid, absorption_high, scattering, transmission_low, transmission_mid, transmission_high);
}
- (double)__EXT_NATIVE__steam_audio_material_set:(double)material arg1:(double)absorption_low arg2:(double)absorption_mid arg3:(double)absorption_high arg4:(double)scattering arg5:(double)transmission_low arg6:(double)transmission_mid arg7:(double)transmission_high
{
    return __EXT_NATIVE__steam_audio_material_set(material, absorption_low, absorption_mid, absorption_high, scattering, transmission_low, transmission_mid, transmission_high);
}
- (double)__EXT_NATIVE__steam_audio_material_destroy:(double)material
{
    return __EXT_NATIVE__steam_audio_material_destroy(material);
}
- (double)__EXT_NATIVE__steam_audio_mesh_create_box:(double)x1 arg1:(double)y1 arg2:(double)z1 arg3:(double)x2 arg4:(double)y2 arg5:(double)z2 arg6:(double)material
{
    return __EXT_NATIVE__steam_audio_mesh_create_box(x1, y1, z1, x2, y2, z2, material);
}
- (double)__EXT_NATIVE__steam_audio_mesh_create_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__steam_audio_mesh_create_buffer(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__steam_audio_mesh_create_instance:(double)mesh
{
    return __EXT_NATIVE__steam_audio_mesh_create_instance(mesh);
}
- (double)__EXT_NATIVE__steam_audio_mesh_set_transform:(double)mesh arg1:(double)x arg2:(double)y arg3:(double)z arg4:(double)xrotation arg5:(double)yrotation arg6:(double)zrotation arg7:(double)xscale arg8:(double)yscale arg9:(double)zscale
{
    return __EXT_NATIVE__steam_audio_mesh_set_transform(mesh, x, y, z, xrotation, yrotation, zrotation, xscale, yscale, zscale);
}
- (double)__EXT_NATIVE__steam_audio_mesh_set_material:(double)mesh arg1:(double)material
{
    return __EXT_NATIVE__steam_audio_mesh_set_material(mesh, material);
}
- (double)__EXT_NATIVE__steam_audio_mesh_set_enabled:(double)mesh arg1:(double)enabled
{
    return __EXT_NATIVE__steam_audio_mesh_set_enabled(mesh, enabled);
}
- (double)__EXT_NATIVE__steam_audio_mesh_destroy:(double)mesh
{
    return __EXT_NATIVE__steam_audio_mesh_destroy(mesh);
}
- (double)__EXT_NATIVE__steam_audio_scene_clear
{
    return __EXT_NATIVE__steam_audio_scene_clear();
}
- (double)__EXT_NATIVE__steam_audio_scene_is_ready
{
    return __EXT_NATIVE__steam_audio_scene_is_ready();
}
- (double)__EXT_NATIVE__steam_audio_source_set_occlusion:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__steam_audio_source_set_occlusion(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__steam_audio_source_set_transmission:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__steam_audio_source_set_transmission(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__steam_audio_reflections_start:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__steam_audio_reflections_start(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__steam_audio_reflections_stop
{
    return __EXT_NATIVE__steam_audio_reflections_stop();
}
- (double)__EXT_NATIVE__steam_audio_reflections_set_volume:(double)volume
{
    return __EXT_NATIVE__steam_audio_reflections_set_volume(volume);
}
- (double)__EXT_NATIVE__steam_audio_reverb_set_mode:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__steam_audio_reverb_set_mode(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__steam_audio_reverb_get_info:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    return __EXT_NATIVE__steam_audio_reverb_get_info(__ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__steam_audio_source_set_reverb:(double)source arg1:(double)level
{
    return __EXT_NATIVE__steam_audio_source_set_reverb(source, level);
}
- (double)__EXT_NATIVE__steam_audio_source_set_reflections:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__steam_audio_source_set_reflections(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__steam_audio_source_set_pathing:(double)source arg1:(double)enabled arg2:(double)level
{
    return __EXT_NATIVE__steam_audio_source_set_pathing(source, enabled, level);
}
- (double)__EXT_NATIVE__steam_audio_probes_create
{
    return __EXT_NATIVE__steam_audio_probes_create();
}
- (double)__EXT_NATIVE__steam_audio_probes_add:(double)probes arg1:(double)x arg2:(double)y arg3:(double)z arg4:(double)radius
{
    return __EXT_NATIVE__steam_audio_probes_add(probes, x, y, z, radius);
}
- (double)__EXT_NATIVE__steam_audio_probes_add_floor:(double)probes arg1:(double)x1 arg2:(double)y1 arg3:(double)z1 arg4:(double)x2 arg5:(double)y2 arg6:(double)z2 arg7:(double)spacing arg8:(double)height arg9:(double)up_x arg10:(double)up_y arg11:(double)up_z
{
    return __EXT_NATIVE__steam_audio_probes_add_floor(probes, x1, y1, z1, x2, y2, z2, spacing, height, up_x, up_y, up_z);
}
- (double)__EXT_NATIVE__steam_audio_probes_add_source_point:(double)probes arg1:(double)x arg2:(double)y arg3:(double)z arg4:(double)radius
{
    return __EXT_NATIVE__steam_audio_probes_add_source_point(probes, x, y, z, radius);
}
- (double)__EXT_NATIVE__steam_audio_probes_get_count:(double)probes
{
    return __EXT_NATIVE__steam_audio_probes_get_count(probes);
}
- (double)__EXT_NATIVE__steam_audio_probes_get_position:(double)probes arg1:(double)index arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__steam_audio_probes_get_position(probes, index, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__steam_audio_probes_bake:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__steam_audio_probes_bake(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__steam_audio_bake_cancel
{
    return __EXT_NATIVE__steam_audio_bake_cancel();
}
- (double)__EXT_NATIVE__steam_audio_probes_use:(double)probes arg1:(double)enabled
{
    return __EXT_NATIVE__steam_audio_probes_use(probes, enabled);
}
- (double)__EXT_NATIVE__steam_audio_probes_save:(double)probes arg1:(char*)path
{
    return __EXT_NATIVE__steam_audio_probes_save(probes, path);
}
- (double)__EXT_NATIVE__steam_audio_probes_load:(char*)path
{
    return __EXT_NATIVE__steam_audio_probes_load(path);
}
- (double)__EXT_NATIVE__steam_audio_probes_load_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__steam_audio_probes_load_buffer(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__steam_audio_probes_destroy:(double)probes
{
    return __EXT_NATIVE__steam_audio_probes_destroy(probes);
}
- (double)__EXT_NATIVE____steam_audio_check_library
{
    return __EXT_NATIVE____steam_audio_check_library();
}
- (double)__EXT_NATIVE__GMSteamAudio_invocation_handler:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMSteamAudio_invocation_handler(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__GMSteamAudio_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMSteamAudio_queue_buffer(__arg_buffer, __arg_buffer_length);
}
@end

