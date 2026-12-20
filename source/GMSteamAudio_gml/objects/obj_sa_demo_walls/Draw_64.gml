draw_set_font(fnt_sa_demo);
var _w = display_get_gui_width();
var _col = materials[material][2];

// the rooms
draw_set_colour(SA_COL_PANEL);
draw_rectangle(30, SA_WALLS_Y1, 1250, SA_WALLS_Y2, false);
draw_set_colour(_col);
var _t = wall_t;
draw_rectangle(30 - _t, SA_WALLS_Y1 - _t, 1250 + _t, SA_WALLS_Y1, false);
draw_rectangle(30 - _t, SA_WALLS_Y2, 1250 + _t, SA_WALLS_Y2 + _t, false);
draw_rectangle(30 - _t, SA_WALLS_Y1, 30, SA_WALLS_Y2, false);
draw_rectangle(1250, SA_WALLS_Y1, 1250 + _t, SA_WALLS_Y2, false);
draw_rectangle(640 - _t / 2, SA_WALLS_Y1, 640 + _t / 2, door_top, false);
draw_rectangle(640 - _t / 2, door_top + door_len, 640 + _t / 2, SA_WALLS_Y2, false);
var _a = door_point(0), _b = door_point(door_len);
draw_set_colour(make_colour_rgb(214, 150, 84));
draw_line_width(_a[0], _a[2], _b[0], _b[2], 8);

// you and the radio; the line between them: thick and bright = you hear it directly
if (!is_undefined(info))
{
    draw_set_colour(merge_colour(make_colour_rgb(200, 60, 60), make_colour_rgb(110, 230, 120), info.occlusion));
    draw_set_alpha(0.55);
    draw_line_width(px, py, rx, ry, 2 + 4 * info.occlusion);
    draw_set_alpha(1);
}
sa_draw_source(rx, ry, true, SA_COL_SOURCE);
sa_draw_listener(px, py, pdir);
sa_big_text(rx, ry + 34, "radio", SA_COL_TEXT, fa_center, 0.6);
sa_big_text(px, py + 34, "you", SA_COL_TEXT, fa_center, 0.6);

// title
sa_big_text(30, 16, "6. Walls and echo", SA_COL_ACCENT, fa_left, 0.8);
sa_big_text(_w / 2 + 30, 22, "Drag yourself or the radio", SA_COL_DIM, fa_center, 0.6);
if (sa_big_button(_w - 170, 8, 150, 48, "Menu")) room_goto(rm_sa_menu);

// what the engine says
if (!is_undefined(info))
{
    var _seen = round(info.occlusion * 100);
    var _pass = $"through the wall: low {string_format(info.transmission_low * 100, 1, 1)}%  high {string_format(info.transmission_high * 100, 1, 1)}%";
    sa_big_text(44, SA_WALLS_Y2 - 34, _seen >= 99 ? "in plain sight" : (_seen <= 1 ? "hidden, " + _pass : $"{_seen}% in sight, " + _pass), SA_COL_TEXT, fa_left, 0.55);
}
if (bake_text != "") sa_big_text(1236, SA_WALLS_Y2 - 34, bake_text, SA_COL_DIM, fa_right, 0.55);

// controls: two rows, big enough for a finger
var _y = 570;
for (var _i = 0; _i < array_length(materials); _i++)
{
    if (sa_big_button(18 + _i * 139, _y, 131, 52, materials[_i][0], _i == material)) set_material(_i);
}
if (sa_big_button(866, _y, 396, 52, door_want ? "Close the door" : "Open the door", door_want)) door_want = 1 - door_want;
if (sa_big_button(866, _y + 60, 190, 52, echo_on ? "Echo on" : "Echo off", echo_on)) set_echo(!echo_on);
if (sa_big_button(1072, _y + 60, 190, 52, paths_on ? "Paths on" : "Paths off", paths_on && paths_ready) && paths_ready)
{
    paths_on = !paths_on;
    steam_audio_source_set_pathing(radio, paths_on, 1);
}
sa_big_text(22, _y + 72, "Walls. The door is wood. Paths: sound comes round through the door.", SA_COL_DIM, fa_left, 0.55);
draw_set_font(-1);
