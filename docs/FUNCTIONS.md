# GMSteamAudio: every function

Made from `spec.gmidl` by `tools/make_functions.py`. How to use them: [GUIDE.md](GUIDE.md).

Functions that can fail return `0` or a handle when they worked and a negative `SteamAudioError` when not; `steam_audio_last_error()` says why.

## Enums

**`SteamAudioError`** (constants) 

- `SteamAudioError.Ok` = 0
- `SteamAudioError.NotInitialized` = -1
- `SteamAudioError.AlreadyInitialized` = -2
- `SteamAudioError.DeviceFailed` = -3
- `SteamAudioError.SdkFailed` = -4
- `SteamAudioError.InvalidHandle` = -5
- `SteamAudioError.FileNotFound` = -6
- `SteamAudioError.DecodeFailed` = -7
- `SteamAudioError.InvalidArgument` = -8
- `SteamAudioError.Unsupported` = -9
- `SteamAudioError.Busy` = -10
- `SteamAudioError.LibraryMissing` = -11: the extension's library (or Steam Audio's) is missing or was blocked

**`SteamAudioSpatialize`** (constants) How a source is placed in space

- `SteamAudioSpatialize.Off` = 0: plays as is (stereo stays stereo): music, UI
- `SteamAudioSpatialize.Panning` = 1: amplitude panning between the speakers: cheap, no HRTF
- `SteamAudioSpatialize.Binaural` = 2: HRTF: true 3D on headphones (front / back / above / below)

**`SteamAudioHrtfInterpolation`** (constants) 

- `SteamAudioHrtfInterpolation.Nearest` = 0: cheapest
- `SteamAudioHrtfInterpolation.Bilinear` = 1: smoother for fast-moving sources, ~2x the CPU of nearest

**`SteamAudioDistanceModel`** (constants) How loudness falls with distance

- `SteamAudioDistanceModel.None` = 0: no distance attenuation
- `SteamAudioDistanceModel.Default` = 1: Steam Audio's physical model: inverse distance, 1 inside 1 meter
- `SteamAudioDistanceModel.Inverse` = 2: inverse distance from min_distance (1 inside it)
- `SteamAudioDistanceModel.Linear` = 3: 1 at min_distance, 0 at max_distance, a straight line between (game-style)

**`SteamAudioSourceState`** (constants) 

- `SteamAudioSourceState.Stopped` = 0
- `SteamAudioSourceState.Playing` = 1
- `SteamAudioSourceState.Paused` = 2

**`SteamAudioPcmFormat`** (constants) steam_audio_sound_from_pcm: sample format of the buffer

- `SteamAudioPcmFormat.S16` = 0: signed 16-bit (buffer_s16), interleaved
- `SteamAudioPcmFormat.F32` = 1: 32-bit float (buffer_f32), interleaved

**`SteamAudioMaterial`** (constants) Ready-made wall materials: pass one wherever a function asks for a material

- `SteamAudioMaterial.Generic` = 0
- `SteamAudioMaterial.Brick` = 1
- `SteamAudioMaterial.Concrete` = 2
- `SteamAudioMaterial.Ceramic` = 3
- `SteamAudioMaterial.Gravel` = 4
- `SteamAudioMaterial.Carpet` = 5
- `SteamAudioMaterial.Glass` = 6
- `SteamAudioMaterial.Plaster` = 7
- `SteamAudioMaterial.Wood` = 8
- `SteamAudioMaterial.Metal` = 9
- `SteamAudioMaterial.Stone` = 10
- `SteamAudioMaterial.Curtain` = 11

**`SteamAudioOcclusion`** (constants) What a wall between a source and the listener does

- `SteamAudioOcclusion.Off` = 0: walls are ignored (default)
- `SteamAudioOcclusion.Ray` = 1: one ray: the source is heard or hidden. Cheapest
- `SteamAudioOcclusion.Volumetric` = 2: the source is a ball: it fades as it goes behind a corner

**`SteamAudioTransmission`** (constants) What still comes through the wall

- `SteamAudioTransmission.Off` = 0: nothing
- `SteamAudioTransmission.Simple` = 1: the same amount of every tone
- `SteamAudioTransmission.Full` = 2: low, middle and high tones each by their own amount (default): sounds muffled

**`SteamAudioReflectionType`** (constants) How the echo is made

- `SteamAudioReflectionType.Auto` = 0: Parametric on phones, Convolution elsewhere (default)
- `SteamAudioReflectionType.Parametric` = 1: only the length of the echo in three tone bands. Very cheap, for phones
- `SteamAudioReflectionType.Hybrid` = 2: the first part of the echo exactly, the rest as Parametric
- `SteamAudioReflectionType.Convolution` = 3: the whole echo exactly, each reflection with its direction. Most CPU

**`SteamAudioQuality`** (constants) 

- `SteamAudioQuality.Low` = 0
- `SteamAudioQuality.Medium` = 1
- `SteamAudioQuality.High` = 2

**`SteamAudioReflections`** (constants) Where the echo data comes from

- `SteamAudioReflections.Off` = 0
- `SteamAudioReflections.Realtime` = 1: worked out while the game runs
- `SteamAudioReflections.Baked` = 2: read from probes baked in advance

## Structs

## Engine

### `steam_audio_init(settings)`

Opens the output device and starts the engine. settings: a SteamAudioSettings struct or undefined.

### `steam_audio_shutdown()`

Stops everything and frees all sounds, sources and HRTFs. Called by itself at game end

### `steam_audio_is_initialized()`



### `steam_audio_get_version()`

"GMSteamAudio x.y.z (Steam Audio a.b.c)"

### `steam_audio_get_stats()`



### `steam_audio_set_master_volume(volume)`

Volume of everything the extension plays (0..1+). Default 1

### `steam_audio_get_master_volume()`



### `steam_audio_set_paused(paused)`

Pauses / resumes every source at once (the game lost focus, pause menu). The device keeps running

### `steam_audio_set_units(meters_per_unit)`

How many meters one world unit is (2D games: often 1 / 64 or so). Default 1

### `steam_audio_set_left_handed(left_handed)`

true (default): left-handed world, as GameMaker's 3D camera. false: right-handed (OpenGL / most 3D tools)

### `steam_audio_render(data, offset, frames)`

Only with settings.offline: writes `frames` stereo frames (2 x 32-bit float each) into the buffer, as fast as the processor can. Walls and echo are worked out on the way, so the result is the same every time

### `steam_audio_device_count()`



### `steam_audio_device_name(index)`



### `steam_audio_device_set(index)`

Moves the output to another device (-1 = the system's default). Sources keep playing

## Listener

### `steam_audio_listener_set_position(x, y, z)`



### `steam_audio_listener_set_orientation(forward_x, forward_y, forward_z, up_x, up_y, up_z)`

forward: where the listener looks. up: the top of its head. Neither needs to be normalized

## HRTF

### `steam_audio_hrtf_load_sofa(path, volume, normalize)`

Loads a SOFA file (AES69) as a custom HRTF. volume: linear gain (1 = as is). normalize: RMS-normalize it so it is as loud as the built-in one. Returns the HRTF handle or a negative SteamAudioError

### `steam_audio_hrtf_set(hrtf)`

The HRTF every binaural source uses. 0 = the built-in one (default)

### `steam_audio_hrtf_get()`



### `steam_audio_hrtf_destroy(hrtf)`

Frees a SOFA HRTF (the built-in one is used again if it was the current one)

## Sounds (decoded audio data a source plays)

### `steam_audio_sound_load(path)`

Decodes a whole file (WAV, OGG, MP3, FLAC) into memory, resampled to the engine's rate. Returns the sound handle or a negative SteamAudioError. Android / iOS bundle files: use buffer_load + steam_audio_sound_decode

### `steam_audio_sound_load_async(path, callback)`

Same as steam_audio_sound_load, on a worker thread. callback(sound) gets the handle or a negative SteamAudioError

### `steam_audio_sound_decode(data, offset, size)`

Decodes an encoded file (WAV, OGG, MP3, FLAC) held in a buffer, e.g. from buffer_load

### `steam_audio_sound_from_pcm(data, offset, frames, channels, sample_rate, format)`

Raw interleaved PCM in a buffer (procedural audio, recordings). channels: 1 or 2

### `steam_audio_sound_destroy(sound)`

Frees a sound. Sources still playing it stop

### `steam_audio_sound_get_length(sound)`

Length in seconds

### `steam_audio_sound_get_channels(sound)`



## Sources (a sound playing at a place)

### `steam_audio_source_create(sound)`

A source that plays `sound` (0 = none yet). Starts stopped, binaural, at 0,0,0, distance model Default

### `steam_audio_source_destroy(source)`



### `steam_audio_play_at(sound, x, y, z, volume)`

Fire and forget: plays `sound` once at a position (binaural, default distance model) and frees the source at the end. Returns the source handle (valid until the sound ends) or a negative SteamAudioError

### `steam_audio_source_set_sound(source, sound)`



### `steam_audio_source_play(source)`

Plays from the start (or from where it was paused)

### `steam_audio_source_pause(source)`



### `steam_audio_source_stop(source)`

Stops and rewinds

### `steam_audio_source_get_state(source)`



### `steam_audio_source_set_end_callback(source, callback)`

Called (once, on the next game frame) each time the source reaches the end of a non-looping sound: callback(source)

### `steam_audio_source_set_position(source, x, y, z)`



### `steam_audio_source_set_orientation(source, forward_x, forward_y, forward_z, up_x, up_y, up_z)`

Where the source faces (only matters with directivity). up: the source's up vector

### `steam_audio_source_set_volume(source, volume)`

Linear gain (0..1+). Changes are smoothed over one block, so per-frame changes don't click

### `steam_audio_source_set_pitch(source, pitch)`

Playback speed and pitch together (0.1..4). 1 = normal

### `steam_audio_source_set_loop(source, loop)`



### `steam_audio_source_set_time(source, seconds)`

Seek, in seconds

### `steam_audio_source_get_time(source)`



### `steam_audio_source_set_spatialize(source, mode)`



### `steam_audio_source_set_spatial_blend(source, blend)`

0 = not spatialized at all, 1 = fully (default). Between: a mix, e.g. for sources very close to the listener

### `steam_audio_source_set_hrtf_interpolation(source, mode)`



### `steam_audio_source_set_distance_model(source, model, min_distance, max_distance)`

min_distance / max_distance in world units (max_distance only matters for Linear)

### `steam_audio_source_set_air_absorption(source, enabled)`

Air absorbs high frequencies more than low ones over distance (far explosions sound duller). Default on

### `steam_audio_source_set_air_absorption_coefficients(source, low, mid, high)`

Custom air absorption: exponential decay per meter in the low (< 800 Hz), mid (800 Hz - 8 kHz) and high (> 8 kHz) bands. Negative values restore Steam Audio's physical model

### `steam_audio_source_set_directivity(source, dipole_weight, dipole_power)`

Directivity: dipole_weight 0 = omnidirectional (default), 0.5 = cardioid, 1 = figure-eight; dipole_power sharpens it (1..4). The source faces its orientation's forward vector

### `steam_audio_source_get_info(source)`



## Scene: the walls that block sound and send back its echo

### `steam_audio_material_create(absorption_low, absorption_mid, absorption_high, scattering, transmission_low, transmission_mid, transmission_high)`

Your own material. All values 0..1. absorption: the part of the sound the surface swallows (1 = no echo). scattering: 0 = reflects like a mirror, 1 = in all directions. transmission: what comes through a wall. low is below 800 Hz, mid up to 8 kHz, high above. Returns a handle to use wherever a material is asked for

### `steam_audio_material_set(material, absorption_low, absorption_mid, absorption_high, scattering, transmission_low, transmission_mid, transmission_high)`

Changes one of your own materials, on every mesh that uses it

### `steam_audio_material_destroy(material)`

Frees one of your own materials. Meshes that use it become Generic

### `steam_audio_mesh_create_box(x1, y1, z1, x2, y2, z2, material)`

A box between two opposite corners: a wall, a floor, a pillar

### `steam_audio_mesh_create_buffer(data, offset, vertex_count, stride, position_offset, material)`

Triangles from a buffer, three vertices each. stride: bytes from one vertex to the next. position_offset: where x, y, z (three buffer_f32) start inside a vertex. For a vertex buffer see steam_audio_mesh_create_vertex_buffer

### `steam_audio_mesh_create_instance(mesh)`

Another copy of a mesh, with its own place and material. The triangles are shared

### `steam_audio_mesh_set_transform(mesh, x, y, z, xrotation, yrotation, zrotation, xscale, yscale, zscale)`

Places a mesh, with the numbers of matrix_build: doors, lifts, vehicles. A mesh you never move is a little cheaper

### `steam_audio_mesh_set_material(mesh, material)`



### `steam_audio_mesh_set_enabled(mesh, enabled)`

false: sound goes through as if the mesh were not there

### `steam_audio_mesh_destroy(mesh)`



### `steam_audio_scene_clear()`

Removes every mesh

### `steam_audio_scene_is_ready()`

true when the simulation uses all the changes you made

### `steam_audio_source_set_occlusion(source, mode, radius, samples)`

Walls block this source. radius: size of the ball for Volumetric, in world units. samples: its points (1..128, 16 is fine). Off by default

### `steam_audio_source_set_transmission(source, mode, max_walls)`

What comes through when a wall blocks the source. max_walls: how many walls in a row count (1..8). Only with occlusion. Default Full, 4

## Echo and paths

### `steam_audio_reflections_start(settings)`

Starts the echo simulation on its own thread. settings: a SteamAudioReflectionSettings struct or undefined. Call it again to change the settings. Sources stay dry until steam_audio_source_set_reverb / _set_reflections

### `steam_audio_reflections_stop()`



### `steam_audio_reflections_set_volume(volume)`

Volume of all echo. Default 1

### `steam_audio_reverb_set_mode(mode)`

Where the listener's own echo comes from: Realtime (default), Baked or Off

### `steam_audio_reverb_get_info()`



### `steam_audio_source_set_reverb(source, level)`

How much of this source goes into the echo of the listener's room (0 = none, the default; 1 = natural). One echo for all sources, so it costs the same for 1 or 64

### `steam_audio_source_set_reflections(source, mode, level)`

The source's own echo, from where it stands: more exact, much more CPU (see max_sources). Baked needs a source point near it in the probes. Off by default. Don't use it together with steam_audio_source_set_reverb

### `steam_audio_source_set_pathing(source, enabled, level)`

The source is also heard through open doors and round corners, from the side of the opening. Needs probes baked with pathing. Turns on Ray occlusion when the source has none

## Probes: places where the echo is worked out in advance

### `steam_audio_probes_create()`

An empty set of probes

### `steam_audio_probes_add(probes, x, y, z, radius)`

One probe. radius: how far it counts, in world units

### `steam_audio_probes_add_floor(probes, x1, y1, z1, x2, y2, z2, spacing, height, up_x, up_y, up_z)`

Probes every `spacing` units above all floors inside a box, `height` above the floor. up: which way is up in your world. Returns how many were added, or a negative SteamAudioError

### `steam_audio_probes_add_source_point(probes, x, y, z, radius)`

Also bakes the echo of a source that stands here, for steam_audio_source_set_reflections(source, Baked, ...). The data counts for sources up to `radius` from the point, and is stored in probes up to 100 m from it

### `steam_audio_probes_get_count(probes)`



### `steam_audio_probes_get_position(probes, index)`



### `steam_audio_probes_bake(probes, settings, on_progress, on_done)`

Works out the data on other threads, with the walls as they are now. on_progress(part), part from 0 to 1, or undefined. on_done(error) is called once. One bake at a time

### `steam_audio_bake_cancel()`

Stops the bake. on_done gets SteamAudioError.Busy

### `steam_audio_probes_use(probes, enabled)`

Uses the probes' data (true) or stops using it. A set in use can't be changed or baked

### `steam_audio_probes_save(probes, path)`



### `steam_audio_probes_load(path)`

Returns a new set of probes with its data, or a negative SteamAudioError. Use the same steam_audio_set_units and steam_audio_set_left_handed as when it was baked

### `steam_audio_probes_load_buffer(data, offset, size)`



### `steam_audio_probes_destroy(probes)`



## Written in GML (script GMSteamAudio_Helpers)

### `steam_audio_last_error()`

The last error as text, `""` when the last call worked. Also says so when the library itself is missing.

### `steam_audio_mesh_create_vertex_buffer(vertex_buffer, stride, position_offset, material)`

A mesh from a vertex buffer made for `pr_trianglelist`. `stride`: bytes of one vertex. `position_offset`: bytes before its x, y, z (0 when the format starts with the position). Call it before `vertex_freeze`.
