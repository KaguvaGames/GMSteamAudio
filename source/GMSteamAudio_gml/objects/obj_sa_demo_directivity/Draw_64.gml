sa_draw_header("3. Directivity", "The speaker turns (mouse wheel turns it too). Drag the listener around it. Weight 0 = all directions, 0.5 = cardioid, 1 = dipole.");

// polar pattern: |(1 - w) + w cos(a)| ^ p
draw_set_colour(SA_COL_ACCENT);
var _r0 = 120, _px = 0, _py = 0;
for (var _a = 0; _a <= 360; _a += 5)
{
    var _g = power(abs((1 - weight) + weight * dcos(_a)), dpow);
    var _x = sx + lengthdir_x(_r0 * _g, facing + _a);
    var _y = sy + lengthdir_y(_r0 * _g, facing + _a);
    if (_a > 0) draw_line_width(_px, _py, _x, _y, 2);
    _px = _x; _py = _y;
}
// the speaker: a box with its front
draw_set_colour(SA_COL_SOURCE);
draw_circle(sx, sy, 14, false);
draw_line_width(sx, sy, sx + lengthdir_x(34, facing), sy + lengthdir_y(34, facing), 4);
sa_draw_listener(lx, ly, point_direction(lx, ly, sx, sy));

var _y0 = 480;
sa_ui_panel(0, _y0 - 10, 1280, 220);
weight = sa_ui_slider(24, _y0, 360, "Dipole weight", weight, 0, 1);
dpow = sa_ui_slider(24, _y0 + 56, 360, "Dipole power (sharpness)", dpow, 0.5, 6, 1);
spin = sa_ui_slider(24, _y0 + 112, 360, "Turn speed (deg/s)", spin, 0, 120, 0);
if (sa_ui_button(24, _y0 + 166, 120, 30, spinning ? "Stop" : "Turn", spinning)) spinning = !spinning;
if (sa_ui_button(150, _y0 + 166, 110, 30, "Omni")) { weight = 0; dpow = 1; }
if (sa_ui_button(266, _y0 + 166, 118, 30, "Cardioid")) { weight = 0.5; dpow = 1; }
if (sa_ui_button(390, _y0 + 166, 110, 30, "Dipole")) { weight = 1; dpow = 1; }
if (!is_undefined(info)) sa_ui_meter(560, _y0 + 10, 600, "Directivity gain toward the listener", info.directivity);
