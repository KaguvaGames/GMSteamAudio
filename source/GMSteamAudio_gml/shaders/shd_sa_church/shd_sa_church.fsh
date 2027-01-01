// A cathedral with a bell. The shells of light are the sound of the bell on its way (drawn much slower than sound), and what the floor, the walls
// and the vault throw back: each of them acts like a second bell behind its mirror. Worked out for every point of the picture.
precision highp float;
varying vec2 v_uv;
uniform vec4 u_view;     // aspect, seconds, lens, -
uniform vec3 u_eye;
uniform vec3 u_look;
uniform vec4 u_who;      // the fox: x, z, the way it looks (radians), walking (steps)
uniform vec4 u_heard;    // how loud the left and the right ear hear
uniform vec4 u_bell;     // its swing (radians), seconds since the last stroke, since the one before, the tongue

#define BELL vec3(0.0, 5.4, -8.0)
float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
mat2 turn(float a) { float c = cos(a); float s = sin(a); return mat2(c, -s, s, c); }
float box(vec3 p, vec3 b, float r) { vec3 q = abs(p) - b + r; return length(max(q, 0.0)) + min(max(q.x, max(q.y, q.z)), 0.0) - r; }
float ball(vec3 p, vec3 r) { float k = length(p / r); return k * (k - 1.0) / max(length(p / (r * r)), 0.0001); }
float rod(vec3 p, vec3 a, vec3 b, float r) { vec3 q = p - a; vec3 d = b - a; return length(q - d * clamp(dot(q, d) / dot(d, d), 0.0, 1.0)) - r; }
float can(vec3 p, float r, float h) { vec2 d = vec2(length(p.xz) - r, abs(p.y) - h); return min(max(d.x, d.y), 0.0) + length(max(d, 0.0)); }
float soft(float a, float b, float k) { float h = clamp(0.5 + 0.5 * (b - a) / k, 0.0, 1.0); return mix(b, a, h) - k * h * (1.0 - h); }
float arch(vec2 p, float wide, float spring, float c) { p.x = abs(p.x); return p.y < spring ? p.x - wide : length(vec2(p.x + c, p.y - spring)) - wide - c; }

vec2 best;
void add(float d, float m) { if (d < best.x) best = vec2(d, m); }
float bay(float z) { return mod(z, 5.0) - 2.5; }         // the arches stand at 0, the piers at +-2.5

void fox(vec3 p) {
    vec3 q = p - vec3(u_who.x, 0.0, u_who.y);
    float near = length(q - vec3(0.0, 0.7, 0.0)) - 1.25;
    if (near > 0.3) { best.x = min(best.x, near); return; }
    q.xz = turn(u_who.z) * q.xz;
    q /= 1.45;
    float s = sin(u_who.w * 6.2832);
    q.y -= 0.025 * abs(s);
    float d = ball(q - vec3(0.0, 0.36, 0.0), vec3(0.19, 0.25, 0.17));
    d = soft(d, rod(q, vec3(0.08, 0.20, 0.0), vec3(0.09, 0.05, 0.13 * s), 0.062), 0.05);
    d = soft(d, rod(q, vec3(-0.08, 0.20, 0.0), vec3(-0.09, 0.05, -0.13 * s), 0.062), 0.05);
    d = soft(d, rod(vec3(abs(q.x), q.yz), vec3(0.15, 0.45, 0.02), vec3(0.23, 0.28, 0.08 + 0.05 * s * sign(q.x)), 0.048), 0.04);
    vec3 h = q - vec3(0.0, 0.75, 0.02);
    d = soft(d, ball(h, vec3(0.225, 0.19, 0.20)), 0.05);
    d = soft(d, ball(h - vec3(0.0, -0.055, 0.19), vec3(0.075, 0.065, 0.13)), 0.07);
    vec3 e = vec3(abs(h.x) - 0.13, h.y - 0.21, h.z);
    d = soft(d, max(dot(vec3(abs(e.x), e.y, abs(e.z)), vec3(0.72, 0.38, 0.58)) - 0.065, -e.y - 0.1), 0.03);
    float w = 0.12 * sin(u_view.y * 3.0);
    d = soft(d, rod(q, vec3(0.0, 0.26, -0.15), vec3(w, 0.36, -0.42), 0.085), 0.06);
    d = soft(d, ball(q - vec3(w * 1.4, 0.48, -0.52), vec3(0.10, 0.17, 0.11)), 0.10);
    float m = 11.0;
    if (h.z > 0.08 && h.y < -0.03 && q.y > 0.55) m = 12.0;
    if (q.y > 0.50 && q.z < -0.40) m = 12.0;
    if (q.y < 0.13) m = 5.0;
    add(d * 1.2, m);
    add((length(vec2(length(q.xz) - 0.145, q.y - 0.575)) - 0.045) * 1.3, 22.0);
    add(max(length(vec2(length(h.xy) - 0.245, h.z)) - 0.024, -h.y) * 1.3, 5.0);
    add((can(vec3(h.z, abs(h.x) - 0.235, h.y + 0.01), 0.085, 0.045) - 0.015) * 1.3, h.x < 0.0 ? 15.0 : 16.0);
}
void bell(vec3 p) {
    vec3 q = p - vec3(0.0, 7.6, BELL.z);
    float near = length(q - vec3(0.0, -1.5, 0.0)) - 2.9;
    if (near > 0.4) { best.x = min(best.x, near); add(length(q.xz) - 0.035 + step(q.y, 0.0) * 9.0, 5.0); return; }
    add(max(length(q.xz) - 0.035, -q.y), 5.0);
    q.xy = turn(u_bell.x) * q.xy;
    add(box(q - vec3(0.0, -0.05, 0.0), vec3(0.95, 0.16, 0.14), 0.05), 3.0);
    float y = -(q.y + 0.35);
    float r = length(q.xz);
    float u = clamp(y / 2.1, 0.0, 1.0);
    float wide = 0.62 * sqrt(clamp(u * 7.0, 0.0, 1.0)) + 0.10 * u + 0.62 * u * u * u * u + 0.012 * step(0.06, abs(fract(u * 5.0) - 0.5)) ;
    float shell = max(abs(r - wide) * 0.62 - 0.045, max(-y, y - 2.1));
    add(shell, 4.0);
    add(length(vec2(r - 1.31, y - 2.06)) - 0.075, 4.0);
    vec3 c = q + vec3(0.0, 0.5, 0.0);
    c.xy = turn(u_bell.w) * c.xy;
    add(rod(c, vec3(0.0), vec3(0.0, -1.75, 0.0), 0.05), 5.0);
    add(length(c + vec3(0.0, 1.82, 0.0)) - 0.17, 5.0);
}
vec2 map(vec3 p) {
    vec3 a = vec3(abs(p.x), p.yz);
    float z = bay(p.z);
    float nave = arch(vec2(a.x, p.y), 4.0, 8.0, 2.0);
    float side = arch(vec2(a.x - 6.5, p.y), 1.9, 4.5, 1.0);
    float gate = max(arch(vec2(z, p.y), 1.72, 4.0, 1.1), max(3.5 - a.x, a.x - 5.0));
    float window = max(arch(vec2(z, p.y - 1.4), 0.85, 2.4, 0.7), max(8.0 - a.x, a.x - 9.0));
    float room = min(min(nave, side), min(gate, window));
    best = vec2(-room * 0.9, 1.0);
    best.x = min(best.x, p.y);
    if (p.y < 0.01) best.y = 2.0;
    add(abs(a.x - 8.85) - 0.02 + step(1.5, abs(z)) * 3.0, 20.0);
    // the piers: a bundle of round shafts, and the ribs they carry
    float k = abs(z) - 2.5;
    vec2 s = vec2(a.x - 4.0, k);
    float shafts = min(length(s + vec2(0.10, 0.0)) - 0.24, length(vec2(s.x - 0.35, abs(k) - 0.55)) - 0.17);
    float foot = box(vec3(s.x - 0.35, p.y - 0.25, k), vec3(0.62, 0.25, 0.80), 0.06);
    add(max(shafts, p.y - 8.0), 1.0);
    add(foot, 1.0);
    add(box(vec3(s.x - 0.30, p.y - 4.0, k), vec3(0.55, 0.10, 0.80), 0.04), 1.0);
    add(box(vec3(s.x - 0.05, p.y - 8.0, k), vec3(0.40, 0.12, 0.34), 0.05), 1.0);
    if (p.y > 7.5) {
        float over = max(-nave - 0.20, p.y < 8.0 ? 1.0 : -1.0);
        add(max(over, abs(k) - 0.16), 1.0);
        float cross_a = abs(a.x / 4.0 * 2.5 - abs(z)) * 0.72;
        add(max(over + 0.05, cross_a - 0.11), 1.0);
        add(max(over + 0.03, a.x - 0.10), 1.0);
    }
    add(box(vec3(a.x - 3.92, p.y - 7.1, 0.0), vec3(0.14, 0.09, 50.0), 0.03), 1.0);
    // pews
    if (p.z < -12.0 && p.z > -25.5) {
        vec3 q = vec3(a.x - 2.35, p.y, mod(p.z, 1.3) - 0.65);
        add(box(q - vec3(0.0, 0.42, 0.10), vec3(1.15, 0.035, 0.22), 0.02), 3.0);
        add(box(q - vec3(0.0, 0.55, -0.16), vec3(1.15, 0.50, 0.035), 0.02), 3.0);
        add(box(vec3(abs(q.x) - 1.15, q.y - 0.5, q.z), vec3(0.05, 0.52, 0.26), 0.03), 3.0);
    } else add(max(-12.0 - p.z, 0.0) + max(p.z + 25.5, 0.0) + 0.3 + step(p.z, -12.0) * step(-25.5, p.z) * 9.0 + 9.0 * step(1.0, abs(p.z + 18.75) - 8.0), 3.0);
    // the far wall with its round window
    add(p.z + 33.0, 6.0);
    add(box(p - vec3(0.0, 0.3, -31.0), vec3(3.4, 0.3, 2.4), 0.02), 1.0);
    add(box(p - vec3(0.0, 1.15, -31.4), vec3(1.3, 0.55, 0.5), 0.03), 12.0);
    // candles between the piers and the middle
    vec3 c = vec3(a.x - 3.1, p.y, k);
    if (p.z < -1.0) {
        add(rod(c, vec3(0.0, 0.0, 0.0), vec3(0.0, 1.25, 0.0), 0.03), 4.0);
        add(can(c - vec3(0.0, 0.04, 0.0), 0.20, 0.04), 4.0);
        add(can(c - vec3(0.0, 1.28, 0.0), 0.11, 0.02), 4.0);
        add(can(c - vec3(0.0, 1.45, 0.0), 0.045, 0.17), 12.0);
    }
    bell(p);
    fox(p);
    return best;
}
vec3 normal(vec3 p) {
    vec2 e = vec2(0.004, -0.004);
    return normalize(e.xyy * map(p + e.xyy).x + e.yyx * map(p + e.yyx).x + e.yxy * map(p + e.yxy).x + e.xxx * map(p + e.xxx).x);
}
vec3 glass(vec2 p, float seed) {
    vec2 c = floor(p * 3.2);
    vec2 f = fract(p * 3.2) - 0.5;
    float k = hash(c + seed * 7.0);
    vec3 col = k < 0.30 ? vec3(0.10, 0.25, 1.0) : (k < 0.55 ? vec3(1.0, 0.12, 0.10) : (k < 0.78 ? vec3(1.0, 0.66, 0.12) : vec3(0.10, 0.75, 0.40)));
    return col * smoothstep(0.50, 0.42, max(abs(f.x), abs(f.y))) * (0.75 + 0.35 * noise(p * 12.0));
}
vec3 rose(vec2 p) {
    float r = length(p);
    float a = atan(p.y, p.x);
    if (r > 3.0) return vec3(0.0);
    float n = r < 1.0 ? 8.0 : 16.0;
    float k = floor(a * n / 6.2832 + 0.5);
    float b = abs(a * n / 6.2832 - k);
    float lead = smoothstep(0.50, 0.44, b) * smoothstep(0.0, 0.06, abs(r - 1.0)) * smoothstep(0.0, 0.06, abs(r - 2.15)) * smoothstep(0.30, 0.36, r) * smoothstep(3.0, 2.92, r);
    float petal = smoothstep(0.04, 0.0, length(vec2(b * r * 6.2832 / n, r - 2.55)) - 0.33);
    vec3 col = r < 1.0 ? vec3(1.0, 0.62, 0.12) : (r < 2.15 ? (mod(k, 2.0) < 0.5 ? vec3(0.10, 0.28, 1.0) : vec3(0.95, 0.10, 0.16)) : mix(vec3(0.08, 0.20, 0.85), vec3(1.0, 0.72, 0.20), petal));
    return col * lead * (0.8 + 0.3 * noise(p * 7.0));
}
// the sun comes in through the windows on the right
vec3 beam(vec3 p) {
    vec3 l = normalize(vec3(1.0, 0.62, 0.22));
    float t = (8.6 - p.x) / l.x;
    if (t < 0.0) return vec3(0.0);
    vec3 q = p + l * t;
    float z = bay(q.z);
    float w = arch(vec2(z, q.y - 1.4), 0.85, 2.4, 0.7);
    float in_gate = 1.0;
    if (p.x < 4.0) { vec3 g = p + l * ((4.3 - p.x) / l.x); in_gate = smoothstep(0.05, -0.15, arch(vec2(bay(g.z), g.y), 1.72, 4.0, 1.1)); }
    if (q.y < 1.5) return vec3(0.0);
    vec3 c = mix(vec3(1.0, 0.80, 0.50), glass(vec2(z, q.y) * 0.5, floor(q.z / 5.0)) * 1.6, 0.35);
    return c * smoothstep(0.06, -0.20, w) * in_gate;
}
// the bell's sound where it meets p: straight, then from the floor, the walls, the vault and the two ends
vec3 waves(vec3 p, float ago) {
    if (ago > 7.0) return vec3(0.0);
    float r = ago * 7.5;
    vec3 sum = vec3(0.0);
    for (int i = 0; i < 7; i++) {
        vec3 s = BELL;
        vec3 c = vec3(1.0, 0.62, 0.18);
        float g = 1.0;
        if (i == 1) { s.y = -BELL.y; c = vec3(1.0, 0.45, 0.25); g = 0.75; }
        if (i == 2) { s.x = -16.0; c = vec3(0.25, 0.70, 1.0); g = 0.7; }
        if (i == 3) { s.x = 16.0; c = vec3(0.25, 0.70, 1.0); g = 0.7; }
        if (i == 4) { s.y = 27.0 - BELL.y; c = vec3(0.85, 0.40, 1.0); g = 0.65; }
        if (i == 5) { s.z = -66.0 - BELL.z; c = vec3(0.35, 1.0, 0.75); g = 0.6; }
        if (i == 6) { s.z = 20.0 - BELL.z; c = vec3(1.0, 0.35, 0.60); g = 0.6; }
        float d = length(p - s) - r;
        sum += c * g * (exp(-d * d * 26.0) + 0.35 * exp(-abs(d + 0.35) * 4.5) * step(d, 0.0));
    }
    return sum * exp(-ago * 0.62) * smoothstep(0.0, 0.1, ago);
}
vec3 shade(vec3 p, vec3 rd, vec2 m, vec3 n) {
    float id = m.y;
    vec3 base = vec3(0.5);
    vec3 glow = vec3(0.0);
    float shine = 0.1;
    if (id < 1.5) {
        vec2 k = abs(n.x) > 0.6 ? p.zy : p.xy;
        k = vec2(k.x * 0.9, k.y * 1.7);
        k.x += 0.5 * mod(floor(k.y), 2.0);
        vec2 f = min(fract(k), 1.0 - fract(k));
        base = vec3(0.60, 0.54, 0.47) * (0.80 + 0.28 * hash(floor(k))) * (0.62 + 0.38 * smoothstep(0.0, 0.035, min(f.x, f.y))) * (0.85 + 0.3 * noise(p.xy * 5.0 + p.z * 3.0));
    }
    else if (id < 2.5) {
        vec2 k = vec2(p.x + p.z, p.x - p.z) * 0.62;
        vec2 f = abs(fract(k) - 0.5);
        float o = mod(floor(k.x) + floor(k.y), 2.0);
        base = mix(vec3(0.10, 0.09, 0.10), vec3(0.46, 0.42, 0.38), o) * (0.85 + 0.25 * noise(p.xz * 4.0)) * (0.5 + 0.5 * smoothstep(0.5, 0.48, max(f.x, f.y)));
        if (abs(p.x) < 0.95) { base = vec3(0.42, 0.035, 0.05) * (0.85 + 0.3 * noise(p.xz * 40.0)); if (abs(abs(p.x) - 0.80) < 0.035) base = vec3(0.80, 0.52, 0.16); }
        else shine = 1.0;
    }
    else if (id < 3.5) { base = mix(vec3(0.16, 0.075, 0.035), vec3(0.30, 0.15, 0.07), noise(vec2(p.x * 3.0, p.z * 30.0 + p.y * 20.0))); shine = 0.5; }
    else if (id < 4.5) { base = vec3(0.90, 0.56, 0.20); shine = 1.8; }
    else if (id < 5.5) { base = vec3(0.05, 0.045, 0.045); shine = 0.8; }
    else if (id < 6.5) {
        base = vec3(0.55, 0.50, 0.44);
        glow = rose(p.xy - vec2(0.0, 9.3)) * 1.7;
        vec2 w = vec2(abs(p.x) < 0.9 ? p.x : abs(p.x) - 2.1, p.y - 2.3);
        float a = arch(w, 0.62, 2.2, 0.7);
        glow += glass(vec2(w.x + 3.0 * sign(p.x), p.y) * 0.9, 3.0) * smoothstep(0.02, -0.04, a) * step(0.0, w.y) * 1.5;
    }
    else if (id < 11.5) base = vec3(0.95, 0.36, 0.07);
    else if (id < 12.5) base = vec3(0.92, 0.88, 0.80);
    else if (id < 16.5) { float k = id < 15.5 ? u_heard.x : u_heard.y; base = vec3(0.10, 0.50, 0.80); glow = vec3(0.10, 0.75, 1.0) * (0.25 + 2.2 * k); }
    else if (id < 20.5) { glow = glass(vec2(bay(p.z), p.y) * 0.8, floor(p.z / 5.0) + sign(p.x) * 40.0) * (p.x > 0.0 ? 1.7 : 0.8); base = vec3(0.1); }
    else base = vec3(0.15, 0.55, 0.50);
    float ao = clamp(map(p + n * 0.25).x / 0.25, 0.0, 1.0) * 0.5 + clamp(map(p + n * 0.9).x / 0.9, 0.0, 1.0) * 0.5;
    vec3 light = mix(vec3(0.020, 0.026, 0.055), vec3(0.050, 0.046, 0.062), 0.5 + 0.5 * n.y) * (0.25 + 0.75 * ao);
    light += vec3(0.35, 0.28, 0.40) * max(dot(n, normalize(vec3(0.0, 9.0, -33.0) - p)), 0.0) * 9.0 / (9.0 + length(p - vec3(0.0, 9.0, -33.0))) * 0.34 * ao;
    light += vec3(0.45, 0.36, 0.30) * max(dot(n, normalize(vec3(8.0, 3.5 - p.y, 0.0))), 0.0) * 0.10 * ao;
    vec3 sun = beam(p + n * 0.03);
    light += sun * max(dot(n, normalize(vec3(1.0, 0.62, 0.22))), 0.0) * 4.2;
    // the candles
    vec3 c = vec3((p.x < 0.0 ? -3.1 : 3.1) - p.x, 1.75 - p.y, -(abs(bay(p.z)) - 2.5) * -sign(bay(p.z)) * -1.0);
    float r = length(c);
    light += vec3(1.0, 0.55, 0.20) * max(dot(n, c / r) * 0.8 + 0.2, 0.0) * 0.75 / (0.4 + r * r) * step(p.z, 0.5) * (0.9 + 0.1 * sin(u_view.y * 9.0 + floor(p.z / 5.0)));
    vec3 col = base * light * 1.7 + glow;
    vec3 half_way = normalize(normalize(vec3(1.0, 0.62, 0.22)) - rd);
    col += shine * (vec3(1.0, 0.8, 0.5) * pow(max(dot(n, half_way), 0.0), 30.0) * 0.5 + vec3(0.5, 0.45, 0.55) * pow(1.0 - max(dot(n, -rd), 0.0), 3.0) * 0.25) * ao;
    if (id > 3.5 && id < 4.5) { vec3 f = reflect(rd, n); col += base * (0.25 + 0.75 * smoothstep(-0.3, 0.6, f.x + f.y * 0.6)) * mix(vec3(0.35, 0.28, 0.25), vec3(1.2, 0.9, 0.55), smoothstep(0.55, 0.95, f.x)) * 0.8; }
    col += (waves(p, u_bell.y) + waves(p, u_bell.z)) * (0.45 + 1.5 * base);
    return col;
}
float march(vec3 o, vec3 d, float from, float upto, int most, out vec2 m) {
    float t = from;
    m = vec2(0.0);
    for (int i = 0; i < 120; i++) {
        if (i >= most) break;
        m = map(o + d * t);
        if (m.x < 0.0012 * t) break;
        t += m.x;
        if (t > upto) break;
    }
    return t;
}
void main() {
    vec2 uv = (vec2(v_uv.x, 1.0 - v_uv.y) * 2.0 - 1.0) * vec2(u_view.x, 1.0);
    vec3 f = normalize(u_look - u_eye);
    vec3 r = normalize(cross(f, vec3(0.0, 1.0, 0.0)));
    vec3 u = cross(r, f);
    vec3 rd = normalize(f * u_view.z + r * uv.x + u * uv.y);
    vec2 m;
    float t = march(u_eye, rd, 0.2, 60.0, 120, m);
    vec3 p = u_eye + rd * t;
    vec3 n = normal(p);
    vec3 col = shade(p, rd, m, n);
    // the polished floor mirrors the light
    if (m.y > 1.5 && m.y < 2.5 && abs(p.x) > 0.95) {
        vec3 q = normalize(reflect(rd, normalize(n + vec3(noise(p.xz * 9.0) - 0.5, 0.0, noise(p.xz * 9.0 + 30.0) - 0.5) * 0.035)));
        vec2 m2;
        float t2 = march(p + n * 0.02, q, 0.05, 40.0, 60, m2);
        vec3 p2 = p + q * t2;
        col += shade(p2, q, m2, normal(p2)) * (0.10 + 0.55 * pow(1.0 - max(dot(n, -rd), 0.0), 4.0));
    }
    // dust in the sun, and the shells seen from their side
    float step_size = min(t, 34.0) / 22.0;
    float jit = hash(uv * 217.0);
    vec3 dust = vec3(0.0);
    for (int i = 0; i < 22; i++) {
        vec3 q = u_eye + rd * (float(i) + jit) * step_size;
        dust += beam(q) * (0.7 + 0.5 * noise(q.xz * 1.5 + q.y + u_view.y * 0.2));
    }
    col += dust * step_size * 0.050;
    for (int i = 0; i < 2; i++) {
        float ago = i == 0 ? u_bell.y : u_bell.z;
        vec3 o = BELL - u_eye;
        float along = dot(o, rd);
        float d = sqrt(max(dot(o, o) - along * along, 0.0)) - ago * 7.5;
        if (along > 0.0 && along < t + 1.0) col += vec3(1.0, 0.66, 0.25) * (0.42 * exp(-abs(d) * (d > 0.0 ? 16.0 : 2.6))) * exp(-ago * 1.5) * smoothstep(0.0, 0.1, ago);
    }
    // the flames
    for (int i = 0; i < 14; i++) {
        float side = mod(float(i), 2.0) * 2.0 - 1.0;
        vec3 q = vec3(3.1 * side, 1.72, -5.0 * floor(float(i) * 0.5) - 5.0) - u_eye;
        float z = dot(q, f);
        if (z < 0.5 || z > t + 0.3) continue;
        vec2 s = (vec2(dot(q, r), dot(q, u)) / z * u_view.z - uv) * z;
        float w = length(s * vec2(1.0, 0.45) + vec2(0.0, 0.0));
        float flick = 0.85 + 0.15 * sin(u_view.y * 11.0 + float(i) * 2.0);
        col += vec3(1.0, 0.62, 0.22) * (smoothstep(0.05, 0.02, w) * 2.0 + 0.30 * exp(-length(s) * 5.0)) * flick;
    }
    col *= 1.25;
    col = col * (2.51 * col + 0.03) / (col * (2.43 * col + 0.59) + 0.14);
    col = pow(clamp(col, 0.0, 1.0), vec3(1.0 / 2.2));
    col *= 1.0 - 0.18 * dot(uv * vec2(0.5, 0.8), uv * vec2(0.5, 0.8));
    gl_FragColor = vec4(col, 1.0);
}
