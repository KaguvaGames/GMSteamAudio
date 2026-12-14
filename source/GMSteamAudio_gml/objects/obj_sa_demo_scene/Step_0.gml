var _dt = delta_time / 1000000;

// walk: WASD / arrows move, the mouse aims
var _mx = (keyboard_check(ord("D")) || keyboard_check(vk_right)) - (keyboard_check(ord("A")) || keyboard_check(vk_left));
var _my = (keyboard_check(ord("S")) || keyboard_check(vk_down)) - (keyboard_check(ord("W")) || keyboard_check(vk_up));
if (_mx != 0 || _my != 0)
{
    var _l = point_distance(0, 0, _mx, _my);
    var _sp = 4 * global.sa_ppm * _dt;   // 4 m/s
    px = clamp(px + _mx / _l * _sp, 20, 1260);
    py = clamp(py + _my / _l * _sp, 80, 600);
    step_dist += _sp;
    if (step_dist > 0.7 * global.sa_ppm)
    {
        step_dist = 0;
        // footsteps at the listener's feet: not spatialized, quiet
        var _f = steam_audio_play_at(global.sa_snd.step, px, -1.6 * global.sa_ppm, py, 0.5);
        if (_f > 0) steam_audio_source_set_spatialize(_f, SteamAudioSpatialize.Panning);
    }
}
if (!sa_ui_mouse_in(0, 610, 1280, 720)) pdir = point_direction(px, py, mouse_x, mouse_y);
sa_demo_listener(px, py, pdir);

// click: a chime at the mouse (left) or a beep (right), fire-and-forget
var _click_l = mouse_check_button_pressed(mb_left), _click_r = mouse_check_button_pressed(mb_right);
if ((_click_l || _click_r) && !sa_ui_mouse_in(0, 610, 1280, 720) && mouse_y > 70)
{
    fire(_click_l ? global.sa_snd.chime : global.sa_snd.beep, mouse_x, mouse_y);
}
for (var _i = 0; _i < array_length(rings); _i++) rings[_i].t += _dt;

if (keyboard_check_pressed(ord("P"))) { paused = !paused; steam_audio_set_paused(paused); }

// autotest: three beeps; their end callbacks must all arrive
if (global.sa_autotest)
{
    autotest_t++;
    if (autotest_t == 5) { fire(global.sa_snd.beep, 300, 300); fire(global.sa_snd.beep, 900, 300); fire(global.sa_snd.beep, 600, 500); }
    if (autotest_t == 90) global.sa_autotest_log($"scene: 3 one-shots fired, end callbacks {ended_count}, still ringing {array_length(rings)}");
}
