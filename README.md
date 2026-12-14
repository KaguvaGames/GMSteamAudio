# GMSteamAudio

3D sound for GameMaker with [Steam Audio](https://github.com/ValveSoftware/steam-audio): sound that seems to come from a
place around the player (HRTF), gets quieter behind walls, and echoes like the room it is in. An extgen extension:
`source/GMSteamAudio_gml/extensions/GMSteamAudio/source/spec.gmidl` lists every function.

Open `source/GMSteamAudio_gml/GMSteamAudio.yyp` for the demo.

## Platforms

| Platform | Tested (2026-12-13, the demo's own test: all five pages) |
|---|---|
| Windows x64 | passes |
| macOS (Apple silicon and Intel in one file) | passes on an M1 |
| Linux x64 | passes on Ubuntu 24.04 |
| iOS | passes on an iPhone 13 |
| Android (arm64, armv7, x86_64) | passes on an Android 15 emulator. No real phone yet |
| HTML5 | no |

The test checks that sounds load, play, seek and end, that Steam Audio hears them on the correct side, and that the sound never breaks up. **No
person has judged how it sounds yet.** A guide is still to be written.

The test runs by itself when the environment variable `GMSA_AUTOTEST` is set: `tools/mac/autotest_mac.sh` on a Mac,
`tools/windows/sa_apk.ps1 -Autotest` for an APK.

## Build the libraries

They are in the repository. To build them again, download `steamaudio_4.8.1.zip` from
[Steam Audio's releases](https://github.com/ValveSoftware/steam-audio/releases), unzip it, set `STEAMAUDIO_SDK_ROOT` to its
`steamaudio` folder and use the CMake presets in `extensions/GMSteamAudio/source` (`win-x64-release`, `macos-release`,
`linux-clang-x64-release`). Android: `tools/windows/sa_android.ps1`.

## Licence

GMSteamAudio: free to use, also in games you sell. Your game's credits must say "Uses GMSteamAudio by Kaguva Games". See [LICENSE](LICENSE).
Steam Audio: Apache License 2.0, Copyright 2017-2023 Valve Corporation.
