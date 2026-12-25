#version 440
// The moving parts of a wallpaper. One area each; "kind" says what happens in it. The painting itself is moved and lit, hardly anything is added.
// After a change: desktop/shaders/build.sh
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float time;
    vec4 area;        // the part of the picture under this item: x, y, width, height, from 0 to 1
    mat4 edgeA;       // the outline, up to 16 points
    mat4 edgeB;
    float points;
    float soft;       // how far the edge fades inwards
    float kind;
    float amount;
    float speed;
    float seed;
    vec2 to;          // a direction, or the point where rays come from
    vec4 tint;
};
layout(binding = 1) uniform sampler2D picture;

const float TALL = 0.5625;
float hash(vec2 p) { p = fract(p * vec2(123.34, 345.45)); p += dot(p, p + 34.345); return fract(p.x * p.y); }
float noise(vec2 p) {
    vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
float cloud(vec2 p) { return noise(p) * 0.55 + noise(p * 2.1 + 7.3) * 0.3 + noise(p * 4.3 + 3.1) * 0.15; }
vec2 corner(int i) { return i < 8 ? (i % 2 == 0 ? edgeA[i / 2].xy : edgeA[i / 2].zw) : (i % 2 == 0 ? edgeB[(i - 8) / 2].xy : edgeB[(i - 8) / 2].zw); }
// 0 at the outline and outside, 1 well inside
float inside(vec2 p) {
    int n = int(points); if (n < 3) return 1.0;
    float d = 1e9, s = 1.0; vec2 k = vec2(1, TALL);
    for (int i = 0, j = n - 1; i < n; j = i, i++) {
        vec2 a = corner(i) * k, b = corner(j) * k, q = p * k, e = b - a, w = q - a, r = w - e * clamp(dot(w, e) / dot(e, e), 0.0, 1.0);
        d = min(d, dot(r, r));
        bvec3 c = bvec3(q.y >= a.y, q.y < b.y, e.x * w.y > e.y * w.x);
        if (all(c) || all(not(c))) s = -s;
    }
    return s < 0.0 ? smoothstep(0.0, soft, sqrt(d)) : 0.0;
}
vec3 paint(vec2 p) { return texture(picture, clamp(p, 0.001, 0.999)).rgb; }
float light(vec3 c) { return dot(c, vec3(0.3, 0.59, 0.11)); }

void main() {
    vec2 p = area.xy + qt_TexCoord0 * area.zw, q = p * vec2(1, TALL);
    float m = inside(p), t = time * speed; vec4 c = vec4(0);
    int k = int(kind + 0.5);
    if (m <= 0.0) { fragColor = vec4(0); return; }
    if (k == 0) {            // drifts: clouds, haze. Two copies take turns, so it never jumps
        float a = fract(t + noise(q * 5.0 + seed) * 0.6), b = fract(a + 0.5); vec2 d = to * amount * m;
        c = vec4(mix(paint(p - d * (a - 0.5)), paint(p - d * (b - 0.5)), abs(2.0 * a - 1.0)), 1) * smoothstep(0.0, 0.25, m);
    } else if (k == 1) {     // water: the reflections waver, and light catches on it
        float a = noise(vec2(q.x * 9.0 + t * 0.5, q.y * 130.0 - t * 1.6) + seed), b = noise(vec2(q.x * 16.0 - t * 0.4, q.y * 70.0 + t * 1.1) + seed);
        vec3 s = paint(p + vec2((a + b - 1.0) * amount, (b - 0.5) * amount * 0.35) * m);
        float g = noise(vec2(q.x * 60.0 + t * 0.6, q.y * 420.0 - t * 1.2));
        s += s * smoothstep(0.62, 0.95, g) * smoothstep(0.08, 0.4, light(s)) * tint.rgb * tint.a * m;
        c = vec4(s, 1) * smoothstep(0.0, 0.25, m);
    } else if (k == 2) {     // a lamp or a flame: what it lights gets brighter and darker
        vec2 r = (qt_TexCoord0 - 0.5) * 2.0; float f = max(0.0, 1.0 - dot(r, r)); f *= f;
        float w = noise(vec2(t * 1.3, seed)) * 0.6 + noise(vec2(t * 4.1, seed + 9.0)) * 0.4;
        vec3 s = paint(p); s *= 1.0 - 0.6 * s; c = vec4((s + 0.05 * light(s)) * tint.rgb * f * w * amount, 0);
    } else if (k == 3) {     // rays from a point
        vec2 r = (p - to) * vec2(1, TALL); float a = atan(r.x, r.y);
        float w = noise(vec2(a * 9.0 + t * 0.35, t * 0.5 + seed)) * 0.65 + noise(vec2(a * 23.0 - t * 0.3, t * 0.4)) * 0.35;
        vec3 s = paint(p); s *= 1.0 - 0.75 * s; c = vec4(s * tint.rgb * smoothstep(0.35, 0.8, w) * m * amount, 0);
    } else if (k == 4) {     // many small lights far away
        vec3 s = paint(p); float w = noise(vec2(hash(floor(q * 190.0)) * 80.0, t + hash(floor(q * 190.0) + 3.0) * 9.0));
        c = vec4(s * tint.rgb * smoothstep(0.38, 0.7, light(s)) * w * m * amount, 0);
    } else if (k == 5) {     // mist or steam on its way
        vec2 o = to * t; float w = cloud(q * vec2(5.0, 11.0) * tint.a - o + vec2(cloud(q * 6.0 - o * 0.5) * 1.6, 0) + seed);
        c = vec4(tint.rgb * smoothstep(0.42, 0.85, w) * m * amount, 0); c.a = light(c.rgb) * 0.6;
    } else if (k == 6) {     // rain in the air, near and far
        float w = 0.0;
        for (int i = 0; i < 3; i++) {
            float z = 1.0 + float(i) * 0.75; vec2 g = vec2((q.x + q.y * to.x) * 62.0 * z, q.y * 5.5 * z); float n = hash(vec2(floor(g.x), float(i) + seed));
            g.y -= t * (2.6 + n) + n * 17.0; float h = hash(vec2(floor(g.x) + 0.5, floor(g.y))), x = abs(fract(g.x) - 0.2 - 0.6 * n), y = fract(g.y);
            w += step(0.62, h) * smoothstep(0.07, 0.0, x) * smoothstep(0.55, 0.8, y) * smoothstep(1.0, 0.97, y) / z;
        }
        c = vec4(tint.rgb * w * m * amount * (0.35 + 1.3 * light(paint(p))), 0);
    } else if (k == 7) {     // drops that run down a window
        float w = 0.0; vec2 o = vec2(0);
        for (int i = 0; i < 2; i++) {
            float z = 1.0 + float(i) * 0.6; vec2 g = vec2(q.x * 46.0 * z + float(i) * 3.7, q.y * 4.2 * z); float n = hash(vec2(floor(g.x), seed + float(i)));
            float at = t * (0.35 + 0.5 * n) + n * 9.0; at += 0.16 * sin(at * 5.0 + n * 40.0); g.y -= at;
            float h = hash(vec2(floor(g.x), floor(g.y)) + seed), y = fract(g.y), x = fract(g.x) - 0.3 - 0.4 * n - 0.06 * sin(q.y * 70.0 + n * 20.0);
            float drop = smoothstep(0.1, 0.03, length(vec2(x, (y - 0.86) * 2.6))), tail = smoothstep(0.055, 0.0, abs(x)) * smoothstep(0.15, 0.85, y) * step(y, 0.86) * 0.35;
            w += step(0.5, h) * (drop + tail) / z; o += step(0.5, h) * drop * vec2(x, y - 0.86);
        }
        vec3 s = paint(p - o * 0.05); w = min(w, 1.0) * m; c = vec4((s * 1.25 + tint.rgb * 0.22) * w * amount, w * amount);
    } else if (k == 8) {     // moved by the wind; most at the end away from "to"
        float f = m * smoothstep(0.0, 1.0, length((p - to) * vec2(1, TALL)) / tint.a), a = sin(t * 1.7 + q.x * 22.0 + q.y * 13.0 + seed) * 0.6 + sin(t * 2.9 + q.y * 31.0) * 0.25;
        c = vec4(paint(p + vec2(a, a * 0.35) * amount * f), 1) * smoothstep(0.0, 0.2, m);
    } else {                 // 9: a small light that glows
        float r = length(qt_TexCoord0 - 0.5) * 2.0; c = vec4(tint.rgb * (exp(-r * r * 60.0) * 1.4 + exp(-r * r * 9.0) * 0.32) * smoothstep(1.0, 0.7, r) * amount, 0);
    }
    fragColor = c * qt_Opacity;
}
