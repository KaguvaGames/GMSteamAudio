/// Two rooms, a door and walls of any material. Drag yourself or the radio; open the door; change the walls.
#macro SA_WALLS_PPM 56      // 56 px = 1 m: each room is about 10.5 x 8.5 m
#macro SA_WALLS_Y1 76
#macro SA_WALLS_Y2 548

sa_demo_set_scale(SA_WALLS_PPM);
steam_audio_scene_clear();

px = 250; py = 420; pdir = 0;        // you, in the left room
rx = 1000; ry = 190;                 // the radio, in the right room
drag = 0;                            // 1 = you, 2 = the radio
door_top = 330; door_len = 112;      // the doorway: 2 m wide
door_open = 0;                       // 0 = closed, 1 = open (the leaf takes about half a second)
door_want = 0;

materials = [
    ["Stone",    SteamAudioMaterial.Stone,   make_colour_rgb(150, 150, 160)],
    ["Concrete", SteamAudioMaterial.Concrete, make_colour_rgb(120, 124, 130)],
    ["Wood",     SteamAudioMaterial.Wood,    make_colour_rgb(176, 118, 66)],
    ["Glass",    SteamAudioMaterial.Glass,   make_colour_rgb(120, 205, 225)],
    ["Metal",    SteamAudioMaterial.Metal,   make_colour_rgb(176, 190, 210)],
    ["Curtain",  SteamAudioMaterial.Curtain, make_colour_rgb(190, 70, 90)],
];
material = 2;
echo_on = true;
paths_on = true;
paths_ready = false;
bake_text = "";

// The rooms: floor and ceiling 1.5 m below and above the ears, walls 20 cm thick
var _h = 1.5 * SA_WALLS_PPM, _t = 0.2 * SA_WALLS_PPM;
wall_t = _t;
var _x1 = 30, _x2 = 1250, _xm = 640;
var _m = materials[material][1];
walls = [
    steam_audio_mesh_create_box(_x1 - _t, -_h - _t, SA_WALLS_Y1 - _t, _x2 + _t, -_h, SA_WALLS_Y2 + _t, _m),
    steam_audio_mesh_create_box(_x1 - _t, _h, SA_WALLS_Y1 - _t, _x2 + _t, _h + _t, SA_WALLS_Y2 + _t, _m),
    steam_audio_mesh_create_box(_x1 - _t, -_h, SA_WALLS_Y1 - _t, _x1, _h, SA_WALLS_Y2 + _t, _m),
    steam_audio_mesh_create_box(_x2, -_h, SA_WALLS_Y1 - _t, _x2 + _t, _h, SA_WALLS_Y2 + _t, _m),
    steam_audio_mesh_create_box(_x1, -_h, SA_WALLS_Y1 - _t, _x2, _h, SA_WALLS_Y1, _m),
    steam_audio_mesh_create_box(_x1, -_h, SA_WALLS_Y2, _x2, _h, SA_WALLS_Y2 + _t, _m),
    // the wall in the middle, in two parts, with the doorway in between
    steam_audio_mesh_create_box(_xm - _t / 2, -_h, SA_WALLS_Y1, _xm + _t / 2, _h, door_top, _m),
    steam_audio_mesh_create_box(_xm - _t / 2, -_h, door_top + door_len, _xm + _t / 2, _h, SA_WALLS_Y2, _m),
];
for (var _i = 0; _i < array_length(walls); _i++) sa_check(walls[_i], "mesh_create_box");

// The door: its hinge is at 0, 0, 0, so set_transform can turn it around the hinge
door = sa_check(steam_audio_mesh_create_box(-3, -_h, 0, 3, _h, door_len, SteamAudioMaterial.Wood), "mesh_create_box");

/// Where a point of the closed door is now (the same matrix that set_transform uses)
door_point = function(_along)
{
    return matrix_transform_vertex(matrix_build(640, 0, door_top, 0, door_open * 85, 0, 1, 1, 1), 0, 0, _along);
};
place_door = function()
{
    steam_audio_mesh_set_transform(door, 640, 0, door_top, 0, door_open * 85, 0, 1, 1, 1);
};
place_door();

set_material = function(_index)
{
    material = _index;
    for (var _i = 0; _i < array_length(walls); _i++) steam_audio_mesh_set_material(walls[_i], materials[_index][1]);
};

radio = sa_check(steam_audio_source_create(global.sa_snd.music), "source_create");
steam_audio_source_set_loop(radio, true);
sa_demo_source_at(radio, rx, ry);
sa_demo_listener(px, py, pdir);
steam_audio_source_set_occlusion(radio, SteamAudioOcclusion.Volumetric, 0.4 * SA_WALLS_PPM, 32);
steam_audio_source_set_transmission(radio, SteamAudioTransmission.Full, 8);
steam_audio_source_play(radio);

/// Echo: the reverb of the room you are in, and the radio's own echo
set_echo = function(_on)
{
    echo_on = _on;
    steam_audio_source_set_reflections(radio, _on ? SteamAudioReflections.Realtime : SteamAudioReflections.Off, 1);
    steam_audio_reflections_set_volume(1);
};
sa_check(steam_audio_reflections_start(), "reflections_start");
steam_audio_reverb_set_mode(SteamAudioReflections.Off);    // the radio's own echo is enough here
set_echo(true);

// Paths around corners need probes: places spread over both rooms, baked once with the door open.
// A game bakes them while it is made and ships the file (steam_audio_probes_save / _load)
probes = steam_audio_probes_create();
var _count = steam_audio_probes_add_floor(probes, _x1, -_h - 4, SA_WALLS_Y1, _x2, _h + 4, SA_WALLS_Y2, 1.5 * SA_WALLS_PPM, _h, 0, 1, 0);
sa_check(_count, "probes_add_floor");
steam_audio_mesh_set_enabled(door, false);
var _bake = new SteamAudioBakeSettings();
_bake.reverb = false;
_bake.pathing = true;
bake_text = "preparing the paths...";
var _me = id;
sa_check(steam_audio_probes_bake(probes, _bake, undefined, method({ page: _me, set: probes }, function(_result)
{
    if (!instance_exists(page)) return;
    if (_result == SteamAudioError.Ok && steam_audio_probes_use(set, true) == SteamAudioError.Ok)
    {
        page.paths_ready = true;
        page.bake_text = "";
        steam_audio_source_set_pathing(page.radio, page.paths_on, 1);
    }
    else page.bake_text = "the paths could not be prepared";
})), "probes_bake");
steam_audio_mesh_set_enabled(door, true);       // the bake works on its own copy of the walls
info = undefined;
autotest_t = 0;
