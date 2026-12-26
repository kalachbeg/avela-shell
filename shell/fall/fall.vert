#version 440
// Snow and rain in one draw. Where each one is follows from its number and the time alone, so nothing has to be kept or moved elsewhere.
// The mesh has one row and four columns for each: its left and right side and two that fold up, so that nothing hangs between it and the next.
// After a change: desktop/shaders/build.sh
layout(location = 0) in vec4 qt_Vertex;
layout(location = 1) in vec2 qt_MultiTexCoord0;
layout(location = 0) out vec2 at;             // in the sprite, 0 to 1
layout(location = 1) flat out vec4 colour;
layout(location = 2) flat out vec4 what;      // snow: cell of flakes.png, softness, shade. rain: -1, then 0 for a drop or how far the splash is
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float time;
    float wind;       // how far it has carried everything
    float lean;       // of the rain, sideways for each step down
    float rain;
    float level;      // 0 to 1: so many of them are there
    float count;
    float unit;       // smaller in a small picture
    float bold;       // and easier to see there
    vec2 size;
    vec2 part;        // of the wallpaper that is on the screen, the rest is cut off
    vec4 ledge;       // the dock: left, right, upper edge
};
layout(binding = 1) uniform sampler2D flakes;
layout(binding = 2) uniform sampler2D ground;

float dice(float n) { n = fract(n * 0.1031); n *= n + 33.33; n *= n + n; return fract(n); }
vec2 turn(vec2 v, float a) { float s = sin(a), c = cos(a); return vec2(v.x * c - v.y * s, v.x * s + v.y * c); }
vec3 behind(vec2 p) { return textureLod(ground, 0.5 + (clamp(p / size, 0.0, 1.0) - 0.5) * part, 0.0).rgb; }

void main() {
    float column = floor(qt_MultiTexCoord0.x * (count * 4.0 - 1.0) + 0.5), k = floor(column / 4.0), side = column - k * 4.0;
    at = vec2(side == 1.0 || side == 2.0 ? 1.0 : 0.0, side > 1.5 ? 1.0 : qt_MultiTexCoord0.y);
    if (side == 3.0) k += 1.0;
    float a = dice(k + 0.7), b = dice(k * 1.7 + 311.0), c = dice(k * 2.3 + 97.0), row = (k + 0.5) / count, t = time;
    // each has its own moment to come when it begins to snow, and to stay away when it ends
    float there = smoothstep(0.0, 0.06, level * 1.06 - b);
    vec2 p, q; vec2 room = size / unit;
    if (rain < 0.5) {
        // three depths, the far ones first
        float z = row < 0.58 ? 0.0 : row < 0.88 ? 1.0 : 2.0;
        float wide = z < 0.5 ? mix(9.0, 12.5, a) : z < 1.5 ? mix(16.0, 23.0, a) : mix(30.0, 46.0, a * a), pace = z < 0.5 ? mix(15.0, 21.0, c) : z < 1.5 ? mix(25.0, 34.0, c) : mix(40.0, 54.0, c);
        float m = wide * 0.8, way = room.y + 2.0 * m, f = t * pace / way + b * 7.0 + a, n = floor(f); f -= n;
        float place = dice(k * 3.1 + n * 17.0 + 5.0), s1 = 0.28 + 0.3 * a, s2 = 0.7 + 0.35 * c;
        float sway = (sin(t * s1 + b * 40.0) + 0.4 * sin(t * s2 + c * 40.0)) * (8.0 + 7.0 * z);
        p = vec2(mod(place * (room.x + 2.0 * m) + wind * (0.55 + 0.3 * z) + sway, room.x + 2.0 * m) - m, f * way - m + 3.0 * sin(t * s2 + a * 30.0));
        // it turns slowly and tips to and fro, never quite on its edge
        q = turn((at - 0.5) * wide, a * 6.3 + t * (0.05 + 0.13 * c) * (b < 0.5 ? -1.0 : 1.0));
        vec2 e = turn(vec2(1, 0), c * 6.3 + t * 0.05); q -= e * dot(q, e) * (0.07 + 0.08 * z) * (1.0 + sin(t * (0.22 + 0.2 * b) + c * 9.0));
        vec3 g = behind(p * unit); float light = dot(g, vec3(0.3, 0.59, 0.11)), day = smoothstep(0.76, 0.87, light);
        colour = vec4(mix(vec3(0.95, 0.975, 1.0), mix(g, vec3(1), 0.6) * vec3(0.40, 0.55, 0.80), day), (z < 0.5 ? 0.56 : z < 1.5 ? 0.72 : 0.86) * (0.82 + 0.18 * b) * mix(1.0, 0.85, day) * there * smoothstep(0.0, 0.05, 1.0 - f));
        what = vec4(z > 1.5 ? floor(dice(k + 71.0) * 4.0) : 4.0 + floor(dice(k + 71.0) * 4.0), z < 0.5 ? 0.2 : 0.0, mix(0.2, 0.6, smoothstep(0.25, 0.6, light)) * (1.0 - day), 0.0);
        there = colour.a;
    } else {
        float z = row < 0.5 ? 0.0 : row < 0.82 ? 1.0 : 2.0;
        float speed = (z < 0.5 ? 560.0 : z < 1.5 ? 800.0 : 1080.0) * (0.92 + 0.16 * c), len = (z < 0.5 ? 34.0 : z < 1.5 ? 58.0 : 92.0) * (0.75 + 0.5 * a), wide = z < 0.5 ? 1.5 : z < 1.5 ? 1.9 : 2.5;
        // the fall, the splash, and a while until the next one
        float fall = (room.y + len) / speed, whole = fall + 0.34 + 0.9 * a, f = t / whole + b * 7.0 + c, n = floor(f), s = (f - n) * whole;
        float land = dice(k * 3.1 + n * 17.0 + 5.0) * (room.x + 80.0) - 40.0, floor_ = room.y - 1.0 - 9.0 * dice(k + n * 7.0) * step(0.5, z);
        if (z > 0.5 && land * unit > ledge.x && land * unit < ledge.y) floor_ = ledge.z / unit + 1.0;
        float head = s * speed, wet = (s - (floor_ + len * 0.4) / speed) / 0.34, tail = head - len;
        vec3 g; float bright = z < 0.5 ? 0.22 : z < 1.5 ? 0.3 : 0.37;
        if (wet <= 0.0) {      // the drop, cut off where it lands
            head = min(head, floor_); tail = min(tail, floor_);
            vec2 d = normalize(vec2(lean, 1)); float y = mix(tail, head, at.y);
            p = vec2(land - (floor_ - y) * lean, y); q = vec2(d.y, -d.x) * (at.x - 0.5) * wide;
            g = behind(vec2(land - (floor_ - (head + tail) * 0.5) * lean, (head + tail) * 0.5) * unit);
            what = vec4(-1.0, 0.0, 0.0, 0.0);
        } else {
            p = vec2(land, floor_); q = (at - vec2(0.5, 0.86)) * vec2(26.0, 15.0) * (z < 1.5 ? 0.75 : 1.0); g = behind(p * unit);
            what = vec4(-1.0, wet, dice(k + n), 0.0); bright *= 1.5;
            if (wet >= 1.0 || z < 0.5 || dice(k * 5.0 + n) > 0.6) there = 0.0;
        }
        float day = smoothstep(0.6, 0.76, dot(g, vec3(0.3, 0.59, 0.11)));
        colour = vec4(mix(vec3(0.84, 0.91, 1.0), mix(g, vec3(1), 0.5) * vec3(0.36, 0.46, 0.62), day), bright * mix(1.0, 1.25, day) * there);
    }
    colour.a = min(1.0, colour.a * bold);
    if (there <= 0.0) q = vec2(0);
    gl_Position = qt_Matrix * vec4((p + q) * unit, qt_Vertex.zw);
}
