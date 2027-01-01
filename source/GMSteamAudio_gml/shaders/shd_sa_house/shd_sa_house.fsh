// The demo's house, cut open and seen from above, worked out for every point of the picture: no models, no pictures. The rings on the floor
// are the sound on its way: u_way holds how far each spot is from each sound, measured round the corners (scr_sa_house makes it).
precision highp float;
varying vec2 v_uv;
uniform vec4 u_view;     // aspect, seconds, camera sideways, camera nearer
uniform vec4 u_who;      // the fox: x, z, the way it looks (radians), walking (steps)
uniform vec4 u_door;     // how far the door is open (0..1), waves drawn (0..1), when the cat last meowed (seconds ago), the cat's mouth
uniform vec4 u_heard;    // how loud the fox hears: music, water, cat, rain
uniform vec4 u_beat;     // seconds since the music began, seconds per beat, size of the way picture in cells x, y
uniform vec4 u_eye;      // another camera: where it is, and how much of it (0: the one above)
uniform vec3 u_look;     // ... and where it looks
uniform sampler2D u_way;

float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
mat2 turn(float a) { float c = cos(a); float s = sin(a); return mat2(c, -s, s, c); }
float box(vec3 p, vec3 b, float r) { vec3 q = abs(p) - b + r; return length(max(q, 0.0)) + min(max(q.x, max(q.y, q.z)), 0.0) - r; }
float box2(vec2 p, vec2 a, vec2 b) { vec2 q = abs(p - (a + b) * 0.5) - (b - a) * 0.5; return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0); }
float ball(vec3 p, vec3 r) { float k = length(p / r); return k * (k - 1.0) / max(length(p / (r * r)), 0.0001); }
float rod(vec3 p, vec3 a, vec3 b, float r) { vec3 q = p - a; vec3 d = b - a; return length(q - d * clamp(dot(q, d) / dot(d, d), 0.0, 1.0)) - r; }
float can(vec3 p, float r, float h) { vec2 d = vec2(length(p.xz) - r, abs(p.y) - h); return min(max(d.x, d.y), 0.0) + length(max(d, 0.0)); }
float soft(float a, float b, float k) { float h = max(k - abs(a - b), 0.0) / k; return min(a, b) - h * h * k * 0.25; }

#define TOP 1.35
vec2 best;
void add(float d, float m) { if (d < best.x) best = vec2(d, m); }

// The walls from above: 20 cm thick, with their doorways. The same numbers are in scr_sa_house
float walls2(vec2 p) {
    float d = abs(box2(p, vec2(-0.1, -0.1), vec2(14.1, 9.1))) - 0.1;
    d = min(d, box2(p, vec2(5.9, 0.0), vec2(6.1, 2.4)));
    d = min(d, box2(p, vec2(5.9, 3.6), vec2(6.1, 6.0)));
    d = min(d, box2(p, vec2(5.9, 7.4), vec2(6.1, 9.0)));
    d = min(d, box2(p, vec2(7.9, 0.0), vec2(8.1, 1.4)));
    d = min(d, box2(p, vec2(7.9, 2.8), vec2(8.1, 6.0)));
    d = min(d, box2(p, vec2(7.9, 7.4), vec2(8.1, 9.0)));
    d = min(d, box2(p, vec2(0.0, 4.4), vec2(5.9, 4.6)));
    d = min(d, box2(p, vec2(8.1, 4.4), vec2(14.0, 4.6)));
    return d;
}

// materials: 1 floor, 2 wall, 3 wood, 4 brass, 5 dark, 6 cloth, 7 stone, 8 water, 9 leaves, 10 pot, 11 fox orange, 12 white, 13 cat, 14 books,
// 15 headphones, 16 record, 17 grass, 18 lamp, 19 cushion, 20 glass, 21 pink, 22 scarf
void music_room(vec3 p) {
    // the gramophone on its round table
    vec3 q = p - vec3(1.7, 0.0, 1.5);
    if (length(q.xz) < 1.6) {
        add(can(q - vec3(0.0, 0.72, 0.0), 0.62, 0.035), 3.0);
        add(can(q - vec3(0.0, 0.36, 0.0), 0.09 + 0.12 * smoothstep(0.45, 0.0, q.y), 0.36), 3.0);
        add(box(q - vec3(0.0, 0.87, 0.0), vec3(0.34, 0.12, 0.30), 0.03), 3.0);
        add(can(q - vec3(0.0, 1.01, 0.0), 0.25, 0.012), 16.0);
        vec3 h = q - vec3(-0.18, 1.12, -0.16);
        add(rod(q, vec3(-0.30, 0.95, -0.22), vec3(-0.28, 1.35, -0.22), 0.035), 4.0);
        // the horn opens towards the room
        vec3 a = normalize(vec3(0.62, 0.34, 0.62));
        h = q - vec3(-0.28, 1.35, -0.22);
        float t = dot(h, a);
        float w = length(h - a * t);
        float u = clamp(t / 0.95, 0.0, 1.0);
        float petal = 0.03 * sin(atan(dot(h, normalize(vec3(-1.0, 0.0, 1.0))), dot(h, normalize(cross(a, vec3(-1.0, 0.0, 1.0))))) * 8.0) * u * u;
        float wide = 0.04 + 0.12 * u + 0.36 * u * u * u + petal;
        add(max(abs(w - wide) * 0.6 - 0.012, max(-t, t - 0.95)), 4.0);
    }
    // an armchair, a lamp, a piano against the wall
    q = p - vec3(4.45, 0.0, 0.95);
    if (length(q.xz) < 1.3) {
        q.xz = turn(-0.6) * q.xz;
        add(box(q - vec3(0.0, 0.28, 0.05), vec3(0.50, 0.18, 0.44), 0.09), 6.0);
        add(box(q - vec3(0.0, 0.62, -0.38), vec3(0.50, 0.45, 0.13), 0.11), 6.0);
        add(box(vec3(abs(q.x) - 0.50, q.y - 0.42, q.z), vec3(0.12, 0.26, 0.44), 0.10), 6.0);
        add(box(q - vec3(0.0, 0.52, 0.10), vec3(0.36, 0.08, 0.32), 0.07), 19.0);
    }
    q = p - vec3(0.55, 0.0, 3.3);
    if (length(q.xz) < 1.3) {
        add(box(q - vec3(-0.12, 0.60, 0.0), vec3(0.26, 0.60, 0.78), 0.03), 5.0);
        add(box(q - vec3(0.24, 0.68, 0.0), vec3(0.18, 0.05, 0.72), 0.02), 12.0);
        add(box(q - vec3(0.30, 0.61, 0.0), vec3(0.16, 0.04, 0.78), 0.02), 5.0);
        add(can(q - vec3(0.95, 0.42, 0.0), 0.24, 0.05), 6.0);
        add(can(q - vec3(0.95, 0.20, 0.0), 0.05, 0.20), 5.0);
    }
    q = p - vec3(5.45, 0.0, 4.0);
    add(can(q - vec3(0.0, 0.65, 0.0), 0.02, 0.65), 4.0);
    add(can(q - vec3(0.0, 0.02, 0.0), 0.16, 0.02), 4.0);
    add(max(abs(length(q.xz) - 0.25 + 0.22 * (q.y - 1.15)) - 0.01, abs(q.y - 1.25) - 0.16) * 0.8, 18.0);
}
void library(vec3 p) {
    // shelves full of books along the back wall and the left one, a carpet, a desk
    vec3 q = p - vec3(2.9, 0.0, 4.80);
    float d = box(q - vec3(0.0, 0.62, 0.0), vec3(2.65, 0.62, 0.20), 0.01);
    float in_y = mod(q.y - 0.04, 0.40) - 0.20;
    float in_x = mod(q.x + 2.65, 0.883) - 0.4415;
    d = max(d, -box(vec3(in_x, in_y, q.z - 0.12), vec3(0.415, 0.172, 0.24), 0.0));
    add(d, 3.0);
    float bx = floor(q.x / 0.062);
    float tall = 0.10 + 0.055 * hash(vec2(bx, floor((q.y - 0.04) / 0.40)));
    if (abs(in_x) < 0.42) add(max(box(vec3(mod(q.x, 0.062) - 0.031, in_y + 0.17 - tall, q.z + 0.01), vec3(0.027, tall, 0.13), 0.006), abs(q.x) - 2.6) * 0.7, 14.0);
    q = p - vec3(2.6, 0.0, 7.35);
    if (length(q.xz) < 1.7) {
        add(box(q - vec3(0.0, 0.70, 0.0), vec3(0.85, 0.035, 0.42), 0.015), 3.0);
        add(box(vec3(abs(q.x) - 0.68, q.y - 0.34, q.z), vec3(0.13, 0.34, 0.36), 0.02), 3.0);
        add(box(q - vec3(0.12, 0.765, 0.04), vec3(0.24, 0.022, 0.16), 0.01), 12.0);
        add(rod(q, vec3(-0.55, 0.74, -0.14), vec3(-0.50, 1.05, -0.10), 0.015), 4.0);
        add(ball(q - vec3(-0.42, 1.06, -0.06), vec3(0.17, 0.09, 0.12)), 18.0);
        add(box(q - vec3(0.05, 0.42, 0.72), vec3(0.24, 0.05, 0.22), 0.04), 19.0);
        add(box(q - vec3(0.05, 0.70, 0.93), vec3(0.24, 0.30, 0.03), 0.03), 3.0);
    }
    q = p - vec3(4.9, 0.0, 8.3);
    add(ball(q - vec3(0.0, 0.20, 0.0), vec3(0.42, 0.24, 0.40)), 6.0);
}
void garden(vec3 p) {
    vec3 q = p - vec3(11.1, 0.0, 2.25);
    float r = length(q.xz);
    // the fountain
    if (r < 1.7) {
        float a = atan(q.z, q.x);
        float ring = max(abs(r - 1.12) - 0.10 , abs(q.y - 0.22) - 0.22);
        add(ring - 0.02, 7.0);
        add(max(r - 1.05, abs(q.y - 0.14) - 0.16 - 0.012 * sin(r * 26.0 - u_view.y * 9.0) * exp(-r * 0.9)) * 0.8, 8.0);
        add(can(q - vec3(0.0, 0.45, 0.0), 0.10 + 0.05 * cos(q.y * 9.0), 0.45), 7.0);
        float bowl = max(length(q - vec3(0.0, 1.32, 0.0)) - 0.62, q.y - 0.98);
        add(max(bowl, -(length(q - vec3(0.0, 1.37, 0.0)) - 0.60)) * 0.9, 7.0);
        add(can(q - vec3(0.0, 0.93, 0.0), 0.42, 0.015), 8.0);
        // water runs over the edge in thin threads
        float n = floor(a * 11.0 / 6.2832 + 0.5);
        float b = n * 6.2832 / 11.0;
        vec2 o = vec2(cos(b), sin(b));
        float fall = clamp((0.95 - q.y) / 0.68, 0.0, 1.0);
        float at = 0.47 + 0.30 * sqrt(fall);
        float wob = 0.6 + 0.4 * sin(q.y * 26.0 + u_view.y * 16.0 + n * 2.0);
        add(max(length(vec2(dot(q.xz, o) - at, dot(q.xz, vec2(-o.y, o.x)))) - 0.022 * wob, abs(q.y - 0.62) - 0.34) * 0.7, 8.0);
        add(ball(q - vec3(0.0, 1.05 + 0.05 * sin(u_view.y * 7.0), 0.0), vec3(0.06, 0.16, 0.06)), 8.0);
    }
    // four pots with round bushes
    q = vec3(abs(p.x - 11.05) - 2.38, p.y, abs(p.z - 2.25) - 1.68);
    if (length(q.xz) < 0.9) {
        add(can(q - vec3(0.0, 0.18, 0.0), 0.19 + 0.10 * (q.y - 0.18), 0.18), 10.0);
        float leaf = 0.05 * sin(q.x * 27.0 + p.x) * sin(q.y * 25.0) * sin(q.z * 26.0 + p.z);
        add((ball(q - vec3(0.0, 0.70, 0.0), vec3(0.42, 0.44, 0.42)) + leaf) * 0.7, 9.0);
    }
}
void hall(vec3 p) {
    // a stone hall: columns, an old chest, a rug of light
    vec3 q = vec3(abs(p.x - 11.05) - 1.55, p.y, abs(p.z - 6.8) - 1.35);
    if (length(q.xz) < 0.8) {
        float a = atan(q.z, q.x);
        add(can(q - vec3(0.0, 0.62, 0.0), 0.20 + 0.012 * cos(a * 10.0), 0.62), 7.0);
        add(box(q - vec3(0.0, 0.07, 0.0), vec3(0.32, 0.07, 0.32), 0.02), 7.0);
        add(box(q - vec3(0.0, 1.27, 0.0), vec3(0.30, 0.06, 0.30), 0.02), 7.0);
    }
    // the cat on its cushion
    q = p - vec3(11.95, 0.0, 6.75);
    if (length(q.xz) < 1.2) {
        q.xz = turn(0.45) * q.xz;
        q /= 1.35;
        add(ball(q - vec3(0.0, 0.10, 0.0), vec3(0.50, 0.13, 0.46)), 19.0);
        float d = ball(q - vec3(0.0, 0.42, -0.04), vec3(0.21, 0.29, 0.23));
        d = soft(d, length(q - vec3(0.0, 0.79, 0.07)) - 0.185, 0.07);
        d = soft(d, rod(vec3(abs(q.x), q.yz), vec3(0.08, 0.38, 0.13), vec3(0.07, 0.19, 0.20), 0.05), 0.04);
        vec3 e = vec3(abs(q.x) - 0.10, q.y - 0.96, q.z - 0.05);
        d = soft(d, max(dot(vec3(abs(e.x), e.y, abs(e.z)), vec3(0.80, 0.42, 0.42)) - 0.055, -e.y - 0.08), 0.03);
        d = min(d, max(abs(length(q.xz - vec2(0.12, -0.08)) - 0.30) - 0.045, length(vec2(length(q.xz - vec2(0.12, -0.08)) - 0.30, q.y - 0.23)) - 0.05));
        add(d * 1.1, 13.0);
        float face = length(vec3(abs(q.x) - 0.075, q.y - 0.82, q.z - 0.235)) - 0.034;
        add(face, 18.0);
        add(ball(q - vec3(0.0, 0.725, 0.245), vec3(0.035, 0.010 + 0.045 * u_door.w, 0.03)), 21.0);
    }
    q = p - vec3(13.4, 0.0, 5.15);
    add(box(q - vec3(0.0, 0.26, 0.0), vec3(0.42, 0.26, 0.28), 0.03), 3.0);
    add(box(q - vec3(0.0, 0.53, 0.0), vec3(0.44, 0.07, 0.30), 0.05), 4.0);
}
void fox(vec3 p) {
    vec3 q = p - vec3(u_who.x, 0.0, u_who.y);
    float near = length(q.xz) - 1.0;
    if (near > 0.3) { add(near, 11.0); return; }
    q.xz = turn(u_who.z) * q.xz;      // it looks along +z
    q /= 1.6;
    float s = sin(u_who.w * 6.2832);
    q.y -= 0.025 * abs(s);
    float d = ball(q - vec3(0.0, 0.36, 0.0), vec3(0.19, 0.25, 0.17));
    d = soft(d, rod(q, vec3(0.08, 0.20, 0.0), vec3(0.09, 0.05, 0.13 * s), 0.062), 0.05);
    d = soft(d, rod(q, vec3(-0.08, 0.20, 0.0), vec3(-0.09, 0.05, -0.13 * s), 0.062), 0.05);
    d = soft(d, rod(vec3(abs(q.x), q.yz), vec3(0.15, 0.45, 0.02), vec3(0.23, 0.28, 0.08 + 0.05 * s * sign(q.x)), 0.048), 0.04);
    // head, snout, ears
    vec3 h = q - vec3(0.0, 0.75, 0.02);
    d = soft(d, ball(h, vec3(0.225, 0.19, 0.20)), 0.05);
    d = soft(d, ball(h - vec3(0.0, -0.055, 0.19), vec3(0.075, 0.065, 0.13)), 0.07);
    vec3 e = vec3(abs(h.x) - 0.13, h.y - 0.21, h.z);
    d = soft(d, max(dot(vec3(abs(e.x), e.y, abs(e.z)), vec3(0.72, 0.38, 0.58)) - 0.065, -e.y - 0.1), 0.03);
    // the tail, white at its end
    float w = 0.12 * sin(u_view.y * 3.0);
    d = soft(d, rod(q, vec3(0.0, 0.26, -0.15), vec3(w, 0.36, -0.42), 0.085), 0.06);
    d = soft(d, ball(q - vec3(w * 1.4, 0.48, -0.52), vec3(0.10, 0.17, 0.11)), 0.10);
    float m = 11.0;
    if (h.z > 0.08 && h.y < -0.03 && q.y > 0.55) m = 12.0;
    if (q.y > 0.50 && q.z < -0.40) m = 12.0;
    if (q.z > 0.10 && q.y < 0.50 && abs(q.x) < 0.11) m = 12.0;
    if (q.y < 0.13) m = 5.0;
    add(d * 1.3, m);
    add(length(h - vec3(0.0, -0.045, 0.325)) - 0.028, 5.0);
    add(length(vec3(abs(h.x) - 0.085, h.y - 0.02, h.z - 0.185)) - 0.027, 5.0);
    float sc = length(vec2(length(q.xz) - 0.145, q.y - 0.575)) - 0.045;
    add(sc, 22.0);
    // the headphones
    add(max(length(vec2(length(h.xy) - 0.245, h.z + 0.0)) - 0.024, -h.y), 5.0);
    add(can(vec3(h.z, abs(h.x) - 0.235, h.y + 0.01), 0.085, 0.045) - 0.015, 15.0);
}

vec2 map(vec3 p) {
    best = vec2(p.y, 1.0);
    float w = walls2(p.xz);
    float low = p.z > 8.95 && p.z < 9.3 ? 0.42 : TOP;       // the wall in front is cut lower, or it would hide the rooms
    float wall = max(w, p.y - low);
    // the library's window
    vec3 g = p - vec3(-0.1, 0.95, 7.0);
    float hole = box(g, vec3(0.3, 0.40, 0.85), 0.0);
    wall = max(wall, -hole);
    add(wall, 2.0);
    if (hole < 0.5) {
        add(box(g, vec3(0.012, 0.40, 0.85), 0.0), 20.0);
        add(box(g, vec3(0.05, 0.40, 0.025), 0.0), 3.0);
        add(box(g + vec3(0.0, 0.42, 0.0), vec3(0.16, 0.03, 0.92), 0.01), 3.0);
    }
    // the ground outside lies lower
    float house = box2(p.xz, vec2(-0.2), vec2(14.2, 9.2));
    if (house > 0.0) { best.x = min(max(p.y + 0.35, 0.0), max(house, 0.02) + max(p.y, 0.0)); best.y = 17.0; if (wall < best.x) best = vec2(wall, 2.0); }
    // the door and its frame
    vec3 q = p - vec3(6.0, 0.0, 2.4);
    add(max(box(vec3(p.x - 6.0, p.y - 0.68, abs(p.z - 3.0) - 0.62), vec3(0.14, 0.68, 0.05), 0.01), -1.0), 3.0);
    q.xz = turn(u_door.x * 1.5) * q.xz;
    add(box(q - vec3(0.0, 0.66, 0.60), vec3(0.035, 0.65, 0.58), 0.01), 3.0);
    add(length(vec3(abs(q.x) - 0.075, q.y - 0.66, q.z - 1.05)) - 0.045, 4.0);
    // each room only when the point is in it, else how far away it is
    float a = box2(p.xz, vec2(0.0), vec2(5.9, 4.4));
    float b = box2(p.xz, vec2(0.0, 4.6), vec2(5.9, 9.0));
    float c = box2(p.xz, vec2(8.1, 0.0), vec2(14.0, 4.4));
    float d = box2(p.xz, vec2(8.1, 4.6), vec2(14.0, 9.0));
    if (a < 0.15) music_room(p); else best.x = min(best.x, a);
    if (b < 0.15) library(p); else best.x = min(best.x, b);
    if (c < 0.15) garden(p); else best.x = min(best.x, c);
    if (d < 0.15) hall(p); else best.x = min(best.x, d);
    fox(p);
    return best;
}
vec3 normal(vec3 p) {
    vec2 e = vec2(0.004, -0.004);
    return normalize(e.xyy * map(p + e.xyy).x + e.yyx * map(p + e.yyx).x + e.yxy * map(p + e.yxy).x + e.xxx * map(p + e.xxx).x);
}
float shadow(vec3 p, vec3 l, float far) {
    float t = 0.06;
    float k = 1.0;
    for (int i = 0; i < 18; i++) {
        float d = map(p + l * t).x;
        k = min(k, 9.0 * d / t);
        t += clamp(d, 0.05, 0.6);
        if (k < 0.02 || t > far) break;
    }
    return clamp(k, 0.0, 1.0);
}

vec3 planks(vec2 p, vec3 a, vec3 b) {
    float row = floor(p.y / 0.22);
    float x = p.x + hash(vec2(row, 3.0)) * 3.0;
    float one = hash(vec2(row, floor(x / 1.6)));
    float gap = smoothstep(0.0, 0.012, abs(fract(p.y / 0.22) - 0.5) * 0.22 * -1.0 + 0.11) * smoothstep(0.0, 0.012, min(fract(x / 1.6), 1.0 - fract(x / 1.6)) * 1.6);
    return mix(a, b, one * 0.7 + 0.3 * noise(vec2(x * 3.0, p.y * 40.0))) * (0.45 + 0.55 * gap);
}
vec3 rug(vec2 p, vec2 half_size, vec3 base, vec3 a, vec3 b, vec3 under) {
    vec2 q = half_size - abs(p);
    float e = min(q.x, q.y);
    if (e < 0.0) return under;
    vec3 c = base;
    if (e < 0.24 && e > 0.09) c = mix(a, b, step(0.5, fract((q.x + q.y) * 3.2)));
    if (e > 0.28) { vec2 r = abs(fract(p * 1.25) - 0.5); float k = r.x + r.y; c = mix(base, a, smoothstep(0.02, 0.0, abs(k - 0.36) - 0.03)); c = mix(c, b, step(k, 0.15)); }
    return c * (0.85 + 0.25 * noise(p * 60.0));
}
vec3 floor_colour(vec2 p) {
    if (p.x < 6.0 && p.y < 4.5) return rug((p - vec2(2.7, 2.2)) , vec2(1.75, 1.35), vec3(0.34, 0.05, 0.06), vec3(0.75, 0.50, 0.18), vec3(0.09, 0.12, 0.26), planks(p, vec3(0.30, 0.15, 0.07), vec3(0.46, 0.26, 0.12)));
    if (p.x < 6.0) return rug(p - vec2(2.8, 7.2), vec2(2.1, 1.35), vec3(0.06, 0.20, 0.17), vec3(0.62, 0.50, 0.26), vec3(0.26, 0.07, 0.09), planks(p.yx, vec3(0.17, 0.09, 0.05), vec3(0.29, 0.16, 0.09)));
    if (p.x < 8.0) return rug(p - vec2(7.0, 4.5), vec2(0.62, 4.1), vec3(0.10, 0.10, 0.27), vec3(0.72, 0.52, 0.22), vec3(0.42, 0.10, 0.12), planks(p.yx, vec3(0.28, 0.17, 0.09), vec3(0.40, 0.25, 0.14)));
    if (p.y < 4.5) {
        vec2 k = p * 2.2;
        vec2 f = abs(fract(k) - 0.5);
        float g = smoothstep(0.49, 0.46, max(f.x, f.y));
        float o = mod(floor(k.x) + floor(k.y), 2.0);
        return mix(vec3(0.10, 0.16, 0.15), mix(vec3(0.52, 0.62, 0.56), vec3(0.16, 0.38, 0.36), o) * (0.85 + 0.2 * hash(floor(k))), g);
    }
    vec2 s = p * 1.15;
    vec2 f = abs(fract(s) - 0.5);
    return vec3(0.40, 0.41, 0.46) * (0.65 + 0.35 * hash(floor(s) + 7.0)) * (0.4 + 0.6 * smoothstep(0.5, 0.47, max(f.x, f.y))) * (0.8 + 0.3 * noise(p * 9.0));
}

// How far this spot is from sound number `which`, round the corners. x: metres, y: 1 = the way leads through the door, z: 1 = known
vec3 way(vec2 p, float which) {
#ifdef PREVIEW
    return vec3(length(p - (which < 0.5 ? vec2(1.7, 1.5) : (which < 1.5 ? vec2(11.1, 2.25) : vec2(11.95, 6.75)))), 0.0, 1.0);
#else
    vec2 n = vec2(u_beat.z, u_beat.w / 3.0);
    vec2 c = p / vec2(14.0, 9.0) * n - 0.5;
    vec2 i = floor(c);
    vec2 f = c - i;
    vec3 sum = vec3(0.0);
    float all = 0.0;
    for (int k = 0; k < 4; k++) {
        vec2 o = vec2(mod(float(k), 2.0), floor(float(k) * 0.5));
        vec2 at = clamp(i + o, vec2(0.0), n - 1.0);
        vec4 t = texture2D(u_way, (at + vec2(0.5, 0.5 + which * n.y)) / u_beat.zw);
        float w = mix(1.0 - f.x, f.x, o.x) * mix(1.0 - f.y, f.y, o.y) * step(0.5, t.a);
        sum += vec3((floor(t.r * 255.0 + 0.5) * 256.0 + floor(t.g * 255.0 + 0.5)) / 1024.0, step(0.25, t.b), 0.0) * w;
        all += w;
    }
    if (all < 0.001) return vec3(0.0);
    return vec3(sum.xy / all, 1.0);
#endif
}
#define SPEED 2.6
vec3 waves(vec3 p) {
    if (p.x < 0.0 || p.x > 14.0 || p.z < 0.0 || p.z > 9.0 || u_door.y < 0.01) return vec3(0.0);
    vec3 sum = vec3(0.0);
    float high = exp(-max(p.y, 0.0) * 1.1);
    // the music: a ring on every beat, a strong one on every third
    vec3 w = way(p.xz, 0.0);
    if (w.z > 0.5) {
        float b = (u_beat.x - w.x / SPEED) / u_beat.y;
        float k = floor(b);
        float f = b - k;
        float strong = mod(k, 3.0) < 0.5 ? 1.0 : 0.42;
        float ring = exp(-f * 9.0) * smoothstep(0.0, 0.05, f) + exp(-(1.0 - f) * 60.0) * 0.3;
        float far = exp(-w.x * 0.10) * step(0.0, b) * smoothstep(0.35, 0.9, w.x);
        sum += vec3(1.0, 0.62, 0.16) * ring * strong * far * mix(1.0, mix(0.05, 1.0, u_door.x), w.y);
    }
    // the fountain: many thin rings
    w = way(p.xz, 1.0);
    if (w.z > 0.5) {
        float f = fract((w.x - u_view.y * 1.5) / 0.55);
        float ring = smoothstep(0.55, 0.95, f) * smoothstep(1.0, 0.96, f);
        sum += vec3(0.12, 0.60, 1.0) * ring * 0.75 * exp(-w.x * 0.33) * smoothstep(1.2, 1.5, w.x) * mix(1.0, mix(0.05, 1.0, u_door.x), w.y);
    }
    // the cat: one ring for every meow, with the echo of the hall behind it
    w = way(p.xz, 2.0);
    if (w.z > 0.5) {
        float d = u_door.z * SPEED * 1.25 - w.x;
        float ring = exp(-abs(d) * 7.0) + 0.45 * exp(-abs(d - 0.55) * 8.0) + 0.25 * exp(-abs(d - 1.05) * 8.0) + 0.14 * exp(-abs(d - 1.55) * 8.0);
        sum += vec3(1.0, 0.25, 0.62) * ring * 1.3 * exp(-w.x * 0.13) * smoothstep(0.3, 0.7, w.x) * mix(1.0, mix(0.05, 1.0, u_door.x), w.y);
    }
    return sum * high * u_door.y;
}

vec3 lamp(vec3 p, vec3 n, vec3 at, vec3 col, float bright, bool sh) {
    vec3 l = at - p;
    float r = length(l);
    l /= r;
    float k = max(dot(n, l) * 0.8 + 0.2, 0.0) * bright / (1.0 + r * r * 0.32);
    if (sh && k > 0.01) k *= 0.25 + 0.75 * shadow(p + n * 0.02, l, r);
    return col * k;
}
vec3 shade(vec3 p, vec3 rd, vec2 m, vec3 n) {
    vec3 col = vec3(0.5);
    float shine = 0.0;
    vec3 glow = vec3(0.0);
    float id = m.y;
    if (id < 1.5) { col = floor_colour(p.xz); shine = p.x > 8.0 ? 0.5 : 0.18; }
    else if (id < 2.5) {
        float up = step(0.7, n.y);
        vec3 paper = vec3(0.42, 0.40, 0.40);
        if (p.x > 0.0 && p.x < 5.95 && p.z > 0.0 && p.z < 4.45) paper = mix(vec3(0.46, 0.14, 0.13), vec3(0.62, 0.30, 0.16), step(0.5, fract((p.x + p.z) * 2.6)) * 0.45);
        else if (p.x > 0.0 && p.x < 5.95 && p.z > 4.55 && p.z < 9.0) paper = mix(vec3(0.10, 0.27, 0.23), vec3(0.16, 0.36, 0.28), step(0.5, fract((p.x + p.z) * 2.2)));
        else if (p.x > 6.05 && p.x < 7.95 && p.z > 0.0) paper = vec3(0.55, 0.42, 0.27);
        else if (p.x > 8.05 && p.x < 14.0 && p.z < 4.45 && p.z > 0.0) { vec2 k = fract(vec2((p.x + p.z) * 3.0, p.y * 3.0)); paper = vec3(0.48, 0.66, 0.62) * (0.6 + 0.4 * smoothstep(0.02, 0.06, min(k.x, k.y))); shine = 0.4; }
        else if (p.x > 8.05 && p.x < 14.0 && p.z > 0.0 && p.z < 9.0) { vec2 k = vec2((p.x + p.z) * 1.4, p.y * 3.2); k.x += 0.5 * mod(floor(k.y), 2.0); paper = vec3(0.42, 0.42, 0.47) * (0.7 + 0.3 * hash(floor(k))) * (0.5 + 0.5 * smoothstep(0.02, 0.07, min(fract(k.x), fract(k.y)))); }
        else { vec2 k = vec2((p.x + p.z) * 3.0, p.y * 7.0); k.x += 0.5 * mod(floor(k.y), 2.0); paper = vec3(0.36, 0.17, 0.13) * (0.6 + 0.5 * hash(floor(k))) * (0.5 + 0.5 * smoothstep(0.03, 0.1, min(fract(k.x), fract(k.y)))); }
        if (p.y < 0.14 && p.x < 8.0 && p.x > 0.0) paper = vec3(0.62, 0.55, 0.45);
        col = mix(paper, vec3(0.75, 0.70, 0.62), up);
    }
    else if (id < 3.5) { col = mix(vec3(0.22, 0.10, 0.045), vec3(0.40, 0.21, 0.09), noise(vec2((p.x + p.z) * 4.0, p.y * 30.0 + p.z * 22.0))); shine = 0.3; }
    else if (id < 4.5) { col = vec3(0.95, 0.60, 0.20); shine = 1.4; }
    else if (id < 5.5) { col = vec3(0.035, 0.032, 0.04); shine = 0.8; }
    else if (id < 6.5) { col = p.x > 3.6 && p.z < 4.0 ? vec3(0.10, 0.30, 0.28) : vec3(0.45, 0.11, 0.10); col *= 0.85 + 0.3 * noise(p.xz * 50.0 + p.y * 40.0); }
    else if (id < 7.5) { col = vec3(0.56, 0.55, 0.54) * (0.75 + 0.4 * noise(p.xz * 14.0 + p.y * 11.0)); shine = 0.15; }
    else if (id < 8.5) { col = vec3(0.10, 0.42, 0.55); shine = 1.6; glow = vec3(0.02, 0.13, 0.18); }
    else if (id < 9.5) { col = mix(vec3(0.05, 0.20, 0.05), vec3(0.20, 0.44, 0.10), noise(p.xz * 18.0 + p.y * 17.0)); if (hash(floor(p.xz * 9.0) + floor(p.y * 9.0)) > 0.93) col = vec3(0.85, 0.35, 0.50); }
    else if (id < 10.5) col = vec3(0.62, 0.27, 0.13);
    else if (id < 11.5) col = vec3(0.92, 0.36, 0.07);
    else if (id < 12.5) col = vec3(0.92, 0.88, 0.82);
    else if (id < 13.5) { col = mix(vec3(0.20, 0.20, 0.25), vec3(0.34, 0.34, 0.40), smoothstep(0.0, 0.3, sin(p.y * 46.0 + sin(p.x * 9.0)))); }
    else if (id < 14.5) { float k = hash(vec2(floor((p.x - 2.9) / 0.062), floor((p.y - 0.04) / 0.40))); col = 0.35 + 0.35 * cos(6.2832 * (k + vec3(0.0, 0.33, 0.60))); col = mix(col, vec3(0.45, 0.20, 0.10), 0.45) * 0.8; }
    else if (id < 15.5) { col = vec3(0.10, 0.55, 0.85); glow = vec3(0.05, 0.65, 1.0) * (0.25 + 0.9 * clamp(u_heard.x + u_heard.y + u_heard.z, 0.0, 1.0)); shine = 0.6; }
    else if (id < 16.5) {
        vec2 q = p.xz - vec2(1.7, 1.5);
        float r = length(q);
        col = vec3(0.03) + 0.03 * sin(r * 260.0);
        float a = atan(q.y, q.x) + u_view.y * 3.5;
        if (r < 0.085) col = mix(vec3(0.75, 0.13, 0.10), vec3(0.95, 0.75, 0.35), step(0.0, sin(a)));
        shine = 1.2;
    }
    else if (id < 17.5) {
        col = mix(vec3(0.020, 0.055, 0.030), vec3(0.05, 0.11, 0.045), noise(p.xz * 5.0)) * (0.7 + 0.5 * noise(p.xz * 40.0));
        // rain falls into puddles
        float pud = smoothstep(0.55, 0.70, noise(p.xz * 0.8 + 3.0));
        col = mix(col, vec3(0.03, 0.05, 0.08), pud);
        shine = pud * 1.5;
        vec2 c = floor(p.xz * 2.0);
        float t = fract(u_view.y * 1.4 + hash(c) * 7.0);
        float r = length(fract(p.xz * 2.0) - 0.5 - 0.3 * (vec2(hash(c + 1.0), hash(c + 2.0)) - 0.5));
        glow = vec3(0.055, 0.075, 0.105) * step(0.45, hash(c + 5.0)) * smoothstep(0.05, 0.0, abs(r - t * 0.4)) * (1.0 - t);
    }
    else if (id < 18.5) { col = vec3(1.0, 0.75, 0.40); glow = p.x > 10.0 ? vec3(0.55, 0.75, 0.12) : vec3(1.0, 0.62, 0.26) * 1.1; }
    else if (id < 19.5) col = p.x > 9.0 ? vec3(0.50, 0.10, 0.28) : vec3(0.72, 0.48, 0.16);
    else if (id < 20.5) { col = vec3(0.10, 0.16, 0.22); shine = 1.5; glow = vec3(0.03, 0.05, 0.08); }
    else if (id < 21.5) col = vec3(0.70, 0.15, 0.22);
    else col = vec3(0.15, 0.55, 0.50);
    vec3 light = vec3(0.10, 0.12, 0.19) * (0.6 + 0.4 * n.y);
    vec3 at = vec3(0.0);
    vec3 warm = vec3(0.0);
    // every room has its own light; a little of the neighbours' comes through the doorways
    if (p.x < -0.15 || p.z < -0.15 || p.x > 14.15 || p.z > 9.15 || p.y < -0.01) { at = p + vec3(-3.0, 8.0, 5.0); warm = vec3(0.30, 0.38, 0.62); light += warm * max(dot(n, normalize(vec3(-3.0, 8.0, 5.0))), 0.0) * 0.55; }
    else {
        if (p.x < 6.0 && p.z < 4.5) { at = vec3(3.3, 2.7, 2.4); warm = vec3(1.0, 0.66, 0.36) * 2.1; }
        else if (p.x < 6.0) { at = vec3(2.6, 2.6, 6.9); warm = vec3(1.0, 0.72, 0.42) * 1.7; }
        else if (p.x < 8.0) { at = vec3(7.0, 2.9, 4.5); warm = vec3(1.0, 0.76, 0.50) * 1.7; }
        else if (p.z < 4.5) { at = vec3(10.2, 2.9, 2.4); warm = vec3(0.62, 0.95, 0.90) * 2.1; }
        else { at = vec3(11.0, 2.9, 7.2); warm = vec3(0.66, 0.70, 1.0) * 1.9; }
        light += lamp(p, n, at, warm, 1.25, true);
        light += lamp(p, n, vec3(7.0, 2.0, 2.2), vec3(1.0, 0.72, 0.45), 0.25, false);
        light += lamp(p, n, vec3(5.45, 1.45, 4.0), vec3(1.0, 0.6, 0.3), p.x < 5.95 && p.z < 4.45 ? 0.55 : 0.0, false);
    }
    float ao = clamp(map(p + n * 0.12).x / 0.12, 0.0, 1.0) * 0.5 + clamp(map(p + n * 0.35).x / 0.35, 0.0, 1.0) * 0.5;
    light *= 0.35 + 0.65 * ao;
    vec3 hv = normalize(normalize(at - p) - rd);
    float sp = pow(max(dot(n, hv), 0.0), 46.0) * shine;
    vec3 rim = vec3(0.35, 0.45, 0.6) * pow(1.0 - max(dot(n, -rd), 0.0), 4.0) * 0.25;
    return col * light + sp * warm * 0.4 + glow + rim * light + waves(p) * (0.55 + 0.6 * col);
}

void main() {
    vec2 uv = (vec2(v_uv.x, 1.0 - v_uv.y) * 2.0 - 1.0) * vec2(u_view.x, 1.0);
    vec3 look = mix(vec3(7.0 + u_view.z * 0.55, 0.1, 4.75), vec3(u_who.x, 0.3, u_who.y), u_view.w * 0.9);
    vec3 ro = look + normalize(vec3(u_view.z * 0.16, 1.30, 0.92)) * mix(17.0, 8.5, u_view.w);
    ro = mix(ro, u_eye.xyz, u_eye.w);       // a camera of its own, for the films
    look = mix(look, u_look, u_eye.w);
    vec3 f = normalize(look - ro);
    vec3 r = normalize(cross(f, vec3(0.0, 1.0, 0.0)));
    vec3 u = cross(r, f);
    vec3 rd = normalize(f * 2.85 + r * uv.x + u * uv.y);
    // start where the house begins
    float t = (ro.y - 1.75) / -rd.y;
    vec2 m = vec2(0.0);
    vec3 p = ro;
    for (int i = 0; i < 110; i++) {
        p = ro + rd * t;
        m = map(p);
        if (m.x < 0.0015 * t * 0.3) break;
        t += m.x * 0.92;
        if (t > 40.0) break;
    }
    vec3 n = normal(p);
    vec3 col = shade(p, rd, m, n);
    // rain, only outside: thin streaks
    if (p.x < -0.2 || p.z < -0.2 || p.x > 14.2 || p.z > 9.2) {
        vec2 q = uv * vec2(38.0, 3.2) + vec2(uv.y * 3.0, u_view.y * 11.0);
        float k = hash(floor(q));
        col += vec3(0.20, 0.27, 0.36) * step(0.86, k) * smoothstep(0.10, 0.0, abs(fract(q.x) - 0.5)) * smoothstep(0.0, 0.7, fract(q.y)) * 0.55;
    }
    col *= 1.25;
    col = col * (2.51 * col + 0.03) / (col * (2.43 * col + 0.59) + 0.14);
    col = pow(clamp(col, 0.0, 1.0), vec3(1.0 / 2.2));
    col *= 1.0 - 0.18 * dot(uv * vec2(0.45, 0.8), uv * vec2(0.45, 0.8));
    gl_FragColor = vec4(col, 1.0);
}
