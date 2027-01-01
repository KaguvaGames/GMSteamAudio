if (!is_undefined(film)) { film.keep(); exit; }
if (is_undefined(scene)) exit;
var _w = display_get_gui_width(), _h = display_get_gui_height();
if (pixels == 0) pixels = sa_best_width([480, 640, 800, 960, 1280], function(_p) { return scene.draw_canvas(_p); });
scene.draw(0, 0, _w, _h, pixels);
draw_set_font(fnt_sa_demo);
sa_big_text(28, 18, scene.hint, c_black, fa_left, 0.55);
sa_big_text(26, 16, scene.hint, c_white, fa_left, 0.55);
if (sa_big_button(_w - 160, 10, 146, 46, "Menu")) room_goto(rm_sa_menu);
if (sa_big_button(_w - 160, 64, 146, 46, pixels < 1280 ? "Sharper" : "Faster")) pixels = pixels < 960 ? 960 : (pixels < 1280 ? 1280 : 640);
draw_set_font(-1);
