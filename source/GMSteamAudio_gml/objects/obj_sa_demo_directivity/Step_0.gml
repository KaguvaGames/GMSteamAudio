var _dt = delta_time / 1000000;
if (spinning) facing = (facing + spin * _dt) mod 360;
facing = (facing + (mouse_wheel_up() - mouse_wheel_down()) * 15 + 360) mod 360;

// drag the listener around the speaker
if (mouse_check_button_pressed(mb_left) && mouse_y < 470 && mouse_y > 70) dragging = true;
if (!mouse_check_button(mb_left)) dragging = false;
if (dragging) { lx = mouse_x; ly = clamp(mouse_y, 80, 460); }

var _look = point_direction(lx, ly, sx, sy);   // the listener always looks at the speaker
sa_demo_listener(lx, ly, _look);
sa_demo_source_at(src, sx, sy, 0, facing);
steam_audio_source_set_directivity(src, weight, dpow);
info = steam_audio_source_get_info(src);
