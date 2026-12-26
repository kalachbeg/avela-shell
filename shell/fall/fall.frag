#version 440
// One snowflake, one drop or one splash; fall.vert says which and where.
layout(location = 0) in vec2 at;
layout(location = 1) flat in vec4 colour;
layout(location = 2) flat in vec4 what;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float time;
    float wind;
    float lean;
    float rain;
    float level;
    float count;
    float unit;
    float bold;
    vec2 size;
    vec2 part;
    vec4 ledge;
};
layout(binding = 1) uniform sampler2D flakes;
layout(binding = 2) uniform sampler2D ground;

void main() {
    if (what.x >= 0.0) {
        vec3 s = texture(flakes, (vec2(mod(what.x, 4.0), floor(what.x / 4.0)) + at) * vec2(0.25, 0.5), what.y).rgb;
        float ice = s.r * (0.62 + 0.38 * s.b);
        // a dark breath around it, so that it can be seen on something light too
        fragColor = (vec4(colour.rgb * ice, ice) + vec4(0.04, 0.07, 0.13, 1.0) * s.g * (1.0 - ice) * what.z) * colour.a;
    } else {
        float a;
        if (what.y <= 0.0) a = smoothstep(0.0, 0.85, at.y) * smoothstep(1.0, 0.94, at.y) * smoothstep(0.5, 0.1, abs(at.x - 0.5));
        else {      // a flat ring that grows, and three droplets
            vec2 p = (at - vec2(0.5, 0.86)) * vec2(26.0, 15.0); float t = what.y, out_ = 1.0 - (1.0 - t) * (1.0 - t);
            float r = length(p * vec2(1.0, 3.4)) - 2.0 - 8.5 * out_; a = smoothstep(1.6, 0.2, abs(r)) * 0.7;
            for (int i = 0; i < 3; i++) {
                float n = fract(what.z * (3.7 + float(i)) + float(i) * 0.37), x = (float(i) - 1.0 + (n - 0.5) * 0.7) * 8.0 * t, y = -t * (1.0 - t) * (26.0 + 18.0 * n);
                a = max(a, smoothstep(1.3, 0.4, length(p - vec2(x, y))));
            }
            a *= (1.0 - t) * (1.0 - t) * 1.2;
        }
        fragColor = vec4(colour.rgb, 1.0) * colour.a * a;
    }
    fragColor *= qt_Opacity;
}
