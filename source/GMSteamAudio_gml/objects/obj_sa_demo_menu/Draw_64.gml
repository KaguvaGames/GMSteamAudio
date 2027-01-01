var _w = display_get_gui_width();
sa_ui_text(_w / 2, 22, "GMSteamAudio", SA_COL_ACCENT, fa_center);
sa_ui_text(_w / 2, 46, global.sa_ok ? steam_audio_get_version() : "Steam Audio is not running: see the message below", SA_COL_DIM, fa_center);
sa_ui_text(_w / 2, 70, "Use headphones: binaural audio only works with one ear per channel.", SA_COL_TEXT, fa_center);

var _y = 104;
for (var _i = 0; _i < array_length(pages); _i++)
{
    var _p = pages[_i];
    if (sa_ui_button(_w / 2 - 330, _y, 280, 42, _p[0]) && global.sa_ok) open(_p[1]);
    draw_set_colour(SA_COL_DIM);
    draw_text_ext(_w / 2 - 30, _y + (string_width(_p[2]) > 600 ? 0 : 11), _p[2], 20, 600);
    _y += 49;
}
sa_ui_text(_w / 2, _y + 8, "ESC quits.  Steam Audio (c) Valve Corporation, Apache-2.0. This extension is not made or endorsed by Valve.", SA_COL_DIM, fa_center);
