sa_draw_header("4. 3D scene", "WASD to walk, mouse to look. Left click: chime, right click: beep (steam_audio_play_at). P pauses all audio.");

draw_set_colour(SA_COL_BTN);
for (var _gx = 0; _gx <= 1280; _gx += global.sa_ppm) draw_line(_gx, 70, _gx, 600);
for (var _gy = 70; _gy <= 600; _gy += global.sa_ppm) draw_line(0, _gy, 1280, _gy);

for (var _i = 0; _i < array_length(emitters); _i++)
{
    var _e = emitters[_i];
    sa_draw_source(_e.x, _e.y, _e.on && !paused, _e.on ? _e.col : SA_COL_DIM, _e.label);
}
for (var _i = 0; _i < array_length(rings); _i++)
{
    var _r = rings[_i];
    draw_set_colour(c_white);
    draw_set_alpha(max(0.15, 1 - _r.t / 1.6));
    draw_circle(_r.x, _r.y, 8 + _r.t * 60, true);
    draw_set_alpha(1);
}
sa_draw_listener(px, py, pdir);

var _y0 = 620;
sa_ui_panel(0, _y0 - 10, 1280, 80);
for (var _i = 0; _i < array_length(emitters); _i++)
{
    var _e = emitters[_i];
    if (sa_ui_button(24 + _i * 150, _y0, 140, 34, (_e.on ? "Stop " : "Play ") + _e.label, _e.on))
    {
        _e.on = !_e.on;
        if (_e.on) steam_audio_source_play(_e.src); else steam_audio_source_pause(_e.src);
    }
}
master = sa_ui_slider(500, _y0 - 4, 260, "Master volume", master, 0, 1.5);
steam_audio_set_master_volume(master);
if (sa_ui_button(790, _y0, 120, 34, paused ? "Resume" : "Pause all", paused)) { paused = !paused; steam_audio_set_paused(paused); }
sa_ui_text(930, _y0 - 2, $"One-shots playing: {array_length(rings)}" + "\n" + $"Ended (callbacks): {ended_count}", SA_COL_DIM);
