var _w = display_get_gui_width(), _h = display_get_gui_height();
if (pixels == 0) pixels = sa_best_width([480, 640, 800, 960, 1280], function(_p) { return house.draw_canvas(_p); });
house.draw(0, 0, _w, _h, pixels);
draw_set_font(fnt_sa_demo);

if (!is_undefined(film))
{
    if (!began) exit;
    sa_big_text(26, 18, film.text, c_white, fa_left, 1);
    sa_big_text(28, 62, film.more, make_colour_rgb(200, 210, 230), fa_left, 0.62);
}
else
{
    sa_big_text(26, 16, "The house", c_white, fa_left, 0.9);
    sa_big_text(28, 56, "Tap where the fox should go, the door, or the cat. Use headphones", make_colour_rgb(200, 210, 230), fa_left, 0.55);
    if (sa_big_button(_w - 160, 10, 146, 46, "Menu")) room_goto(rm_sa_menu);
    if (sa_big_button(_w - 160, 64, 146, 46, pixels < 1280 ? "Sharper" : "Faster")) pixels = pixels < 960 ? 960 : (pixels < 1280 ? 1280 : 640);
}

// how each sound reaches the fox
var _names = ["Music", "Fountain", "Cat", "Rain"], _cols = [make_colour_rgb(255, 176, 60), make_colour_rgb(70, 180, 255), make_colour_rgb(255, 110, 175), make_colour_rgb(170, 190, 220)];
var _says = ["straight to the ears", "round the corner", "through the door", "too far", "through the glass"];
var _y = _h - (is_undefined(film) ? 92 : 62);
draw_set_colour(c_black);
draw_set_alpha(0.55);
draw_roundrect_ext(20, _y - 8, _w - 20, _y + 48, 14, 14, false);
for (var _i = 0; _i < 4; _i++)
{
    var _x = 44 + _i * 305, _how = house.how(_i);
    draw_set_alpha(_how == 3 ? 0.35 : 1);
    draw_set_colour(_cols[_i]);
    draw_circle(_x, _y + 20, 5 + 8 * house.strength(_i), false);
    sa_big_text(_x + 22, _y - 4, _names[_i], _cols[_i], fa_left, 0.55);
    sa_big_text(_x + 22, _y + 18, _says[_how], SA_COL_TEXT, fa_left, 0.5);
}
draw_set_alpha(1);
draw_set_font(-1);
if (!is_undefined(film)) film.keep();
if (global.sa_autotest && autotest_t == 120)
{
    // how long the graphics card needs: reading a point makes it finish
    for (var _p = 640; _p <= 1280; _p += 320)
    {
        house.draw(0, 0, _w, _h, _p);
        surface_getpixel(house.canvas, 5, 5);
        var _t0 = get_timer();
        repeat (10) house.draw(0, 0, _w, _h, _p);
        surface_getpixel(house.canvas, 5, 5);
        if (_p == 640) global.sa_autotest_log($"house: drawn {pixels} wide here");
        global.sa_autotest_log($"house: {(get_timer() - _t0) / 10000} ms a picture, {_p} wide");
    }
}
