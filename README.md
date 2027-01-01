# GMSteamAudio

3D sound for GameMaker with [Steam Audio](https://github.com/ValveSoftware/steam-audio):

- **Place.** A sound seems to come from where it is (HRTF for headphones), fades with distance and air, and is louder where
  its source points.
- **Walls and doors.** Walls from boxes, your own triangles or a vertex buffer. They hide a sound and let some of it
  through: stone nearly nothing, a curtain a lot. 12 materials, or your own. Doors can move.
- **Echo.** A stone hall rings, a room full of curtains does not. Worked out while you play, or made in advance and loaded as a
  file. A cheap kind for phones and a detailed one for computers.
- **The way round.** A sound in the next room comes from the open doorway.

The walls and the echo are worked out on their own threads; the game never waits for them.

![The demo's house: a fox hears music through a door, a fountain on tiles and a cat in a hall of stone](docs/pictures/house.jpg)

Start with the [guide](docs/GUIDE.md); [docs/FUNCTIONS.md](docs/FUNCTIONS.md) lists every function. Open
`source/GMSteamAudio_gml/GMSteamAudio.yyp` for the demo. Its page "The house" lets a fox walk through
a whole house with music behind a door, a fountain, a cat in a hall of stone and rain at the window: tap where it should go, and listen with
headphones. The rings on the floor show the way of the sound, drawn much slower than sound travels; what you hear is Steam Audio's work. The house was tried on
macOS and Windows (2026-12-28) and on Linux (2027-01-01), not yet on phones.
"Walls and echo" has two rooms, a door and a choice of walls.

Four small scenes show one thing each: a bee flies round your head (HRTF), a bell rings in a cathedral (echo), a gramophone turns on a stage
(directivity), and a fox walks through a wood with 64 sounds at once. Play them with the mouse or a finger. Their sounds come from
`tools/make_scene_sounds.py` and `tools/make_house_sounds.py`. The circles of sound are drawn much slower than sound travels.

To use it in your game, copy the extensions `GMSteamAudio` and `ExtensionCore` and the scripts `GMSteamAudio_API`,
`GMSteamAudio_Helpers` and `ExtensionCore_api`.

## When to use it

**A good choice for:**

- 3D games where walls and doors block sound and each room has its own echo.
- Horror and stealth games, where players listen for where a sound comes from, best with headphones.
- Sound that comes round a corner through the open door instead of through the wall.

**Better with something else:**

- Sounds that only get quieter with distance and move left or right: GameMaker's audio emitters do that with no extension.
- Web games: it doesn't run in HTML5, but GameMaker's own audio emitters do.
- Cheap phones: the best echo took 66% of a processor core on a Pixel 9, so use the simple echo or only the walls.

## Platforms

| Platform | The demo's own test, 2026-12-19 to 23 |
|---|---|
| Windows x64 | 240 checks pass, also together with GMRender3D and GMJolt in one project. Without `phonon.dll` the game starts and gets a clear error |
| macOS (Apple silicon and Intel in one file) | 240 pass on an M1. No Intel Mac |
| Linux x64 | 240 pass on Ubuntu 24.04 |
| iOS 15 and newer | 240 pass on a real iPhone 13 (2026-12-23) and on the simulator (arm64, Steam Audio's library re-marked for it) |
| Android (arm64, armv7, x86_64) | 240 pass on a real Pixel 9 (Android 17, 2026-12-23) and on the emulator (arm64, Android 15). The armv7 and x86_64 libraries are built, not run |
| HTML5 | no |

The four small scenes (2027-01-01) ran on Windows, macOS and Linux; there the 240 checks passed again with them in the demo. They have not run on phones yet.

The test measures the sound itself: what a wall takes away in low, middle and high tones, that an open door gives it back, how long
rooms echo, and that nothing clicks while things move. It also tries wrong calls, broken files and cleaning up.

**Listened to:** a person used the demo for about 4 minutes on the Pixel 9 with Bluetooth headphones (2026-12-23): "clean", no complaints.
No one has judged the direction, the door or the echo one by one yet, and no one has listened on an iPhone. The recordings of the test (`autotest_*.wav` in the save folder) are made for that.
Bluetooth headphones add 150-300 ms of delay of their own: the sound follows a moving source a moment late. Turn off their own spatial audio, or the sound gets placed twice.

## Processor time

How much of one processor core it takes while the player walks, in a room with 60 boxes. Nearly all of the echo's part is on its own thread.
100% is one whole core.

| | 1 source | 16 sources | 64 sources |
|---|---|---|---|
| **Windows PC (older, Intel HD 630)**: walls only | 0.3% | 5% | 20% |
| walls + `Parametric`, `Low`, the room's echo | 16% | 21% | 36% |
| walls + `Parametric`, `Low`, own echo of each (8 at most) | 16% | 67% | 78% |
| walls + `Convolution`, `Medium`, the room's echo | 68% | 74% | 91% |
| **Mac mini M1**: walls only | 0.2% | 2% | 9% |
| walls + `Parametric`, `Low`, the room's echo | 6% | 9% | 15% |
| walls + `Parametric`, `Low`, own echo of each (8 at most) | 7% | 24% | 31% |
| walls + `Convolution`, `Medium`, the room's echo | 28% | 30% | 37% |
| **Pixel 9 (real phone)**: walls only | 0.9% | 4% | 16% |
| walls + `Parametric`, `Low`, the room's echo | 19% | 30% | 44% |
| walls + `Parametric`, `Low`, own echo of each (8 at most) | 18% | 51% | 63% |
| walls + `Convolution`, `Medium`, the room's echo | 66% | 72% | 88% |
| **iPhone 13 (real phone)**: walls only | 0.3% | 2% | 9% |
| walls + `Parametric`, `Low`, the room's echo | 7% | 9% | 17% |
| walls + `Parametric`, `Low`, own echo of each (8 at most) | 7% | 26% | 33% |
| walls + `Convolution`, `Medium`, the room's echo | 31% | 33% | 40% |
| **Android emulator on the same M1**: walls only | 0.8% | 4% | 15% |
| walls + `Parametric`, `Low`, the room's echo | 8% | 11% | 23% |
| walls + `Parametric`, `Low`, own echo of each (8 at most) | 9% | 31% | 40% |
| walls + `Convolution`, `Medium`, the room's echo | 34% | 39% | 50% |

The emulator runs on the Mac's own processor and needs about half of what the Pixel 9 does. A cheaper phone will need more than the Pixel: keep `Parametric` there.

When nothing moves, the echo is not worked out again and its part falls to nearly nothing. Baked echo does not need it at all.

Run it yourself: set the environment variable `GMSA_AUTOTEST` and start the demo (`tools/windows/autotest_windows.ps1`,
`tools/mac/autotest_mac.sh`, `tools/mac/ios_sim.sh`, `tools/windows/sa_apk.ps1 -Autotest`). [docs/HANDOFF.md](docs/HANDOFF.md)
explains the code and what we learned about Steam Audio.

## Good to know

- The cheap echo (`Parametric`) is close to the detailed one in hard rooms, but up to 11 dB quieter in small soft ones.
- `Hybrid` ends a long echo too early. We don't recommend it.
- Two walls one behind the other let through a little more than they should.

## Build the libraries

They are in the repository. To build them again, download `steamaudio_4.8.1.zip` from
[Steam Audio's releases](https://github.com/ValveSoftware/steam-audio/releases), unzip it, set `STEAMAUDIO_SDK_ROOT` to its
`steamaudio` folder and use the CMake presets in `extensions/GMSteamAudio/source` (`win-x64-release`, `macos-release`,
`linux-clang-x64-release`, `ios-xcframework-native-release`). Windows also has `tools/windows/sa_build.ps1`, Android
`tools/windows/sa_android.ps1`.

## Support

GMSteamAudio is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licence

GMSteamAudio: free to use, also in games you sell. Your game's credits must say "Uses GMSteamAudio by Kaguva". See [LICENSE](LICENSE).
Steam Audio: Apache License 2.0, Copyright 2017-2023 Valve Corporation. The other parts: [LICENSE-THIRD-PARTY.txt](LICENSE-THIRD-PARTY.txt).
