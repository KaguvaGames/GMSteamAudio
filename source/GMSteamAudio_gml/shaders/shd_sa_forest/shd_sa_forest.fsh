// A wood at night with 64 mushrooms that sing, 8 rows of 8. u_notes holds how long ago each of them last sounded (scr_sa_scenes writes it);
// its light, its hop and the ring on the ground all come from that. Worked out for every point of the picture: no models, no pictures.
precision highp float;
varying vec2 v_uv;
uniform vec4 u_view;     // aspect, seconds, lens, -
uniform vec3 u_eye;
uniform vec3 u_look;
uniform vec4 u_who;      // the fox: x, z, the way it looks (radians), walking (steps)
uniform vec4 u_heard;    // how loud the left and the right ear hear
uniform sampler2D u_notes;

#define CELL 2.5
float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
float moss(vec2 p) { float v = 0.0; float a = 0.5; for (int i = 0; i < 5; i++) { v += a * noise(p); p = vec2(p.x * 1.57 - p.y * 1.25, p.x * 1.25 + p.y * 1.57) + 7.3; a *= 0.52; } return v; }
mat2 turn(float a) { float c = cos(a); float s = sin(a); return mat2(c, -s, s, c); }
float ball(vec3 p, vec3 r) { float k = length(p / r); return k * (k - 1.0) / max(length(p / (r * r)), 0.0001); }
float rod(vec3 p, vec3 a, vec3 b, float r) { vec3 q = p - a; vec3 d = b - a; return length(q - d * clamp(dot(q, d) / dot(d, d), 0.0, 1.0)) - r; }
float can(vec3 p, float r, float h) { vec2 d = vec2(length(p.xz) - r, abs(p.y) - h); return min(max(d.x, d.y), 0.0) + length(max(d, 0.0)); }
float soft(float a, float b, float k) { float h = clamp(0.5 + 0.5 * (b - a) / k, 0.0, 1.0); return mix(b, a, h) - k * h * (1.0 - h); }

vec2 best;
void add(float d, float m) { if (d < best.x) best = vec2(d, m); }

// ---- the mushrooms. The same numbers are in scr_sa_scenes
bool in_wood(vec2 c) { return c.x > -4.5 && c.x < 3.5 && c.y > -8.5 && c.y < -0.5; }
float pick(vec2 c, float a, float b, float d) { float k = c.x + 4.0 + 8.0 * (c.y + 8.0); return floor(mod(k * k * a + k * b + d, 64.0) + 0.5) / 64.0; }   // whole numbers: the same here and in GML
vec2 place(vec2 c) { vec2 p = (c + 0.25 + 0.5 * vec2(pick(c, 12.0, 37.0, 11.0), pick(c, 20.0, 23.0, 5.0))) * CELL; p.x += (p.x < 0.0 ? -0.75 : 0.75); return p; }
float deep(vec2 c) { return pick(c, 28.0, 29.0, 17.0); }      // 0: the highest note, 1: the lowest
float size(vec2 c) { float s = deep(c); return 0.55 + 0.85 * s * s; }
float age(vec2 c) { vec4 t = texture2D(u_notes, (c + vec2(4.0, 8.0) + 0.5) / 8.0); return (floor(t.r * 255.0 + 0.5) * 256.0 + floor(t.g * 255.0 + 0.5)) / 8192.0; }
float light_of(float a) { return exp(-a * 2.1) * smoothstep(0.0, 0.03, a) + 0.010; }
vec3 hue(vec2 c) {
    float k = floor(deep(c) * 12.0) / 12.0;
    vec3 a = mix(vec3(0.15, 0.75, 1.0), vec3(0.25, 1.0, 0.55), smoothstep(0.0, 0.18, k));
    a = mix(a, vec3(1.0, 0.72, 0.20), smoothstep(0.18, 0.40, k));
    a = mix(a, vec3(1.0, 0.30, 0.55), smoothstep(0.40, 0.62, k));
    return mix(a, vec3(0.66, 0.36, 1.0), smoothstep(0.62, 0.95, k));
}
vec2 who;       // the cell of the mushroom that was hit
vec3 inside;    // the point in its own measure
float ground(vec2 p) { return 0.16 * sin(p.x * 0.5) * sin(p.y * 0.43 + 1.0) * smoothstep(0.6, 2.0, abs(p.x)) + 0.05 * noise(p * 2.3); }
void mushrooms(vec3 p) {
    vec2 b = floor(p.xz / CELL);
    vec2 s = vec2(fract(p.x / CELL) < 0.5 ? -1.0 : 1.0, fract(p.z / CELL) < 0.5 ? -1.0 : 1.0);
    for (int i = 0; i < 6; i++) {
        vec2 c = b;
        if (i == 1) c.x += s.x;
        if (i == 2) c.y += s.y;
        if (i == 3) c += s;
        if (i == 4) c.x -= s.x;
        if (i == 5) c += vec2(-s.x, s.y);
        if (!in_wood(c)) continue;
        vec2 at = place(c);
        float z = size(c);
        vec3 q = p - vec3(at.x, ground(at), at.y);
        float far = length(q - vec3(0.0, 0.7 * z, 0.0)) - 1.15 * z;
        if (far > 0.35) { best.x = min(best.x, far); continue; }
        q /= z;
        float a = age(c);
        float hop = exp(-a * 5.0) * sin(a * 24.0) * 0.13;
        q.y /= 1.0 + hop;
        q.xz *= 1.0 + hop * 0.7;
        float lean = (pick(c, 4.0, 13.0, 9.0) - 0.5) * 0.35;
        q.x -= lean * q.y * q.y * 0.5;
        float stem = can(q - vec3(0.0, 0.40, 0.0), 0.10 + 0.05 * (0.8 - q.y) + 0.06 * exp(-q.y * 9.0), 0.42);
        vec3 h = q - vec3(0.0, 0.74, 0.0);
        float r = length(h.xz);
        float cap = ball(h, vec3(0.62, 0.52, 0.62));
        float under = h.y - 0.02 - 0.16 * (1.0 - r * r * 2.2) + 0.012 * sin(atan(h.z, h.x) * 34.0) * smoothstep(0.1, 0.3, r);
        cap = max(cap, -under);
        cap = soft(cap, length(vec2(r - 0.585, h.y - 0.05)) - 0.045, 0.05);
        float d = min(stem, cap) * z * 0.72;
        if (d < best.x) { best = vec2(d, stem < cap ? 2.0 : 3.0); who = c; inside = h; }
    }
}
void fox(vec3 p) {
    vec3 q = p - vec3(u_who.x, ground(u_who.xy), u_who.y);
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
    float sc = length(vec2(length(q.xz) - 0.145, q.y - 0.575)) - 0.045;
    add(sc * 1.3, 22.0);
    add(max(length(vec2(length(h.xy) - 0.245, h.z)) - 0.024, -h.y) * 1.3, 5.0);
    add((can(vec3(h.z, abs(h.x) - 0.235, h.y + 0.01), 0.085, 0.045) - 0.015) * 1.3, h.x < 0.0 ? 15.0 : 16.0);
}
vec2 map(vec3 p) {
    best = vec2((p.y - ground(p.xz)) * 0.85, 1.0);
    mushrooms(p);
    fox(p);
    // old trees around the clearing
    float ring = length(p.xz - vec2(0.0, -10.0));
    float n = floor(atan(p.z + 10.0, p.x) * 15.0 / 6.2832 + 0.5);
    float b = n * 6.2832 / 15.0;
    float away = 15.5 + 3.0 * hash(vec2(n, 2.0));
    vec2 at = vec2(0.0, -10.0) + vec2(cos(b), sin(b)) * away;
    if (ring > 12.0) {
        vec2 t = p.xz - at;
        float a = atan(t.y, t.x);
        float d = length(t) - 0.75 - 0.5 * hash(vec2(n, 7.0)) - 0.9 * exp(-max(p.y, 0.0) * 1.1) * (0.75 + 0.25 * sin(a * 5.0)) - 0.05 * sin(a * 11.0 + p.y * 0.6);
        add(min(d * 0.55, 1.6), 4.0);
    } else best.x = min(best.x, 12.6 - ring);
    return best;
}
vec3 normal(vec3 p) {
    vec2 e = vec2(0.004, -0.004);
    return normalize(e.xyy * map(p + e.xyy).x + e.yyx * map(p + e.yyx).x + e.yxy * map(p + e.yxy).x + e.xxx * map(p + e.xxx).x);
}
// the light of the mushrooms near p, and their rings on the ground
vec3 glow_at(vec3 p, vec3 n, float rings) {
    vec3 sum = vec3(0.0);
    vec2 b = floor(p.xz / CELL);
    for (int i = 0; i < 25; i++) {
        vec2 c = b + vec2(mod(float(i), 5.0) - 2.0, floor(float(i) / 5.0) - 2.0);
        if (!in_wood(c)) continue;
        vec2 at = place(c);
        float z = size(c);
        float a = age(c);
        vec3 l = vec3(at.x, ground(at) + 0.62 * z, at.y) - p;
        float r = length(l);
        vec3 h = hue(c);
        sum += h * light_of(a) * z * max(dot(n, l / r) * 0.7 + 0.3, 0.0) * 4.2 / (0.35 + r * r);
        float d = length(p.xz - at) - 0.3 - a * 3.4;
        sum += rings * h * (exp(-d * d * 220.0) + 0.5 * exp(-abs(d + 0.22) * 16.0) * step(d, 0.0)) * exp(-a * 1.55) * step(0.01, a) * 2.4;
    }
    return sum;
}
vec3 sky(vec3 d) {
    vec3 c = mix(vec3(0.018, 0.038, 0.090), vec3(0.004, 0.007, 0.030), smoothstep(-0.02, 0.5, d.y));
    vec2 s = d.xz / (d.y + 0.35) * 26.0;
    float k = hash(floor(s));
    c += vec3(0.7, 0.8, 1.0) * step(0.975, k) * smoothstep(0.16, 0.0, length(fract(s) - 0.5)) * smoothstep(0.1, 0.4, d.y);
    float m = length(d - normalize(vec3(-0.42, 0.34, -1.0)));
    c += vec3(0.95, 0.93, 0.80) * smoothstep(0.100, 0.096, m) * (0.8 + 0.25 * noise(d.xy * 40.0)) + vec3(0.10, 0.15, 0.27) * exp(-m * 5.0);
    return c;
}
void main() {
    vec2 uv = (vec2(v_uv.x, 1.0 - v_uv.y) * 2.0 - 1.0) * vec2(u_view.x, 1.0);
    vec3 f = normalize(u_look - u_eye);
    vec3 r = normalize(cross(f, vec3(0.0, 1.0, 0.0)));
    vec3 u = cross(r, f);
    vec3 rd = normalize(f * u_view.z + r * uv.x + u * uv.y);
    float t = 0.3;
    vec2 m = vec2(0.0);
    vec3 p = u_eye;
    for (int i = 0; i < 130; i++) {
        p = u_eye + rd * t;
        m = map(p);
        if (m.x < 0.0012 * t) break;
        t += m.x;
        if (t > 46.0) break;
    }
    vec2 cell = who;
    vec3 h = inside;
    vec3 col = sky(rd);
    if (t < 46.0) {
        vec3 n = normal(p);
        float id = m.y;
        float ao = clamp(map(p + n * 0.15).x / 0.15, 0.0, 1.0) * 0.5 + clamp(map(p + n * 0.5).x / 0.5, 0.0, 1.0) * 0.5;
        vec3 base = vec3(0.3);
        vec3 glow = vec3(0.0);
        float shine = 0.2;
        if (id < 1.5) {
            float g = smoothstep(0.25, 0.75, moss(p.xz * 5.0));
            base = mix(vec3(0.055, 0.115, 0.07), vec3(0.12, 0.23, 0.10), g);
            base = mix(base, vec3(0.20, 0.15, 0.11), smoothstep(0.85, 0.45, abs(p.x) + 0.35 * noise(p.xz * 3.0)) * 0.8);
            n = normalize(n + vec3(moss(p.xz * 11.0) - 0.5, 0.0, moss(p.xz * 11.0 + 40.0) - 0.5) * 0.8);
            float fl = hash(floor(p.xz * 5.0));
            base = mix(base, vec3(0.75, 0.80, 0.95), step(0.965, fl) * smoothstep(0.24, 0.16, length(fract(p.xz * 5.0) - 0.5)));
        } else if (id < 3.5) {
            vec3 c = hue(cell);
            float g = light_of(age(cell)) + 0.022;
            if (id < 2.5) { base = vec3(0.62, 0.60, 0.56); glow = c * g * (0.25 + 0.9 * smoothstep(0.1, 0.8, h.y + 0.74)); }
            else {
                float a = atan(h.z, h.x);
                float low = smoothstep(0.12, -0.02, n.y);
                float ring = length(h.xz);
                vec2 sp = vec2(a * 1.6, h.y * 5.0);
                float row = floor(sp.y);
                float one = hash(vec2(floor(sp.x + row * 0.5), row) + cell);
                float dots = smoothstep(0.34, 0.28, length(vec2(fract(sp.x + row * 0.5) - 0.5, (fract(sp.y) - 0.5) * 0.9)) / (0.5 + 0.7 * one)) * step(0.25, one) * smoothstep(0.50, 0.42, h.y);
                base = c * mix(0.22, 0.34, n.y);
                base = mix(base, vec3(0.9, 0.9, 0.85), dots * 0.8);
                glow = c * g * mix(0.55 + 0.75 * dots, 2.6, low) + c * c * g * 0.7 * pow(1.0 - max(dot(n, -rd), 0.0), 2.0);
                glow += vec3(1.0) * g * g * (low + dots) * 0.16;
                shine = 0.9;
            }
        } else if (id < 4.5) { base = mix(vec3(0.10, 0.08, 0.08), vec3(0.22, 0.17, 0.14), noise(vec2(atan(p.x, p.z) * 90.0, p.y * 1.5))); base = mix(base, vec3(0.08, 0.18, 0.08), smoothstep(0.55, 0.8, noise(p.xy * 1.2 + p.z)) * 0.8); }
        else if (id < 5.5) { base = vec3(0.04); shine = 1.0; }
        else if (id < 11.5) base = vec3(0.95, 0.36, 0.07);
        else if (id < 12.5) base = vec3(0.95, 0.90, 0.84);
        else if (id < 16.5) { float k = id < 15.5 ? u_heard.x : u_heard.y; base = vec3(0.10, 0.50, 0.80); glow = vec3(0.10, 0.75, 1.0) * (0.25 + 2.2 * k); }
        else base = vec3(0.15, 0.55, 0.50);
        vec3 moon = normalize(vec3(-0.42, 0.60, -0.55));
        vec3 light = vec3(0.026, 0.038, 0.085) * (0.6 + 0.4 * n.y) + vec3(0.26, 0.36, 0.62) * max(dot(n, moon), 0.0) * 0.26;
        light *= 0.3 + 0.7 * ao;
        light += glow_at(p, n, id < 1.5 ? 1.0 : 0.0) * (0.45 + 0.55 * ao) * (id > 1.5 && id < 3.5 ? 0.35 : 1.0);
        col = base * light * 1.5 + glow + vec3(0.25, 0.38, 0.65) * pow(1.0 - max(dot(n, -rd), 0.0), 4.0) * 0.22 * ao;
        col += shine * vec3(0.6, 0.75, 1.0) * pow(max(dot(n, normalize(moon - rd)), 0.0), 40.0) * 0.5 * ao;
        vec3 mist = mix(vec3(0.014, 0.030, 0.075), vec3(0.030, 0.055, 0.115), exp(-max(p.y, 0.0) * 0.7));
        col = mix(mist, col, exp(-pow(t * 0.050, 1.6)));
    }
    // a little light in the air around the ones that sound
    for (int i = 0; i < 12; i++) {
        float d = 1.2 + float(i) * 1.15;
        if (d > t) break;
        vec3 q = u_eye + rd * d;
        if (q.y > 2.4) break;
        vec2 c = floor(q.xz / CELL);
        if (!in_wood(c)) continue;
        vec2 at = place(c);
        float z = size(c);
        float e = length(q - vec3(at.x, 0.65 * z, at.y));
        col += hue(c) * light_of(age(c)) * 0.075 * exp(-e * 1.4) * exp(-d * 0.06);
    }
    // glow-worms
    for (int i = 0; i < 16; i++) {
        float k = float(i);
        vec3 q = vec3(hash(vec2(k, 1.0)) * 16.0 - 8.0 + sin(u_view.y * 0.7 + k) * 0.6, 0.5 + 1.8 * hash(vec2(k, 2.0)) + 0.25 * sin(u_view.y * 1.1 + k * 2.0), -18.0 * hash(vec2(k, 3.0)) + cos(u_view.y * 0.6 + k) * 0.6) - u_eye;
        float z = dot(q, f);
        if (z < 1.0 || z > t) continue;
        vec2 s = vec2(dot(q, r), dot(q, u)) / z * u_view.z - uv;
        float w = length(s) * z;
        col += vec3(0.75, 1.0, 0.35) * (smoothstep(0.045, 0.015, w) + 0.35 * exp(-w * 11.0)) * (0.35 + 0.65 * pow(0.5 + 0.5 * sin(u_view.y * 2.0 + k * 3.0), 2.0));
    }
    col *= 1.3;
    col = col * (2.51 * col + 0.03) / (col * (2.43 * col + 0.59) + 0.14);
    col = pow(clamp(col, 0.0, 1.0), vec3(1.0 / 2.2));
    col *= 1.0 - 0.16 * dot(uv * vec2(0.5, 0.8), uv * vec2(0.5, 0.8));
    gl_FragColor = vec4(col, 1.0);
}
