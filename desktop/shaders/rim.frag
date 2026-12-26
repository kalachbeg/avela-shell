#version 440
// The light on the edge of a pane, a soft line inside it, and its shadow outside. The pane itself is drawn by whoever uses this, see Rim.qml.
// After a change: desktop/shaders/build.sh
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float dpr;
    float pad;        // room around the pane
    float rim;        // the light at the top
    float rind;       // the dark line outside
    float shade;      // the shadow
    float below;      // how much of the shadow begins only below the upper edge
    vec2 size;        // of all this, with the room
    vec2 gap;         // from here to there the edge is open: the lower one, or the upper one when the shadow begins below
    vec4 bend;       // corners: top left, top right, bottom right, bottom left
    vec4 edge;        // the quiet line all around; Qt hands over colours multiplied by their alpha
    vec4 gleam;
    vec4 gloom;
};

// distance to the edge, negative inside; "way" is where the edge looks to
float dist(vec2 p, vec2 h, float r, out vec2 way) {
    vec2 q = abs(p) - h + r, s = vec2(p.x < 0. ? -1. : 1., p.y < 0. ? -1. : 1.);
    way = q.x > 0. && q.y > 0. ? normalize(q) * s : q.x > q.y ? vec2(s.x, 0.) : vec2(0., s.y);
    return min(max(q.x, q.y), 0.) + length(max(q, 0.)) - r;
}
float corner(vec2 p) { return p.x < 0. ? (p.y < 0. ? bend.x : bend.w) : (p.y < 0. ? bend.y : bend.z); }

void main() {
    vec2 h = size * .5 - pad, p = qt_TexCoord0 * size - size * .5, way, w2;
    float d = dist(p, h, corner(p), way);
    float in0 = clamp(.5 - d * dpr, 0., 1.), in1 = clamp(.5 - (d + 1.) * dpr, 0., 1.);
    float up = max(-way.y, 0.), down = max(way.y, 0.);
    float x = p.x + h.x, soft = below > 0. ? .05 : dpr;      // light fades towards the neck, the line of a bar ends where the neck begins
    float open = gap.y > gap.x ? clamp((x - gap.x) * soft + (below > 0. ? 1. : .5), 0., 1.) * clamp((gap.y - x) * soft + (below > 0. ? 1. : .5), 0., 1.) : 0.;
    float low = (below > 0. ? p.y < 0. : p.y > 0.) ? 1. - open * step(abs(way.x), .001) : 1.;

    // inside: the line, and right below it a light that fades within a few points
    float line = (in0 - in1) * low;
    float lit = line * rim * up * up + in1 * low * rim * .2 * up * exp((d + 1.) / 2.2);
    vec4 quiet = edge * line * (1. - (rim > 0. ? .45 * down : 0.)) * (1. - lit);
    float a = lit + quiet.a;
    vec3 c = gleam.rgb * lit + quiet.rgb;

    // outside: a fine dark line and the shadow
    if (d > -1. && shade > 0.) {
        float drop = pad * .2, s = max(dist(p - vec2(0., drop), h - drop * .4, corner(p) + drop * .4, w2), 0.) / (pad - drop);
        float fall = shade * pow(max(1. - s, 0.), 3.) * mix(1., smoothstep(-h.y, -h.y + 34., p.y), below);
        float hole = gap.y > gap.x && p.y > h.y && below == 0. ? smoothstep(-16., 0., x - gap.x) * smoothstep(-16., 0., gap.y - x) : 0.;      // the shadow of a bar runs out before the neck
        float dark = (1. - in0) * max(fall, rind * exp(-max(d - .5, 0.) * 1.3) * (1. - below)) * (1. - hole);
        a += dark; c += gloom.rgb * dark;
    }
    fragColor = vec4(c, a) * qt_Opacity;
}
