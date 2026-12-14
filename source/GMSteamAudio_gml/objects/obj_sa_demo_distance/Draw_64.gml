sa_draw_header("2. Distance & air absorption", "Drag the source anywhere in the field. Air absorption removes highs first: listen to the noise get duller far away.");

// distance rings every 5 m
draw_set_colour(SA_COL_BTN);
for (var _m = 5; _m <= 60; _m += 5)
{
    draw_circle(lx, ly, _m * global.sa_ppm, true);
    sa_ui_text(lx + _m * global.sa_ppm + 3, ly - 16, string(_m) + " m", SA_COL_DIM);
}
if (model == SteamAudioDistanceModel.Linear)
{
    draw_set_colour(SA_COL_ACCENT);
    draw_circle(lx, ly, min_m * global.sa_ppm, true);
    draw_circle(lx, ly, max_m * global.sa_ppm, true);
}
sa_draw_listener(lx, ly, 0);
sa_draw_source(sx, sy, true);

// panel
var _y0 = 480;
sa_ui_panel(0, _y0 - 10, 1280, 220);
sa_ui_text(24, _y0, "Distance model", SA_COL_DIM);
var _names = ["None", "Default", "Inverse", "Linear"];
for (var _i = 0; _i < 4; _i++) if (sa_ui_button(24 + _i * 96, _y0 + 24, 90, 34, _names[_i], model == _i)) model = _i;
min_m = sa_ui_slider(24, _y0 + 70, 370, "Min distance (m): Inverse / Linear", min_m, 0.1, 20, 1);
max_m = sa_ui_slider(24, _y0 + 126, 370, "Max distance (m): Linear", max_m, min_m + 1, 60, 1);

sa_ui_text(440, _y0, "Air absorption", SA_COL_DIM);
if (sa_ui_button(440, _y0 + 24, 90, 34, "On", air)) air = true;
if (sa_ui_button(536, _y0 + 24, 90, 34, "Off", !air)) air = false;
if (sa_ui_button(440, _y0 + 70, 186, 34, air_custom ? "Coefficients: strong" : "Coefficients: default", air_custom)) air_custom = !air_custom;
sa_ui_text(440, _y0 + 116, "Sound", SA_COL_DIM);
for (var _i = 0; _i < array_length(sound_names); _i++)
{
    if (sa_ui_button(440 + _i * 64, _y0 + 140, 60, 30, sound_names[_i], sound_index == _i))
    {
        sound_index = _i;
        steam_audio_source_set_sound(src, global.sa_snd[$ sound_names[_i]]);
        steam_audio_source_play(src);
    }
}

if (!is_undefined(info))
{
    sa_ui_text(700, _y0, $"Distance: {string_format(info.distance / global.sa_ppm, 1, 1)} m", SA_COL_TEXT);
    sa_ui_meter(700, _y0 + 28, 520, "Distance attenuation", info.distance_attenuation);
    sa_ui_meter(700, _y0 + 70, 520, "Air absorption, low band (< 800 Hz)", info.air_absorption_low, make_colour_rgb(120, 200, 120));
    sa_ui_meter(700, _y0 + 112, 520, "Air absorption, mid band (800 Hz - 8 kHz)", info.air_absorption_mid, make_colour_rgb(220, 200, 90));
    sa_ui_meter(700, _y0 + 154, 520, "Air absorption, high band (> 8 kHz)", info.air_absorption_high, make_colour_rgb(230, 110, 90));
}
