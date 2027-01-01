// A bee flies round the head of a fox that wears headphones. The picture is a mirror: what is left in the picture is left in your headphones.
// Worked out for every point of the picture: no models, no pictures.
precision highp float;
varying vec2 v_uv;
uniform vec4 u_view;     // aspect, seconds, lens, -
uniform vec3 u_eye;
uniform vec3 u_look;
uniform vec4 u_bee;      // where the bee is, and which way it flies (radians)
uniform vec4 u_heard;    // how loud the left and the right ear hear, blink (1 = shut), happy (0..1)
uniform vec4 u_trail[16];// where it was, and how bright that still is

float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
mat2 turn(float a) { float c = cos(a); float s = sin(a); return mat2(c, -s, s, c); }
float ball(vec3 p, vec3 r) { float k = length(p / r); return k * (k - 1.0) / max(length(p / (r * r)), 0.0001); }
float rod(vec3 p, vec3 a, vec3 b, float r) { vec3 q = p - a; vec3 d = b - a; return length(q - d * clamp(dot(q, d) / dot(d, d), 0.0, 1.0)) - r; }
float cone(vec3 p, vec3 a, vec3 b, float r, float s) { vec3 q = p - a; vec3 d = b - a; float h = clamp(dot(q, d) / dot(d, d), 0.0, 1.0); return length(q - d * h) - mix(r, s, h); }
float can(vec3 p, float r, float h) { vec2 d = vec2(length(p.xz) - r, abs(p.y) - h); return min(max(d.x, d.y), 0.0) + length(max(d, 0.0)); }
float soft(float a, float b, float k) { float h = clamp(0.5 + 0.5 * (b - a) / k, 0.0, 1.0); return mix(b, a, h) - k * h * (1.0 - h); }

vec2 best;
vec3 inside;
void add(float d, float m, vec3 q) { if (d < best.x) { best = vec2(d, m); inside = q; } }

// the head is a ball of radius 1 around 0, 0, 0 and looks along +z
vec2 look_at() { vec3 d = u_bee.xyz; return clamp(d.xy / (length(d) + 1.2) * vec2(0.9, 0.8), vec2(-0.6), vec2(0.6)) * (d.z > -0.5 ? 1.0 : 0.45); }
vec3 in_head(vec3 p) {
    vec2 l = look_at();
    p.y += 0.02 * sin(u_view.y * 2.1);
    p.xz = turn(-l.x * 0.38) * p.xz;
    p.yz = turn(-l.y * 0.22) * p.yz;
    p.xy = turn(0.05 * sin(u_view.y * 1.05) + l.x * 0.10) * p.xy;
    return p;
}
void fox(vec3 w) {
    float near = length(w - vec3(0.0, -0.9, 0.0)) - 3.3;
    if (near > 0.4) { best.x = min(best.x, near); return; }
    vec3 p = in_head(w);
    vec3 a = vec3(abs(p.x), p.yz);
    float d = ball(p, vec3(1.06, 0.92, 0.95));
    d = soft(d, ball(a - vec3(0.58, -0.30, 0.22), vec3(0.50, 0.40, 0.52)), 0.25);         // cheeks
    d = soft(d, cone(p, vec3(0.0, -0.24, 0.70), vec3(0.0, -0.27, 1.34), 0.34, 0.15), 0.28);   // snout
    d = soft(d, ball(p - vec3(0.0, -0.52, 0.72), vec3(0.26, 0.15, 0.36)), 0.10);            // chin
    d = soft(d, cone(a, vec3(0.97, -0.42, 0.22), vec3(1.28, -0.56, 0.10), 0.14, 0.02), 0.20); // tufts
    d = soft(d, cone(a, vec3(0.92, -0.56, 0.24), vec3(1.10, -0.80, 0.16), 0.13, 0.02), 0.16);
    float mouth = length(vec2(length(vec2(a.x - 0.11, p.y + 0.38)) - 0.11, p.z - 1.14)) ;
    if (p.y < -0.38) d = max(d, 0.028 - max(mouth, 0.0) * step(p.y, -0.37) - step(0.3, a.x) * 9.0);
    // ears: the left one hears the left bee
    float hear = p.x < 0.0 ? u_heard.x : u_heard.y;
    vec3 e = a - vec3(0.62, 0.66, -0.05);
    e.xy = turn(0.30 + 0.10 * hear) * e.xy;
    float ear = ball(e - vec3(0.0, 0.34, 0.0), vec3(0.36, 0.80, 0.20));
    ear = max(ear, -ball(e - vec3(0.0, 0.34, 0.17), vec3(0.25, 0.64, 0.34)));
    d = soft(d, ear, 0.10);
    add(d * 0.85, 1.0, p);
    add(ball(p - vec3(0.0, -0.16, 1.43), vec3(0.135, 0.10, 0.10)), 2.0, p);
    // eyes
    vec3 o = a - vec3(0.40, 0.14, 0.76);
    add(ball(o, vec3(0.215, 0.265, 0.18)), 3.0, vec3(p.x < 0.0 ? -1.0 : 1.0, p.yz));
    // headphones
    vec3 h = vec3(p.x, p.y + 0.02, p.z + 0.06);
    add(max(length(vec2(length(h.xy * vec2(1.0, 0.96)) - 1.20, max(abs(h.z) - 0.10, 0.0))) - 0.055, -h.y + 0.1), 4.0, p);
    vec3 c = vec3(h.z, abs(h.x) - 1.14, h.y + 0.02);
    add(can(c, 0.37, 0.13) - 0.06, 5.0, vec3(p.x < 0.0 ? -1.0 : 1.0, length(c.xz), abs(h.x) - 1.14));
    add(can(c + vec3(0.0, 0.13, 0.0), 0.33, 0.10) - 0.08, 6.0, p);
    // shoulders, scarf
    vec3 s = w - vec3(0.0, -1.95, -0.25);
    float b = soft(ball(s - vec3(0.0, -0.45, 0.0), vec3(1.10, 1.60, 0.85)), rod(vec3(abs(s.x), s.yz), vec3(0.45, 0.25, 0.0), vec3(1.00, -2.2, 0.05), 0.40), 0.35);
    add(b, 7.0, s);
    float wob = 0.03 * sin(atan(s.z, s.x) * 9.0 + s.y * 6.0);
    add((length(vec2(length(s.xz * vec2(1.0, 1.12)) - 0.60, (s.y - 0.72) * 0.85)) - 0.27 - wob) * 0.8, 8.0, s);
}
void bee(vec3 w) {
    vec3 p = (w - u_bee.xyz) / 0.25;
    float near = length(p) - 2.1;
    if (near > 0.5) { best.x = min(best.x, near * 0.25); return; }
    p.xz = turn(u_bee.w) * p.xz;
    p.yz = turn(-0.25) * p.yz;
    float d = ball(p - vec3(0.0, 0.0, -0.25), vec3(0.72, 0.68, 0.95));
    add(d * 0.25, 10.0, p);
    add((length(p - vec3(0.0, 0.10, 0.78)) - 0.50) * 0.25, 11.0, p);
    vec3 a = vec3(abs(p.x), p.yz);
    add((length(a - vec3(0.22, 0.20, 1.14)) - 0.15) * 0.25, 12.0, p);
    add(rod(a, vec3(0.14, 0.50, 0.95), vec3(0.30, 0.95, 1.20), 0.030) * 0.25, 12.0, p);
    add((length(a - vec3(0.30, 0.97, 1.21)) - 0.075) * 0.25, 12.0, p);
    add(cone(p, vec3(0.0, 0.0, -1.1), vec3(0.0, -0.05, -1.45), 0.10, 0.0) * 0.25, 12.0, p);
    for (int i = 0; i < 2; i++) {
        vec3 q = a - vec3(0.18, 0.52, i == 0 ? 0.10 : -0.35);
        q.xy = turn(0.55 + 0.40 * sin(u_view.y * 60.0 + float(i))) * q.xy;
        add(ball(q - vec3(0.72, 0.0, -0.15), vec3(0.75, 0.035, i == 0 ? 0.42 : 0.30)) * 0.25, 13.0, p);
    }
}
vec2 map(vec3 p) {
    best = vec2(100.0, 0.0);
    fox(p);
    bee(p);
    return best;
}
vec3 normal(vec3 p) {
    vec2 e = vec2(0.003, -0.003);
    return normalize(e.xyy * map(p + e.xyy).x + e.yyx * map(p + e.yyx).x + e.yxy * map(p + e.yxy).x + e.xxx * map(p + e.xxx).x);
}
float shadow(vec3 p, vec3 l) {
    float t = 0.05;
    float k = 1.0;
    for (int i = 0; i < 24; i++) {
        float d = map(p + l * t).x;
        k = min(k, 10.0 * d / t);
        t += clamp(d, 0.03, 0.4);
        if (k < 0.02 || t > 5.0) break;
    }
    return clamp(k, 0.0, 1.0);
}
// a meadow in the evening, out of focus
vec3 meadow(vec3 d) {
    vec3 c = mix(vec3(1.0, 0.56, 0.30), vec3(0.22, 0.48, 0.95), smoothstep(-0.05, 0.60, d.y + 0.10 * d.x));
    float sun = length(d - normalize(vec3(0.62, 0.20, -1.0)));
    c += vec3(1.0, 0.62, 0.25) * (exp(-sun * 3.2) * 1.1 + smoothstep(0.14, 0.05, sun) * 1.5);
    float hills = 0.05 + 0.05 * sin(d.x * 3.0 + 0.5) + 0.03 * sin(d.x * 7.0 + 2.0);
    c = mix(c, mix(vec3(0.30, 0.46, 0.34), vec3(0.85, 0.66, 0.36), exp(-sun * 1.8)), smoothstep(hills + 0.05, hills - 0.05, d.y));
    float low = smoothstep(0.02, -0.12, d.y + 0.03 * sin(d.x * 5.0));
    c = mix(c, mix(vec3(0.20, 0.40, 0.10), vec3(0.62, 0.66, 0.16), noise(d.xy * vec2(5.0, 9.0))), low);
    for (int k = 0; k < 2; k++) {
        float z = k == 0 ? 11.0 : 6.0;
        vec2 q = d.xy * z + float(k) * 7.3;
        for (int i = 0; i < 4; i++) {
            vec2 o = floor(q) + vec2(mod(float(i), 2.0), floor(float(i) * 0.5)) - step(fract(q), vec2(0.5)) ;
            float h = hash(o + 3.0);
            vec2 at = o + 0.5 + (vec2(hash(o + 11.0), hash(o + 17.0)) - 0.5) * 0.7;
            at.x += 0.05 * sin(u_view.y * 0.8 + h * 20.0);
            float r = length(q - at);
            vec3 f = h < 0.35 ? vec3(1.0, 0.34, 0.42) : (h < 0.65 ? vec3(1.0, 0.86, 0.30) : vec3(0.85, 0.55, 1.0));
            float show = step(0.42, hash(o + 29.0)) * smoothstep(-0.02, -0.14, (at.y - float(k) * 7.3) / z);
            c = mix(c, f * (0.95 + 0.25 * smoothstep(0.20, 0.34, r)), show * smoothstep(0.38, 0.26, r) * 0.80);
        }
    }
    // spots of light
    vec2 q = d.xy * 7.0 + vec2(u_view.y * 0.05, 0.0);
    vec2 o = floor(q);
    float h = hash(o + 51.0);
    float r = length(fract(q) - 0.5 - 0.2 * (vec2(h, hash(o + 52.0)) - 0.5));
    c += vec3(1.0, 0.80, 0.45) * step(0.72, h) * smoothstep(0.26, 0.21, r) * 0.16 * (0.7 + 0.5 * smoothstep(0.1, 0.22, r)) * smoothstep(-0.05, 0.10, d.y);
    return c;
}
void main() {
    vec2 uv = (vec2(v_uv.x, 1.0 - v_uv.y) * 2.0 - 1.0) * vec2(u_view.x, 1.0);
    vec3 f = normalize(u_look - u_eye);
    vec3 r = normalize(cross(f, vec3(0.0, 1.0, 0.0)));
    vec3 u = cross(r, f);
    vec3 rd = normalize(f * u_view.z + r * uv.x + u * uv.y);
    float t = max(length(u_eye) - 4.3, 0.3);
    vec2 m = vec2(0.0);
    vec3 p = u_eye;
    bool hit = false;
    for (int i = 0; i < 110; i++) {
        p = u_eye + rd * t;
        m = map(p);
        if (m.x < 0.0008 * t) { hit = true; break; }
        t += m.x;
        if (t > 16.0) break;
    }
    vec3 col = meadow(rd);
    col = max(mix(vec3(dot(col, vec3(0.3, 0.6, 0.1))), col, 1.45), 0.0) * 0.36;
    if (hit) {
        vec3 q = inside;
        float id = m.y;
        vec3 n = normal(p);
        vec3 base = vec3(0.5);
        vec3 glow = vec3(0.0);
        float shine = 0.15;
        float fur = 0.0;
        if (id < 1.5) {
            float a = abs(q.x);
            float white = smoothstep(0.0, 0.10, -0.06 - q.y * 0.55 + (a - 0.42) * 0.55 - max(0.0, 0.35 - q.z) * 0.6);
            white = max(white, smoothstep(0.05, -0.05, q.y + 0.34) * smoothstep(0.2, 0.5, q.z));
            white = max(white, smoothstep(0.06, 0.0, length((q.xy - vec2(q.x < 0.0 ? -0.34 : 0.34, 0.50)) * vec2(1.0, 1.6)) - 0.07) * step(0.0, q.z));
            float strand = noise(vec2(atan(q.x, q.y) * 46.0, length(q.xy) * 9.0)) * 0.6 + noise(vec2(atan(q.x, q.y) * 95.0, length(q.xy) * 17.0)) * 0.4;
            base = mix(vec3(0.95, 0.27, 0.035), vec3(1.0, 0.94, 0.86), white) * (0.82 + 0.36 * strand);
            n = normalize(n + (strand - 0.5) * 0.28 * vec3(q.y, -q.x, 0.0));
            if (q.y > 0.60 && a > 0.20) {
                float hear = q.x < 0.0 ? u_heard.x : u_heard.y;
                vec3 e = vec3(a, q.yz) - vec3(0.62, 0.66, -0.05);
                e.xy = turn(0.30 + 0.10 * hear) * e.xy;
                base = mix(base, vec3(0.20, 0.08, 0.05), smoothstep(0.72, 0.95, e.y));
                base = mix(base, vec3(1.0, 0.66, 0.52) * (0.9 + 0.2 * strand), smoothstep(0.03, -0.01, ball(e - vec3(0.0, 0.34, 0.17), vec3(0.25, 0.64, 0.34))));
            }
            if (q.y < -0.30 && q.y > -0.55 && a < 0.28 && q.z > 1.0) base *= smoothstep(0.0, 0.035, abs(length(vec2(a - 0.11, q.y + 0.38)) - 0.11) + step(-0.37, q.y));
            base = mix(base, vec3(1.0, 0.45, 0.35), 0.35 * smoothstep(0.22, 0.05, length(vec2(a - 0.66, q.y + 0.22))) * step(0.2, q.z));
            fur = 1.0;
        }
        else if (id < 2.5) { base = vec3(0.045, 0.03, 0.035); shine = 2.2; }
        else if (id < 3.5) {
            vec2 l = look_at();
            vec2 e = vec2(length(vec2(0.0)), 0.0);
            vec3 w = in_head(p);
            e = vec2(w.x - 0.40 * q.x, w.y - 0.14);
            vec2 k = e - l * vec2(0.13, 0.13);
            float i_r = length(k * vec2(1.0, 0.92));
            base = vec3(0.98, 0.97, 0.94);
            base = mix(base, mix(vec3(0.95, 0.62, 0.10), vec3(0.45, 0.20, 0.03), smoothstep(0.06, 0.15, i_r)), smoothstep(0.158, 0.148, i_r));
            base = mix(base, vec3(0.02), smoothstep(0.100, 0.090, i_r));
            base *= 0.55 + 0.45 * smoothstep(0.24, 0.10, e.y);
            glow = vec3(1.0) * (smoothstep(0.050, 0.040, length(k - vec2(-0.055, 0.075))) + 0.6 * smoothstep(0.026, 0.018, length(k - vec2(0.055, -0.06))));
            float lid = mix(0.275, -0.30, u_heard.z) - 0.05 * u_heard.w;
            if (e.y > lid) { base = vec3(0.86, 0.30, 0.06); glow = vec3(0.0); }
            if (abs(e.y - lid) < 0.016) { base = vec3(0.10, 0.04, 0.03); glow = vec3(0.0); }
            shine = 1.2;
        }
        else if (id < 4.5) { base = vec3(0.055, 0.060, 0.085); shine = 1.0; }
        else if (id < 5.5) {
            float k = pow(max(q.x < 0.0 ? u_heard.x : u_heard.y, 0.001), 2.5);      // the louder ear stands out
            float ring = smoothstep(0.035, 0.0, abs(q.y - 0.27) - 0.02) + 0.8 * smoothstep(0.02, 0.0, q.y - 0.12);
            base = vec3(0.08, 0.10, 0.15);
            vec3 c = q.x < 0.0 ? vec3(0.10, 0.75, 1.0) : vec3(1.0, 0.30, 0.62);
            glow = c * (ring * (0.35 + 3.2 * k) + (0.05 + 1.5 * k * k) * smoothstep(0.24, 0.38, q.y) + 0.5 * k);
            shine = 1.3;
        }
        else if (id < 6.5) { float k = pow(max(q.x < 0.0 ? u_heard.x : u_heard.y, 0.001), 2.5); base = vec3(0.10, 0.10, 0.12); glow = (q.x < 0.0 ? vec3(0.10, 0.75, 1.0) : vec3(1.0, 0.30, 0.62)) * (0.04 + 1.6 * k * k); }
        else if (id < 7.5) { base = mix(vec3(0.95, 0.27, 0.035), vec3(1.0, 0.94, 0.86), smoothstep(0.42, 0.30, abs(q.x)) * step(0.0, q.z)); fur = 1.0; }
        else if (id < 8.5) { float s = sin(atan(q.z, q.x) * 26.0 + q.y * 14.0); base = mix(vec3(0.07, 0.42, 0.42), vec3(0.11, 0.58, 0.54), 0.5 + 0.5 * s); n = normalize(n + 0.12 * s * vec3(n.z, 0.0, -n.x)); }
        else if (id < 10.5) { base = mix(vec3(1.0, 0.70, 0.08), vec3(0.07, 0.045, 0.03), smoothstep(-0.15, 0.15, sin(q.z * 6.6 + 0.8))) * (0.85 + 0.3 * noise(q.xy * 22.0)); fur = 1.2; }
        else if (id < 11.5) { base = vec3(1.0, 0.76, 0.16); fur = 1.2; }
        else if (id < 12.5) { base = vec3(0.03, 0.025, 0.03); shine = 2.0; }
        else { base = vec3(0.85, 0.93, 1.0); glow = vec3(0.22, 0.26, 0.30); shine = 1.4; }
        vec3 sun = normalize(vec3(0.55, 0.50, -0.55));
        vec3 key = normalize(vec3(-0.45, 0.62, 0.80));
        float ao = clamp(map(p + n * 0.08).x / 0.08, 0.0, 1.0) * 0.5 + clamp(map(p + n * 0.3).x / 0.3, 0.0, 1.0) * 0.5;
        float wrap = max(dot(n, key) * 0.75 + 0.25, 0.0);
        vec3 light = mix(vec3(0.30, 0.27, 0.14), vec3(0.36, 0.46, 0.66), 0.5 + 0.5 * n.y) * (0.35 + 0.65 * ao) * 0.75;
        light += vec3(1.0, 0.84, 0.66) * wrap * (0.35 + 0.65 * shadow(p + n * 0.03, key)) * 1.05;
        light += vec3(1.0, 0.58, 0.22) * max(dot(n, sun), 0.0) * 1.6 * (0.3 + 0.7 * ao);
        vec3 b = u_bee.xyz - p;
        light += vec3(1.0, 0.72, 0.20) * max(dot(n, normalize(b)) * 0.7 + 0.3, 0.0) * 0.50 / (0.25 + dot(b, b)) * step(id, 9.0);
        float rim = pow(1.0 - max(dot(n, -rd), 0.0), 3.0);
        col = base * light * 0.66 + glow;
        col += vec3(1.0, 0.66, 0.30) * rim * smoothstep(-0.3, 0.8, dot(n, sun)) * (0.55 + 0.75 * fur) * ao;
        col += shine * vec3(1.0, 0.92, 0.80) * (pow(max(dot(n, normalize(key - rd)), 0.0), 70.0) * 0.75 + 0.18 * rim);
    }
    // the way the bee came, and its buzz as thin rings
    for (int i = 0; i < 16; i++) {
        vec3 q = u_trail[i].xyz - u_eye;
        float z = dot(q, f);
        if (z < 0.3 || z > t + 0.05) continue;
        vec2 s = (vec2(dot(q, r), dot(q, u)) / z * u_view.z - uv) * z;
        col += vec3(1.0, 0.74, 0.22) * u_trail[i].w * (smoothstep(0.060, 0.020, length(s)) * 0.9 + exp(-length(s) * 9.0) * 0.16);
    }
    vec3 o = u_bee.xyz - u_eye;
    float along = dot(o, rd);
    float d = sqrt(max(dot(o, o) - along * along, 0.0));
    if (along < t + 0.3) {
        for (int i = 0; i < 3; i++) {
            float k = fract(u_view.y * 1.5 + float(i) / 3.0);
            float e = d - 0.35 - k * 0.95;
            col += vec3(1.0, 0.80, 0.32) * exp(-e * e * 1500.0) * (1.0 - k) * (1.0 - k) * 0.55;
        }
        col += vec3(1.0, 0.70, 0.20) * exp(-d * 4.0) * 0.16;
    }
    col = max(mix(vec3(dot(col, vec3(0.3, 0.6, 0.1))), col, 1.15), 0.0);
    col = col * (2.51 * col + 0.03) / (col * (2.43 * col + 0.59) + 0.14);
    col = pow(clamp(col, 0.0, 1.0), vec3(1.0 / 2.2));
    col *= 1.0 - 0.16 * dot(uv * vec2(0.5, 0.8), uv * vec2(0.5, 0.8));
    gl_FragColor = vec4(col, 1.0);
}
