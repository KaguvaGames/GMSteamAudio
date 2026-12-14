sa_draw_header("1. Binaural (HRTF)", "Drag the orange source around your head. Close your eyes in Binaural mode: front, back, up and down should be audible.");

// room drawing (GUI = room size here)
draw_set_colour(SA_COL_BTN);
for (var _r = 1; _r <= 3; _r++) draw_circle(cx, cy, _r * global.sa_ppm, true);
sa_ui_text(cx + global.sa_ppm + 4, cy - 18, "1 m", SA_COL_DIM);
var _px = cx + lengthdir_x(radius_m * global.sa_ppm, angle);
var _py = cy + lengthdir_y(radius_m * global.sa_ppm, angle);
sa_draw_listener(cx, cy, 90);
var _sz = 1 + height_m * 0.25;  // bigger when above, smaller when below
draw_set_colour(SA_COL_SOURCE);
draw_circle(_px, _py, max(4, 12 * _sz), false);
sa_ui_text(_px, _py + 18, height_m == 0 ? "" : string_format(height_m, 1, 1) + " m " + (height_m > 0 ? "up" : "down"), SA_COL_DIM, fa_center);

// panel
var _y0 = 480;
sa_ui_panel(0, _y0 - 10, 1280, 220);
sa_ui_text(24, _y0, "Spatialize", SA_COL_DIM);
if (sa_ui_button(24, _y0 + 24, 110, 34, "Binaural", mode == SteamAudioSpatialize.Binaural)) mode = SteamAudioSpatialize.Binaural;
if (sa_ui_button(140, _y0 + 24, 110, 34, "Panning", mode == SteamAudioSpatialize.Panning)) mode = SteamAudioSpatialize.Panning;
if (sa_ui_button(256, _y0 + 24, 110, 34, "Off", mode == SteamAudioSpatialize.Off)) mode = SteamAudioSpatialize.Off;
steam_audio_source_set_spatialize(src, mode);

sa_ui_text(24, _y0 + 70, "HRTF interpolation", SA_COL_DIM);
if (sa_ui_button(24, _y0 + 94, 110, 34, "Nearest", interp == SteamAudioHrtfInterpolation.Nearest)) interp = SteamAudioHrtfInterpolation.Nearest;
if (sa_ui_button(140, _y0 + 94, 110, 34, "Bilinear", interp == SteamAudioHrtfInterpolation.Bilinear)) interp = SteamAudioHrtfInterpolation.Bilinear;
steam_audio_source_set_hrtf_interpolation(src, interp);

sa_ui_text(24, _y0 + 140, "Sound", SA_COL_DIM);
for (var _i = 0; _i < array_length(sound_names); _i++)
{
    if (sa_ui_button(24 + _i * 116, _y0 + 164, 110, 30, sound_names[_i], sound_index == _i))
    {
        sound_index = _i;
        steam_audio_source_set_sound(src, global.sa_snd[$ sound_names[_i]]);
        steam_audio_source_play(src);
    }
}

blend = sa_ui_slider(420, _y0, 300, "Spatial blend (0 = plain stereo, 1 = full 3D)", blend, 0, 1);
steam_audio_source_set_spatial_blend(src, blend);
height_m = sa_ui_slider(420, _y0 + 56, 300, "Height (m)", height_m, -2, 2, 1);
speed_deg = sa_ui_slider(420, _y0 + 112, 300, "Orbit speed (deg/s)", speed_deg, 0, 180, 0);
if (sa_ui_button(420, _y0 + 166, 145, 30, orbiting ? "Stop orbit" : "Orbit", orbiting)) orbiting = !orbiting;
if (sa_ui_button(575, _y0 + 166, 145, 30, "Reset")) { angle = 90; height_m = 0; radius_m = 2; }

sa_ui_text(780, _y0, "HRTF: " + sofa_name, SA_COL_TEXT);
if (sa_ui_button(780, _y0 + 24, 200, 34, "Load SOFA file..."))
{
    var _f = get_open_filename("SOFA HRTF|*.sofa", "");
    if (_f != "")
    {
        var _h = sa_check(steam_audio_hrtf_load_sofa(_f, 1, true), "hrtf_load_sofa");
        if (_h > 0)
        {
            if (sofa > 0) steam_audio_hrtf_destroy(sofa);
            sofa = _h;
            sofa_name = filename_name(_f);
            steam_audio_hrtf_set(sofa);
        }
    }
}
if (sa_ui_button(990, _y0 + 24, 160, 34, "Default HRTF", steam_audio_hrtf_get() == 0)) steam_audio_hrtf_set(0);
if (sofa > 0 && sa_ui_button(990, _y0 + 64, 160, 30, "Use " + sofa_name, steam_audio_hrtf_get() == sofa)) steam_audio_hrtf_set(sofa);

if (!is_undefined(info))
{
    sa_ui_text(780, _y0 + 110, $"Direction heard (x right, y up, z ahead):\n  {string_format(info.direction_x, 1, 2)}, {string_format(info.direction_y, 1, 2)}, {string_format(info.direction_z, 1, 2)}", SA_COL_DIM);
    sa_ui_text(780, _y0 + 160, $"Distance {string_format(info.distance / global.sa_ppm, 1, 2)} m", SA_COL_DIM);
}
