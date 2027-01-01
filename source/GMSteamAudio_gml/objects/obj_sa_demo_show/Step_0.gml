if (!is_undefined(film))
{
    if (!film.step()) { film.done(); film = undefined; game_end(); }
    exit;
}
if (is_undefined(scene)) exit;
var _mx = device_mouse_x_to_gui(0) / display_get_gui_width(), _my = device_mouse_y_to_gui(0) / display_get_gui_height();
var _free = !(_mx > 0.86 && _my < 0.17) && _my < 0.95;          // not on a button
if (global.sa_autotest) { _mx = 0.28; _my = 0.4; _free = false; }
if (mouse_check_button_pressed(mb_left) && _free) scene.press(_mx, _my);
scene.play(clamp(delta_time / 1000000, 0.001, 0.1), _mx, _my, mouse_check_button(mb_left) && _free);
