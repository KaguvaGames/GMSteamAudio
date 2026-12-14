var _dt = delta_time / 1000000;
if (orbiting && !dragging) angle = (angle + speed_deg * _dt) mod 360;

// drag the source with the mouse (outside the panel)
if (mouse_check_button_pressed(mb_left) && !sa_ui_mouse_in(0, 470, 1280, 720) && point_distance(mouse_x, mouse_y, cx, cy) > 30) dragging = true;
if (!mouse_check_button(mb_left)) dragging = false;
if (dragging)
{
    angle = point_direction(cx, cy, mouse_x, mouse_y);
    radius_m = clamp(point_distance(cx, cy, mouse_x, mouse_y) / global.sa_ppm, 0.3, 3.5);
}

var _px = cx + lengthdir_x(radius_m * global.sa_ppm, angle);
var _py = cy + lengthdir_y(radius_m * global.sa_ppm, angle);
sa_demo_source_at(src, _px, _py, height_m);
info = steam_audio_source_get_info(src);

// autotest: the source exactly left, then exactly right of the listener; log what Steam Audio reports
if (global.sa_autotest)
{
    autotest_t = (variable_instance_exists(id, "autotest_t") ? autotest_t : 0) + 1;
    orbiting = false;
    if (autotest_t == 1) angle = 180;
    if (autotest_t == 40) global.sa_autotest_log($"hrtf: source LEFT  -> direction {info.direction_x}, {info.direction_y}, {info.direction_z}");
    if (autotest_t == 41) angle = 0;
    if (autotest_t == 80) global.sa_autotest_log($"hrtf: source RIGHT -> direction {info.direction_x}, {info.direction_y}, {info.direction_z}");
    if (autotest_t == 81) angle = 90;
    if (autotest_t == 120) global.sa_autotest_log($"hrtf: source AHEAD -> direction {info.direction_x}, {info.direction_y}, {info.direction_z}");
}
