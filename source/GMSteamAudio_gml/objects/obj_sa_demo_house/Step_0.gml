if (!is_undefined(film))
{
    if (!house.ready) exit;                 // the bake runs on its own thread
    if (!began) { began = true; house.play(); }
    if (!film.step(house)) { film.done(); film = undefined; game_end(); }
    exit;
}
house.step(min(delta_time / 1000000, 0.1));
if (house.cat_ago > 7) house.meow();

var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
if (mouse_check_button_pressed(mb_left) && _my > 60 && _my < 640)
{
    var _p = house.floor_at(_mx / display_get_gui_width(), _my / display_get_gui_height());
    if (point_distance(_p[0], _p[1], 5.6, 2.7) < 0.75) house.use_door(1 - house.door_want);
    else if (point_distance(_p[0], _p[1], 11.95, 6.4) < 0.8) house.meow();
    else if (_p[0] > 0 && _p[0] < SA_HOUSE_W && _p[1] > 0 && _p[1] < SA_HOUSE_D) house.go(_p[0], _p[1]);
}
if (keyboard_check_pressed(vk_space)) house.use_door(1 - house.door_want);

if (global.sa_autotest)
{
    autotest_t++;
    if (autotest_t == 1) house.go(7, 4);
    if (autotest_t == 110) house.meow();
    if (autotest_t == 148)
    {
        var _i = house.info[0];
        global.sa_autotest_log($"house: fox={house.fox.x},{house.fox.z} music occlusion={_i.occlusion} attenuation={_i.distance_attenuation} way={house.how(0)} baked={house.ready}");
    }
}
