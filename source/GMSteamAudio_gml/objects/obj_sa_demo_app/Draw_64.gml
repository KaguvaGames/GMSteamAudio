if (global.sa_show) exit;
// Footer: engine stats + the last error
var _w = display_get_gui_width(), _h = display_get_gui_height();
draw_set_colour(c_black);
draw_set_alpha(0.6);
draw_rectangle(0, _h - 30, _w, _h, false);
draw_set_alpha(1);
if (global.sa_ok && !is_undefined(stats))
{
    sa_ui_text(12, _h - 25, $"{stats.sample_rate} Hz  |  frame {stats.frame_size}  |  sources {stats.sources_playing}/{stats.sources}  |  sounds {stats.sounds}  |  DSP {round(stats.dsp_load * 100)}%  |  sim {round(stats.simulation_rate)} Hz  |  latency ~{round(stats.latency_ms)} ms  |  underruns {stats.underruns}", SA_COL_DIM);
}
if (global.sa_last_message != "") sa_ui_text(_w - 12, _h - 25, global.sa_last_message, c_red, fa_right);
