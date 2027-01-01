window_set_caption("GMSteamAudio demo");
pages = [
    ["The bee",                  "bee",             "A bee flies round your head."],
    ["The cathedral",            "church",          "A bell, and the echo of stone."],
    ["The horn",                 "horn",            "A gramophone that turns."],
    ["The singing wood",         "forest",          "64 sounds at once."],
    ["The house",                rm_sa_house,       "A fox walks through a house: doors, corners, stone and carpet. Tap where it should go, and listen."],
    ["Binaural (HRTF)",          rm_sa_hrtf,        "A source orbits your head. Compare Binaural, Panning and Off; move it up and down; load a SOFA HRTF."],
    ["Distance & air absorption", rm_sa_distance,    "Drag a source away. Distance models (Default, Inverse, Linear) and air absorption per frequency band."],
    ["Directivity",              rm_sa_directivity, "A speaker that sounds louder in front: dipole weight / power, drawn as a polar pattern."],
    ["3D scene",                 rm_sa_scene,       "Walk with WASD among looping emitters; click for one-shots (play_at) with end callbacks."],
    ["Sounds & playback",        rm_sa_sounds,      "Load WAV/OGG/MP3/FLAC (sync, async, from a buffer), pitch, seek, loop, pause; output devices."],
    ["Walls and echo",           rm_sa_walls,       "Two rooms and a door: pick what the walls are made of, open the door, hear the echo and the way round."],
];

/// Opens a page: a room, or the name of a scene that rm_sa_show shows
open = function(_page)
{
    if (is_string(_page)) { global.sa_page = _page; _page = rm_sa_show; }
    room_goto(_page);
};
