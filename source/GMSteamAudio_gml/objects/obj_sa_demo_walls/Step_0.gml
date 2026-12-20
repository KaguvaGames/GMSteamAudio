var _dt = min(delta_time / 1000000, 0.1);

// drag yourself or the radio (mouse or finger)
var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
var _inside = _my > SA_WALLS_Y1 && _my < SA_WALLS_Y2;
if (mouse_check_button_pressed(mb_left) && _inside)
{
    drag = point_distance(_mx, _my, rx, ry) < point_distance(_mx, _my, px, py) ? 2 : 1;
}
if (!mouse_check_button(mb_left)) drag = 0;

/// One step towards (_tx, _ty) that does not go through the wall or the closed door
var _move = function(_x, _y, _tx, _ty)
{
    _tx = clamp(_tx, 60, 1220);
    _ty = clamp(_ty, SA_WALLS_Y1 + 30, SA_WALLS_Y2 - 30);
    var _gap = door_open > 0.6 && _ty > door_top + 22 && _ty < door_top + door_len - 22;
    if (!_gap)
    {
        if (abs(_x - 640) < 30) { _ty = clamp(_ty, door_top + 24, door_top + door_len - 24); if (door_open <= 0.6) _tx = _x < 640 ? min(_tx, 610) : max(_tx, 670); }
        else _tx = _x < 640 ? min(_tx, 610) : max(_tx, 670);
    }
    return [_tx, _ty];
};
var _speed = 5 * SA_WALLS_PPM * _dt;
if (drag == 1)
{
    var _d = point_distance(px, py, _mx, _my);
    if (_d > 6)
    {
        var _a = point_direction(px, py, _mx, _my), _s = min(_d, _speed);
        var _p = _move(px, py, px + lengthdir_x(_s, _a), py + lengthdir_y(_s, _a));
        px = _p[0]; py = _p[1];
        pdir += clamp(angle_difference(_a, pdir), -360 * _dt, 360 * _dt);
    }
}
if (drag == 2)
{
    rx = clamp(_mx, 60, 1220);
    ry = clamp(_my, SA_WALLS_Y1 + 30, SA_WALLS_Y2 - 30);
    if (abs(rx - 640) < 30) rx = rx < 640 ? 610 : 670;
}
var _kx = keyboard_check(ord("D")) - keyboard_check(ord("A")), _ky = keyboard_check(ord("S")) - keyboard_check(ord("W"));
if (_kx != 0 || _ky != 0)
{
    var _a = point_direction(0, 0, _kx, _ky);
    var _p = _move(px, py, px + lengthdir_x(_speed, _a), py + lengthdir_y(_speed, _a));
    px = _p[0]; py = _p[1];
}
pdir += (keyboard_check(ord("Q")) - keyboard_check(ord("E"))) * 120 * _dt;
if (keyboard_check_pressed(vk_space)) door_want = 1 - door_want;

if (door_open != door_want)
{
    door_open = clamp(door_open + sign(door_want - door_open) * _dt * 2, 0, 1);
    place_door();
}
sa_demo_listener(px, py, pdir);
sa_demo_source_at(radio, rx, ry);
info = steam_audio_source_get_info(radio);

if (global.sa_autotest)
{
    autotest_t++;
    if (autotest_t == 60) door_want = 1;
    if (autotest_t == 110)
    {
        px = 600; py = 250;
        set_material(0);
    }
    if (autotest_t == 148) global.sa_autotest_log($"walls: occlusion={info.occlusion} low={info.transmission_low} high={info.transmission_high} paths={paths_ready} {bake_text}");
}
