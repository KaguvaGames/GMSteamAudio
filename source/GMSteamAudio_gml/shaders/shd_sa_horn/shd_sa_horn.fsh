// A gramophone turns on a stage. Its horn sends the sound forwards, like a lamp: the golden rings are that beam, and the lamps along the edge
// of the stage show how loud it is where you sit. Worked out for every point of the picture: no models, no pictures.
precision highp float;
varying vec2 v_uv;
uniform vec4 u_view;     // aspect, seconds, lens, -
uniform vec3 u_eye;
uniform vec3 u_look;
uniform vec4 u_horn;     // the way it looks (radians, 0: at you), how narrow the beam is, its power, how loud you hear it (0..1)

float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
mat2 turn(float a) { float c = cos(a); float s = sin(a); return mat2(c, -s, s, c); }
float box(vec3 p, vec3 b, float r) { vec3 q = abs(p) - b + r; return length(max(q, 0.0)) + min(max(q.x, max(q.y, q.z)), 0.0) - r; }
float rod(vec3 p, vec3 a, vec3 b, float r) { vec3 q = p - a; vec3 d = b - a; return length(q - d * clamp(dot(q, d) / dot(d, d), 0.0, 1.0)) - r; }
float can(vec3 p, float r, float h) { vec2 d = vec2(length(p.xz) - r, abs(p.y) - h); return min(max(d.x, d.y), 0.0) + length(max(d, 0.0)); }
#define MOUTH vec3(0.0, 1.95, -0.30)

vec2 best;
vec3 inside;
void add(float d, float m, vec3 q) { if (d < best.x) { best = vec2(d, m); inside = q; } }
vec3 in_horn(vec3 p) { p.xz = turn(u_horn.x) * p.xz; return p; }        // the horn opens towards +z

void gramophone(vec3 w) {
    float near = length(w - vec3(0.0, 1.3, 0.0)) - 2.2;
    if (near > 0.4) { best.x = min(best.x, near); return; }
    vec3 p = in_horn(w);
    add(can(p - vec3(0.0, 0.08, 0.0), 1.45, 0.08) - 0.02, 3.0, p);
    add(length(vec2(length(p.xz) - 1.47, p.y - 0.08)) - 0.035, 4.0, p);
    // the box, its base and a brass edge
    add(box(p - vec3(0.0, 0.50, 0.0), vec3(0.74, 0.26, 0.74), 0.05), 3.0, p);
    add(box(p - vec3(0.0, 0.24, 0.0), vec3(0.84, 0.06, 0.84), 0.04), 3.0, p);
    add(box(p - vec3(0.0, 0.79, 0.0), vec3(0.80, 0.04, 0.80), 0.03), 3.0, p);
    vec3 a = vec3(abs(p.x), p.y, abs(p.z));
    add(length(a - vec3(0.76, 0.16, 0.76)) - 0.09, 4.0, p);
    add(length(vec2(length(vec2(abs(a.x - 0.0), p.y - 0.50)) - 0.13, a.z - 0.75)) - 0.018, 4.0, p);
    // the crank
    add(rod(p, vec3(0.70, 0.50, 0.15), vec3(1.02, 0.50, 0.15), 0.028), 4.0, p);
    vec3 k = p - vec3(1.02, 0.50, 0.15);
    k.yz = turn(u_view.y * 3.0) * k.yz;
    add(rod(k, vec3(0.0), vec3(0.0, 0.28, 0.0), 0.028), 4.0, p);
    add(rod(k, vec3(0.0, 0.28, 0.0), vec3(0.20, 0.28, 0.0), 0.045), 5.0, p);
    // the record and the arm
    vec3 q = p - vec3(0.0, 0.875, 0.12);
    add(can(q, 0.60, 0.022), 16.0, q);
    add(can(q - vec3(0.0, 0.04, 0.0), 0.03, 0.03), 4.0, p);
    add(can(p - vec3(0.0, 1.05, -0.62), 0.10, 0.24), 4.0, p);
    add(rod(p, vec3(0.0, 1.20, -0.62), vec3(0.34, 1.02, 0.02), 0.045), 4.0, p);
    add(can((p - vec3(0.36, 1.00, 0.06)).xzy, 0.11, 0.04), 4.0, p);
    // the horn: a pipe that grows into a flower
    add(rod(p, vec3(0.0, 1.20, -0.66), vec3(0.0, 1.66, -0.78), 0.060), 4.0, p);
    vec3 ax = normalize(vec3(0.0, 0.26, 1.0));
    vec3 h = p - vec3(0.0, 1.66, -0.80);
    float t = dot(h, ax);
    vec3 side = h - ax * t;
    float w2 = length(side);
    float u = clamp(t / 1.55, 0.0, 1.0);
    float an = atan(side.x, side.y);
    float petal = 0.5 + 0.5 * cos(an * 9.0);
    float wide = 0.06 + 0.20 * u + 0.62 * u * u * u * u * (1.0 + 0.10 * petal) + 0.028 * petal * u;
    add(max(abs(w2 - wide) * 0.55 - 0.010, max(-t, t - 1.50 - 0.07 * petal)), 15.0, vec3(an, u, w2 - wide));
}
vec2 map(vec3 p) {
    best = vec2(p.y, 1.0);
    inside = p;
    // the curtain at the back, and its sides
    float open = smoothstep(2.9, 5.2, abs(p.x));
    float z = p.z + 3.6 - 2.6 * open * open;
    float along = p.x + sign(p.x) * 2.6 * open * open;      // measured along the cloth, so that the folds are as wide at the sides
    float fold = 0.15 * sin(along * 5.2 + 0.5 * sin(along * 1.7)) + 0.03 * sin(along * 12.7 + p.y * 0.35) + 0.03 * sin(p.y * 1.3 + along);
    add((z + fold) * mix(0.55, 0.33, open), 6.0, vec3(p.x, p.y, fold));
    // the swag above
    float s = mod(p.x + 1.6, 3.2) - 1.6;
    float low = 5.15 - 0.85 * (1.0 - s * s / 2.56);
    float sw = max(abs(p.z + 1.6 + 0.16 * sin((p.y - low) * 9.0 + s * s * 2.0)) - 0.12, low - p.y);
    add(sw * 0.55, 7.0, vec3(s, p.y - low, 0.0));
    gramophone(p);
    // the lamps along the edge of the stage
    float n = clamp(floor(p.x / 0.62 + 0.5), -8.0, 8.0);
    vec3 b = p - vec3(n * 0.62, 0.0, 3.25);
    add(can(b - vec3(0.0, 0.07, 0.0), 0.13, 0.07), 4.0, b);
    add(length(b - vec3(0.0, 0.25, 0.0)) - 0.125, 18.0, vec3(n, 0.0, 0.0));
    return best;
}
vec3 normal(vec3 p) {
    vec2 e = vec2(0.003, -0.003);
    return normalize(e.xyy * map(p + e.xyy).x + e.yyx * map(p + e.yyx).x + e.yxy * map(p + e.yxy).x + e.xxx * map(p + e.xxx).x);
}
float shadow(vec3 p, vec3 l, float far) {
    float t = 0.10;
    float k = 1.0;
    for (int i = 0; i < 44; i++) {
        float d = map(p + l * t).x;
        k = min(k, 8.0 * d / t);
        t += clamp(d, 0.03, 0.5);
        if (k < 0.02 || t > far) break;
    }
    return clamp(k, 0.0, 1.0);
}
float lit_lamp(float n) { return smoothstep(0.0, 0.10, u_horn.w * 1.06 - abs(n) / 8.5); }
// how much of the horn's sound goes that way: the same sum as the directivity of the source
float pattern(float c) { return pow(abs(1.0 - u_horn.y + u_horn.y * c), u_horn.z); }
vec3 world(vec3 o, vec3 d) {        // what the brass mirrors: warm stage light, dark hall
    float up = d.y * 0.5 + 0.5;
    vec3 c = mix(vec3(0.16, 0.07, 0.04), vec3(0.30, 0.04, 0.05), smoothstep(0.2, 0.7, up));
    c += vec3(1.9, 1.5, 1.0) * smoothstep(0.90, 0.97, dot(d, normalize(vec3(-0.45, 0.75, 0.50))));
    c += vec3(0.5, 0.65, 1.2) * smoothstep(0.90, 0.98, dot(d, normalize(vec3(0.80, 0.45, 0.10))));
    c += vec3(1.3, 0.7, 0.25) * smoothstep(0.30, 0.0, abs(d.y + 0.18)) * smoothstep(0.3, 0.9, d.z) * (0.25 + u_horn.w);
    return c;
}
void main() {
    vec2 uv = (vec2(v_uv.x, 1.0 - v_uv.y) * 2.0 - 1.0) * vec2(u_view.x, 1.0);
    vec3 f = normalize(u_look - u_eye);
    vec3 r = normalize(cross(f, vec3(0.0, 1.0, 0.0)));
    vec3 u = cross(r, f);
    vec3 rd = normalize(f * u_view.z + r * uv.x + u * uv.y);
    float t = 0.4;
    vec2 m = vec2(0.0);
    vec3 p = u_eye;
    for (int i = 0; i < 130; i++) {
        p = u_eye + rd * t;
        m = map(p);
        if (m.x < 0.0008 * t) break;
        t += m.x;
        if (t > 30.0) break;
    }
    vec3 q = inside;
    float id = m.y;
    vec3 n = normal(p);
    vec3 base = vec3(0.5);
    vec3 glow = vec3(0.0);
    float shine = 0.1;
    float metal = 0.0;
    if (id < 1.5) {
        float row = floor(p.x / 0.42);
        float one = hash(vec2(row, floor((p.z + row * 1.7) / 2.6)));
        float gap = smoothstep(0.0, 0.03, (0.5 - abs(fract(p.x / 0.42) - 0.5)));
        base = mix(vec3(0.20, 0.095, 0.040), vec3(0.36, 0.18, 0.075), one * 0.6 + 0.4 * noise(vec2(p.x * 24.0, p.z * 1.6))) * (0.4 + 0.6 * gap);
        shine = 0.8;
    }
    else if (id < 3.5) { base = mix(vec3(0.16, 0.050, 0.025), vec3(0.34, 0.125, 0.050), noise(vec2(q.x * 2.5 + q.z * 2.5, q.y * 26.0 + noise(q.xz * 3.0) * 4.0))); shine = 1.5; }
    else if (id < 4.5) { base = vec3(1.0, 0.68, 0.26); metal = 1.0; }
    else if (id < 5.5) { base = vec3(0.05, 0.03, 0.03); shine = 1.4; }
    else if (id < 7.5) {
        base = vec3(0.42, 0.018, 0.030) * (0.75 + 0.5 * noise(vec2(p.x * 40.0, p.y * 5.0)) * 0.5);
        if (id > 6.5 && q.y < 0.14) base = vec3(0.80, 0.50, 0.14) * (0.5 + 0.5 * abs(sin(p.x * 40.0)));
        if (id < 6.5 && p.y < 0.42 && p.y > 0.14) base = vec3(0.75, 0.46, 0.14) * (0.7 + 0.3 * sin(p.x * 60.0));
        shine = 0.12;
    }
    else if (id < 15.5) {
        // the flower: dark blue outside with golden ribs, warm gold inside
        float rib = smoothstep(0.80, 1.0, cos(q.x * 9.0 + 3.14159));
        if (q.z < 0.0) { base = mix(vec3(0.95, 0.50, 0.17), vec3(0.95, 0.30, 0.08), 1.0 - q.y); metal = 0.9; glow = vec3(1.0, 0.30, 0.04) * (1.0 - q.y) * (0.10 + 0.4 * u_horn.w); }
        else { base = mix(vec3(0.030, 0.13, 0.22), vec3(1.0, 0.68, 0.26), max(rib, smoothstep(0.955, 0.97, q.y))); metal = max(rib, 0.35); shine = 1.4; }
    }
    else if (id < 16.5) {
        float l = length(q.xz);
        base = vec3(0.022) + 0.014 * sin(l * 330.0);
        float a = atan(q.z, q.x) + u_view.y * 5.0;
        if (l < 0.21) base = mix(vec3(0.72, 0.10, 0.08), vec3(0.95, 0.72, 0.30), step(0.0, sin(a * 2.0)) * step(0.10, l));
        shine = 1.0;
        float an = abs(sin(atan(q.z, q.x) - 0.6));
        glow = vec3(1.0, 0.8, 0.5) * pow(1.0 - an, 9.0) * 0.20 * step(0.21, l);
    }
    else { float k = lit_lamp(q.x); base = vec3(0.35, 0.26, 0.16); glow = mix(vec3(0.05, 0.03, 0.015), vec3(2.5, 1.4, 0.55), k); shine = 1.0; }
    // light: a big warm spot from the left, a cool one from the right, and the lamps below
    vec3 s1 = vec3(-4.2, 7.4, 4.6) - p;
    float l1 = length(s1);
    s1 /= l1;
    float spot = smoothstep(0.90, 0.965, dot(-s1, normalize(vec3(4.2, -6.9, -4.9))));
    vec3 s2 = normalize(vec3(5.5, 4.2, 0.5) - p);
    float ao = clamp(map(p + n * 0.10).x / 0.10, 0.0, 1.0) * 0.5 + clamp(map(p + n * 0.4).x / 0.4, 0.0, 1.0) * 0.5;
    vec3 light = vec3(0.050, 0.040, 0.060) * (0.4 + 0.6 * ao);
    light += vec3(1.0, 0.78, 0.50) * 2.5 * spot * max(dot(n, s1), 0.0) * shadow(p + n * 0.03, s1, l1);
    light += vec3(0.25, 0.38, 0.90) * 0.75 * max(dot(n, s2), 0.0) * ao;
    for (int i = -2; i <= 2; i++) {
        float x = float(i) * 2.2;
        float k = lit_lamp(float(i) * 3.5);
        vec3 l = vec3(x, 0.35, 3.1) - p;
        float d = length(l);
        light += vec3(1.0, 0.48, 0.15) * k * max(dot(n, l / d) * 0.8 + 0.2, 0.0) * 1.5 / (0.8 + d * d * 0.55) * (0.4 + 0.6 * ao);
    }
    vec3 rf = reflect(rd, n);
    if (p.z > 3.5 && id < 1.5) light *= exp(-(p.z - 3.5) * 1.6);
    vec3 col = base * light * (1.0 - 0.75 * metal) + glow;
    col += base * world(p, rf) * metal * (0.25 + 0.75 * ao) * 0.80;
    float fres = pow(1.0 - max(dot(n, -rd), 0.0), 4.0);
    col += shine * (vec3(1.0, 0.85, 0.65) * spot * pow(max(dot(rf, s1), 0.0), 60.0) * 0.9 + world(p, rf) * (0.04 + 0.30 * fres)) * ao;
    // the beam of sound, seen in the dust of the stage
    float near = 1.2;
    float far = min(t, 13.0);
    float st = (far - near) / 46.0;
    float jit = hash(uv * 311.0 + fract(u_view.y));
    vec3 beam = vec3(0.0);
    for (int i = 0; i < 46; i++) {
        vec3 w = u_eye + rd * (near + (float(i) + jit) * st);
        // the spotlight in the same dust
        vec3 v = normalize(w - vec3(-4.2, 7.4, 4.6));
        beam += vec3(1.0, 0.82, 0.6) * 0.030 * smoothstep(0.925, 0.975, dot(v, normalize(vec3(4.2, -6.9, -4.9)))) * (0.7 + 0.6 * noise(w.xy * 1.2 + u_view.y * 0.2));
        vec3 h = in_horn(w) - MOUTH;
        vec3 ax = normalize(vec3(0.0, 0.16, 1.0));
        float l = length(h);
        float c = dot(h, ax) / l;
        if (c < 0.0 || l < 0.75) continue;
        float close = smoothstep(0.6, 4.2, length(w - u_eye));     // no fog right before the eyes
        float pat = pow(c, 7.0);
        float ring = fract(l * 1.15 - u_view.y * 2.1);
        float k = smoothstep(0.55, 0.93, ring) * smoothstep(1.0, 0.95, ring);
        beam += mix(vec3(1.0, 0.36, 0.05), vec3(1.0, 0.56, 0.12), pat) * pat * close * (0.02 + k * 1.1) * exp(-l * 0.30) * smoothstep(0.75, 1.1, l);
    }
    col += beam * st * 0.50;
    for (int i = -8; i <= 8; i++) {
        vec3 w = vec3(float(i) * 0.62, 0.25, 3.25) - u_eye;
        float z = dot(w, f);
        vec2 s = (vec2(dot(w, r), dot(w, u)) / z * u_view.z - uv) * z;
        col += vec3(1.0, 0.42, 0.09) * lit_lamp(float(i)) * exp(-length(s) * 4.6) * 0.30;
    }
    col *= vec3(1.10, 0.90, 1.0);
    col = max(mix(vec3(dot(col, vec3(0.3, 0.6, 0.1))), col, 1.18), 0.0);
    col = col * (2.51 * col + 0.03) / (col * (2.43 * col + 0.59) + 0.14);
    col = pow(clamp(col, 0.0, 1.0), vec3(1.0 / 2.2));
    col *= 1.0 - 0.20 * dot(uv * vec2(0.5, 0.8), uv * vec2(0.5, 0.8));
    gl_FragColor = vec4(col, 1.0);
}
