# GMSteamAudio: guide

3D sound, walls and echo for GameMaker. Every function is listed in [FUNCTIONS.md](FUNCTIONS.md). The demo project shows
each part on its own page; "Walls and echo" is the one for walls, doors and rooms.

## 1. A sound at a place

```gml
var _error = steam_audio_init();                      // once, at game start
if (_error != SteamAudioError.Ok) show_debug_message(steam_audio_last_error());

sound = steam_audio_sound_load("engine.ogg");
source = steam_audio_source_create(sound);
steam_audio_source_set_position(source, x, y, z);
steam_audio_source_set_loop(source, true);
steam_audio_source_play(source);
```

Every step, tell it where the player's ears are:

```gml
steam_audio_listener_set_position(cam_x, cam_y, cam_z);
steam_audio_listener_set_orientation(look_x, look_y, look_z, up_x, up_y, up_z);
```

- **Units.** Sound needs real sizes. If 64 pixels are one meter, call `steam_audio_set_units(1 / 64)` before you make walls
  or probes.
- **Left or right handed.** The default is right for a 3D camera made with `matrix_build_lookat`. For a 2D game seen from above
  (room x and y as x and z) call `steam_audio_set_left_handed(false)`, as the demo does.
- GMSteamAudio plays its own sounds. `audio_play_sound` keeps working beside it, without walls or echo.
- Use headphones to judge `Binaural`.

## 2. Walls

```gml
wall = steam_audio_mesh_create_box(0, 0, 0, 10, 3, 0.2, SteamAudioMaterial.Brick);
steam_audio_source_set_occlusion(source, SteamAudioOcclusion.Volumetric, 0.5, 16);
steam_audio_source_set_transmission(source, SteamAudioTransmission.Full, 4);
```

- Walls do nothing until a source asks for them with `steam_audio_source_set_occlusion`.
- `Ray` looks at one point: cheap, and the sound changes at once as it passes a corner. `Volumetric` looks at a ball of
  points, so a source disappears behind a corner little by little.
- Transmission is what still comes **through** the wall: `Simple` makes it quieter, `Full` also duller.
- What comes through a box is exactly its material's transmission, whatever its thickness. Two boxes one behind the
  other let through a little more than they should (0.2 and 0.2 give 0.068 and not 0.04).
- For triangles use `steam_audio_mesh_create_buffer`, or `steam_audio_mesh_create_vertex_buffer` with the vertex buffer you
  draw. Use a simple version of your level: some hundred triangles sound the same as a hundred thousand. A wall drawn as
  a flat sheet lets through its material's transmission; a closed shape with a front and a back lets through less
  (0.2 gives 0.09).

### Doors and other things that move

```gml
door = steam_audio_mesh_create_box(0, 0, 0, 1, 2, 0.05, SteamAudioMaterial.Wood);    // hinge at 0, 0, 0
// whenever it moves; the numbers are those of matrix_build
steam_audio_mesh_set_transform(door, door_x, door_y, door_z, 0, door_angle, 0, 1, 1, 1);
```

`matrix_build` stretches after it turns, so a wall that is turned and stretched unevenly comes out skewed, just as your drawing does.

A change is heard a few hundredths of a second later, as a short glide and without a click.

### Materials

| Material | Absorbs low / mid / high | Lets through low / mid / high |
|---|---|---|
| Generic | 0.10 / 0.20 / 0.30 | 0.100 / 0.050 / 0.030 |
| Brick | 0.03 / 0.04 / 0.07 | 0.015 / 0.015 / 0.015 |
| Concrete | 0.05 / 0.07 / 0.08 | 0.015 / 0.002 / 0.001 |
| Ceramic | 0.01 / 0.02 / 0.02 | 0.060 / 0.044 / 0.011 |
| Gravel | 0.60 / 0.70 / 0.80 | 0.031 / 0.012 / 0.008 |
| Carpet | 0.24 / 0.69 / 0.73 | 0.020 / 0.005 / 0.003 |
| Glass | 0.06 / 0.03 / 0.02 | 0.060 / 0.044 / 0.011 |
| Plaster | 0.12 / 0.06 / 0.04 | 0.056 / 0.056 / 0.004 |
| Wood | 0.11 / 0.07 / 0.06 | 0.070 / 0.014 / 0.005 |
| Metal | 0.20 / 0.07 / 0.06 | 0.200 / 0.025 / 0.010 |
| Stone | 0.13 / 0.20 / 0.24 | 0.015 / 0.002 / 0.001 |
| Curtain | 0.50 / 0.72 / 0.65 | 0.700 / 0.400 / 0.200 |

Curtain is our own guess at a heavy curtain; the others are the values of Steam Audio's documentation. These are true to life, so a
real wall blocks nearly everything. In a game a door often should let more through: make your own with
`steam_audio_material_create`.

## 3. Echo

```gml
steam_audio_reflections_start();                       // once
steam_audio_source_set_reverb(source, 1);              // for each source that should echo
```

The room needs walls on all sides (`steam_audio_mesh_create_box`, floor and ceiling too): the echo is worked out from them.
Outdoors nothing comes back, so nothing is heard.

There are two ways to give a source its echo. Don't use both for the same source.

- `steam_audio_source_set_reverb`: the echo of the room **the player** is in. One echo for all sources, so 64 sources cost little more
  than one. The right choice for nearly everything.
- `steam_audio_source_set_reflections(source, SteamAudioReflections.Realtime, 1)`: the echo from where **the source** stands, also
  when that is the next room. Much more work: at most `max_sources` (8) get it, the first ones you asked for.

### Quality against processor time

```gml
var _s = new SteamAudioReflectionSettings();
_s.kind = SteamAudioReflectionType.Parametric;
_s.quality = SteamAudioQuality.Low;
steam_audio_reflections_start(_s);
```

| Kind | What it does | For |
|---|---|---|
| Parametric | A general echo with the length and loudness of the room. Very cheap | phones (the default there) |
| Convolution | Every reflection, with its direction | computers (the default there) |
| Hybrid | The first part as Convolution, the rest as Parametric. In big rooms its end is too quiet | only if you want to try |

`quality` sets rays, bounces, length, detail and how often it runs. You can set each one yourself; see
`SteamAudioReflectionSettings` in [FUNCTIONS.md](FUNCTIONS.md). The simulation has its own thread and stops while nothing moves. It
never holds up the game.

## 4. Baked data

Work the echo out while you make the game, and ship the file. While playing, only a lookup is left.

```gml
// once, in a tool room of your own
probes = steam_audio_probes_create();
steam_audio_probes_add_floor(probes, x1, y1, z1, x2, y2, z2, 2, 1.5, 0, 1, 0);       // every 2 units, 1.5 above the floors
steam_audio_probes_bake(probes, undefined, undefined, function(_error)
{
    if (_error == SteamAudioError.Ok) steam_audio_probes_save(probes, game_save_id + "level1.probes");
});

// in the game
probes = steam_audio_probes_load("level1.probes");
steam_audio_probes_use(probes, true);
steam_audio_reverb_set_mode(SteamAudioReflections.Baked);
```

- Walls still block sounds live; only the echo is fixed. A door that opens later does not change baked echo.
- `steam_audio_probes_add_source_point` also bakes the echo of a source that always stands at the same place.
- Load with the same `steam_audio_set_units` and `steam_audio_set_left_handed` as when you baked.
- A broken or cut file gives `SteamAudioError.DecodeFailed`. Only load files you made yourself.

## 5. Sound that comes round the corner

With occlusion alone, a source behind a wall is nearly silent even when the door beside the wall stands open. Paths fix that: the
sound comes from the doorway, quieter and duller.

```gml
var _b = new SteamAudioBakeSettings();
_b.reverb = false;
_b.pathing = true;
steam_audio_probes_bake(probes, _b, undefined, function(_error) { steam_audio_probes_use(probes, true); });
// later
steam_audio_source_set_pathing(source, true, 1);
```

- Bake with every door **open**. While playing, a closed door shuts its path.
- It needs `steam_audio_reflections_start`, and works with every kind of echo.

## 6. Recording and testing without a sound device

With `settings.offline = true` nothing is played: `steam_audio_render(buffer, 0, frames)` writes the sound into a buffer, with
walls and echo worked out on the way. The self-test of this extension measures its sound like this
(`scripts/scr_sa_autotest`).

## 7. When something is wrong

- `steam_audio_init` returns `SteamAudioError.LibraryMissing`: the library files are not beside the game, or the system
  blocked them. `steam_audio_last_error()` says so in words.
- No difference behind a wall: is occlusion on for that source? `steam_audio_source_get_info(source)` shows `occlusion`
  (1 = in plain sight) and what comes through.
- No echo: is the room closed, and did you set the units? `steam_audio_reverb_get_info()` shows the echo time of the
  room. In pixels without `steam_audio_set_units`, every room is hundreds of meters wide.
- Crackling: `steam_audio_get_stats()` shows `dsp_load` (above 1 is too much) and `underruns`. Use a larger
  `frame_size`, `Parametric`, or fewer sources with their own echo.
