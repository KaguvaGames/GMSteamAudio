// GMSteamAudio demo: small immediate-mode UI (Draw GUI only) and world helpers.
// The demos are top-down: room x -> world x, room y -> world z, height -> world y. That frame is right-handed (a
// listener looking "up the screen" faces (0, 0, -1) with up (0, 1, 0) and its right is +x), so the demos call
// steam_audio_set_left_handed(false). A GameMaker 3D game (matrix_build_lookat, left-handed) keeps the default (true)
// and passes its camera's forward / up vectors to the listener.

#macro SA_COL_BG       make_colour_rgb(24, 26, 32)
#macro SA_COL_PANEL    make_colour_rgb(36, 40, 50)
#macro SA_COL_BTN      make_colour_rgb(52, 58, 72)
#macro SA_COL_BTN_HOT  make_colour_rgb(70, 80, 100)
#macro SA_COL_ACCENT   make_colour_rgb(255, 170, 60)
#macro SA_COL_TEXT     make_colour_rgb(230, 232, 238)
#macro SA_COL_DIM      make_colour_rgb(140, 146, 160)
#macro SA_COL_LISTENER make_colour_rgb(90, 200, 255)
#macro SA_COL_SOURCE   make_colour_rgb(255, 120, 90)

/// Pixels per meter of the current demo (also tells the engine: 1 room pixel = 1/ppm meters)
function sa_demo_set_scale(_pixels_per_meter)
{
    global.sa_ppm = _pixels_per_meter;
    steam_audio_set_units(1 / _pixels_per_meter);
    steam_audio_set_left_handed(false);
}

/// Points the listener at `_dir` (GameMaker degrees: 0 = right, 90 = up the screen) from room position (x, y)
function sa_demo_listener(_x, _y, _dir)
{
    steam_audio_listener_set_position(_x, 0, _y);
    steam_audio_listener_set_orientation(lengthdir_x(1, _dir), 0, lengthdir_y(1, _dir), 0, 1, 0);
}

/// Places a source at room position (x, y), `_height` meters above the floor, optionally facing `_dir` (degrees)
function sa_demo_source_at(_source, _x, _y, _height = 0, _dir = undefined)
{
    steam_audio_source_set_position(_source, _x, _height * global.sa_ppm, _y);
    if (!is_undefined(_dir)) steam_audio_source_set_orientation(_source, lengthdir_x(1, _dir), 0, lengthdir_y(1, _dir), 0, 1, 0);
}

function sa_ui_text(_x, _y, _text, _col = SA_COL_TEXT, _halign = fa_left)
{
    draw_set_halign(_halign);
    draw_set_valign(fa_top);
    draw_set_colour(_col);
    draw_text(_x, _y, _text);
    draw_set_halign(fa_left);
}

function sa_ui_panel(_x, _y, _w, _h)
{
    draw_set_colour(SA_COL_PANEL);
    draw_set_alpha(0.92);
    draw_rectangle(_x, _y, _x + _w, _y + _h, false);
    draw_set_alpha(1);
}

/// A button; returns true on the frame it is clicked. `_on` draws it highlighted (a selected option).
function sa_ui_button(_x, _y, _w, _h, _label, _on = false)
{
    var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
    var _hot = point_in_rectangle(_mx, _my, _x, _y, _x + _w, _y + _h);
    draw_set_colour(_on ? SA_COL_ACCENT : (_hot ? SA_COL_BTN_HOT : SA_COL_BTN));
    draw_roundrect_ext(_x, _y, _x + _w, _y + _h, 8, 8, false);
    sa_ui_text(_x + _w / 2, _y + (_h - string_height("A")) / 2, _label, _on ? c_black : SA_COL_TEXT, fa_center);
    return _hot && mouse_check_button_pressed(mb_left);
}

/// A horizontal slider; returns the (possibly changed) value. `_fmt`: decimals shown.
function sa_ui_slider(_x, _y, _w, _label, _value, _min, _max, _fmt = 2)
{
    static __drag = "";
    var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
    var _key = _label + "@" + string(_x) + "," + string(_y);
    var _ty = _y + 26;
    if (mouse_check_button_pressed(mb_left) && point_in_rectangle(_mx, _my, _x - 6, _ty - 10, _x + _w + 6, _ty + 10)) __drag = _key;
    if (!mouse_check_button(mb_left) && __drag == _key) __drag = "";
    if (__drag == _key) _value = lerp(_min, _max, clamp((_mx - _x) / _w, 0, 1));

    sa_ui_text(_x, _y, _label + ": " + string_format(_value, 1, _fmt), SA_COL_TEXT);
    draw_set_colour(SA_COL_BTN);
    draw_rectangle(_x, _ty - 3, _x + _w, _ty + 3, false);
    var _k = _x + _w * clamp((_value - _min) / (_max - _min), 0, 1);
    draw_set_colour(SA_COL_ACCENT);
    draw_rectangle(_x, _ty - 3, _k, _ty + 3, false);
    draw_circle(_k, _ty, 8, false);
    return _value;
}

/// A meter bar (0..1) with a label
function sa_ui_meter(_x, _y, _w, _label, _value, _col = SA_COL_ACCENT)
{
    sa_ui_text(_x, _y, _label + ": " + string_format(_value, 1, 3), SA_COL_DIM);
    draw_set_colour(SA_COL_BTN);
    draw_rectangle(_x, _y + 22, _x + _w, _y + 30, false);
    draw_set_colour(_col);
    draw_rectangle(_x, _y + 22, _x + _w * clamp(_value, 0, 1), _y + 30, false);
}

/// True when the mouse is inside the GUI rectangle (so world clicks can ignore the panels)
function sa_ui_mouse_in(_x1, _y1, _x2, _y2)
{
    return point_in_rectangle(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0), _x1, _y1, _x2, _y2);
}

/// Listener glyph: a head with a nose pointing at `_dir`, and its two ears
function sa_draw_listener(_x, _y, _dir)
{
    draw_set_colour(SA_COL_LISTENER);
    draw_circle(_x, _y, 16, false);
    draw_triangle(_x + lengthdir_x(28, _dir), _y + lengthdir_y(28, _dir),
                  _x + lengthdir_x(14, _dir + 40), _y + lengthdir_y(14, _dir + 40),
                  _x + lengthdir_x(14, _dir - 40), _y + lengthdir_y(14, _dir - 40), false);
    draw_set_colour(c_white);
    draw_circle(_x + lengthdir_x(16, _dir + 90), _y + lengthdir_y(16, _dir + 90), 4, false);
    draw_circle(_x + lengthdir_x(16, _dir - 90), _y + lengthdir_y(16, _dir - 90), 4, false);
}

/// Source glyph, pulsing while it plays
function sa_draw_source(_x, _y, _playing, _col = SA_COL_SOURCE, _label = "")
{
    var _p = _playing ? 3 * sin(current_time / 90) : 0;
    draw_set_colour(_col);
    draw_circle(_x, _y, 12 + _p, false);
    if (_playing)
    {
        draw_set_alpha(0.35);
        draw_circle(_x, _y, 18 + (current_time / 12) mod 30, true);
        draw_set_alpha(1);
    }
    if (_label != "") sa_ui_text(_x, _y + 20, _label, SA_COL_DIM, fa_center);
}

/// Title and help line, common to every demo page
function sa_draw_header(_title, _help)
{
    sa_ui_text(24, 14, _title, SA_COL_ACCENT);
    sa_ui_text(24, 38, _help, SA_COL_DIM);
    if (os_type == os_ios || os_type == os_android)   // no ESC key there: a button
    {
        var _bx = display_get_gui_width() - 190;
        draw_set_alpha(0.25);
        draw_roundrect(_bx, 4, _bx + 182, 50, false);
        draw_set_alpha(1);
        sa_ui_text(_bx + 91, 14, "Back to menu", SA_COL_DIM, fa_center);
        if (mouse_check_button_pressed(mb_left) && point_in_rectangle(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0), _bx, 0, _bx + 190, 54)) room_goto(rm_sa_menu);
    }
    else sa_ui_text(display_get_gui_width() - 24, 14, "ESC: back to the menu", SA_COL_DIM, fa_right);
}

/// Logs a failed GMSteamAudio call (negative result) and shows it in the footer; returns the result
function sa_check(_result, _what)
{
    if (is_numeric(_result) && _result < 0)
    {
        global.sa_last_message = _what + " failed (" + string(_result) + "): " + steam_audio_last_error();
        show_debug_message("[GMSteamAudio demo] " + global.sa_last_message);
    }
    return _result;
}

// ---- big text and buttons, easy to read and press on a phone (set the font fnt_sa_demo first)

function sa_big_text(_x, _y, _text, _col = SA_COL_TEXT, _halign = fa_left, _scale = 0.6)
{
    draw_set_halign(_halign);
    draw_set_valign(fa_top);
    draw_set_colour(_col);
    draw_text_transformed(_x, _y, _text, _scale, _scale, 0);
    draw_set_halign(fa_left);
}

/// Returns true on the frame it is pressed. `_on` draws it highlighted
function sa_big_button(_x, _y, _w, _h, _label, _on = false)
{
    var _hot = sa_ui_mouse_in(_x, _y, _x + _w, _y + _h);
    draw_set_colour(_on ? SA_COL_ACCENT : (_hot ? SA_COL_BTN_HOT : SA_COL_BTN));
    draw_roundrect_ext(_x, _y, _x + _w, _y + _h, 10, 10, false);
    var _s = min(0.65, (_w - 12) / max(1, string_width(_label)));
    sa_big_text(_x + _w / 2, _y + (_h - string_height("A") * _s) / 2, _label, _on ? c_black : SA_COL_TEXT, fa_center, _s);
    return _hot && mouse_check_button_pressed(mb_left);
}
