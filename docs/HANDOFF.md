# GMSteamAudio: for whoever works on it next

## Where things are

- `source/GMSteamAudio_gml/extensions/GMSteamAudio/source/spec.gmidl`: every function. Change it, then run
  `bash tools/extgen.sh <ssh name of a Mac with ~/tools/extgen>` and `python tools/make_functions.py`. Never edit `code_gen`,
  `GMSteamAudio_API.gml` or `ExtensionCore_api.gml` by hand: `tools/patch_after_extgen.py` puts our three changes back (iOS 15,
  web callbacks of ExtensionCore, the check for a missing library).
- `src/native/GMSteamAudio_native.cpp`: checks arguments, calls the engine. `sa_engine.cpp`: device, mixing, direct sound and
  walls. `sa_echo.cpp`: echo, paths, probes, baking. `sa_scene.cpp`: walls, materials, files.
- `scripts/GMSteamAudio_Helpers`: the two functions written in GML. Ship it with the extension.
- `scripts/scr_sa_scenes`: the bee, the cathedral, the horn and the wood (room `rm_sa_show`, `global.sa_page`). A shader draws each (`shd_sa_*`).
  Places that both the shader and the code need (the mushrooms) come from sums with whole numbers, so that both agree.
- `scripts/scr_sa_film`: `GMSA_SHOW=clip-<name>[-<one picture in N>]` writes a film with its sound: one step of 1/60 second per picture, 800 samples
  rendered offline for it. Names: bee, church, horn, forest, door, steps, rain, tour.
- `scripts/scr_sa_autotest`: the self-test. It renders into a buffer (`settings.offline`) and measures.

## How it works

- The game thread only writes down what it wants (`World`). Each simulation thread has its own Steam Audio scene and simulator and
  brings it up to date before a run. A slow echo run never holds back a moving door, and no call of the game waits.
- `Echo` is everything made by one `steam_audio_reflections_start`. Starting again makes a new one; the echo thread frees
  the old one when the audio thread has let go of it.
- The audio thread takes the lock once a block, copies, and mixes without it.

## What we found out about Steam Audio 4.8.1 (all measured)

- **Transmission.** It counts the surfaces from both ends in turn and takes the square root. A flat sheet lets through T, a box T^1.5.
  Boxes therefore store T^(2/3) (`World::snapshot`), and then let through T.
- **`matrix_build` applies the size after the turn**, along the world axes: turned and stretched unevenly, a mesh is skewed (`matrix_build` in `sa_scene.cpp`).
- **Instances that change the size** give wrong distances to rays. `SceneSide` puts the size into the points and only turns and
  places the instance; a skewed matrix goes into the points as a whole.
- **The parametric echo is as loud in a cupboard as in a hall.** We cast 96 rays for the room's volume and scale the echo by
  1 / sqrt(volume). Against the convolution of the same room it is then within 3.5 dB for hard rooms, and up to 11 dB too quiet for
  soft ones, whose sound is mostly the first reflections.
- **Parametric echo never goes below 0.1 s**, also outdoors. We fade it out between 0.15 and 0.1 s.
- **Bounces cost little, rays cost much.** Too few bounces make the echo of a small hard room far too short (32 bounces: 0.5 s
  instead of 1.4 s). Hence the presets with 128 bounces.
- **Hybrid** joins its two parts badly: the end of a long echo is too quiet (1.2 s instead of 2.8 s in the stone hall).
- `iplProbeBatchLoad` trusts its data. Our file has its own header and checksum.
- Valve's iOS library is for devices only. `tools/mac/ios_sim.sh` marks a copy as made for the simulator, for the test.

## Tests

| What | How |
|---|---|
| Windows | `tools/windows/sa_build.ps1 -Sdk <steamaudio folder>`, then `tools/windows/autotest_windows.ps1` (over SSH `autotest_windows_task.ps1`). Also runs the game without `phonon.dll` |
| Mac | CMake preset `macos-release`, then `tools/mac/autotest_mac.sh` |
| iOS simulator | CMake preset `ios-xcframework-native-release`, target `package_ios_xcframework`, then `tools/mac/ios_sim.sh` |
| Android | `tools/windows/sa_android.ps1`, then `tools/windows/sa_apk.ps1 -Autotest` |
| Linux | CMake preset `linux-clang-x64-release`, run the game with `GMSA_AUTOTEST=1` |

The log ends with `RESULT=PASS` or `RESULT=FAIL`. The save folder then holds the recordings (`autotest_*.wav`) and a picture of every page.

## Not done

- HTML5: Steam Audio has a WebAssembly build; nothing was tried.
- A source that is stopped, paused or destroyed goes silent at once, which can click with a loud low tone. It was like that before.
- Other scene back ends (Embree, GPU) are not used: the built-in one is fast enough for a few thousand triangles.
