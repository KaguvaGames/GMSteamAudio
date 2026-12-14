if (mouse_check_button_pressed(mb_left) && mouse_y < 470 && mouse_y > 70) dragging = true;
if (!mouse_check_button(mb_left)) dragging = false;
if (dragging)
{
    sx = clamp(mouse_x, 20, 1260);
    sy = clamp(mouse_y, 80, 460);
}
sa_demo_source_at(src, sx, sy);
steam_audio_source_set_distance_model(src, model, min_m * global.sa_ppm, max_m * global.sa_ppm);
steam_audio_source_set_air_absorption(src, air);
if (air_custom) steam_audio_source_set_air_absorption_coefficients(src, 0.01, 0.06, 0.25);   // per meter
else steam_audio_source_set_air_absorption_coefficients(src, -1, -1, -1);                  // back to Steam Audio's default
info = steam_audio_source_get_info(src);
