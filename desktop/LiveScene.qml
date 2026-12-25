import QtQuick
import QtQuick.Shapes
import Quickshell.Io

// One of our own pictures comes alive: assets/scenes/NAME.json names its parts (water, rays, mist ...), all in fractions of the picture.
// "picture" is the wallpaper itself, cut the same way. The clock below gives the pace: nothing is drawn between its beats, and nothing at all while it rests.
Item {
    id: scene
    required property Image picture
    property string file
    property bool playing: false
    property int rate: 30
    property var parts: []
    readonly property bool ready: parts.length > 0
    // where the whole picture lies when its sides are cut off
    readonly property real zoom: Math.max(width / 16, height / 9)
    readonly property real w: 16 * zoom
    readonly property real h: 9 * zoom
    readonly property real x0: (width - w) / 2
    readonly property real y0: (height - h) / 2
    property real time: 40
    Timer { interval: Math.floor(1000 / scene.rate); running: scene.playing && scene.ready && scene.visible; repeat: true; onTriggered: { const n = Date.now(); scene.time += Math.min(.1, last ? (n - last) / 1000 : 0); last = n } property real last: 0; onRunningChanged: { last = 0; if (running && scene.time > 20000) scene.time = 40 } }
    FileView { path: scene.file; printErrors: false; onLoaded: { try { scene.parts = JSON.parse(text()) } catch (e) { console.warn("scene:", e); scene.parts = [] } } onLoadFailed: scene.parts = [] }

    function wave(n, speed) { return Math.sin(time * speed + n * 2.399) * .6 + Math.sin(time * speed * .57 + n * 4.71) * .4 }
    function kindOf(name) { return ["drift", "water", "lamp", "rays", "twinkle", "mist", "rain", "drops", "wind", "glow"].indexOf(name) }

    component Part: ShaderEffect {
        property var picture: scene.picture
        property real time: scene.time
        property var spot: [0, 0, 1, 1]
        property var edge: []
        property vector4d area: Qt.vector4d(spot[0], spot[1], spot[2], spot[3])
        property matrix4x4 edgeA: matrix(0)
        property matrix4x4 edgeB: matrix(8)
        property real points: edge.length
        property real soft: .03
        property real kind: 9
        property real amount: 1
        property real speed: 1
        property real seed: 0
        property point to: Qt.point(0, 0)
        property vector4d tint: Qt.vector4d(1, 1, 1, 1)
        // two points in each column
        function matrix(from) { const v = []; for (let r = 0; r < 4; r++) for (let c = 0; c < 4; c++) v.push(edge[from + c * 2 + (r > 1 ? 1 : 0)]?.[r % 2] ?? 0); return Qt.matrix4x4(...v) }
        x: scene.x0 + spot[0] * scene.w; y: scene.y0 + spot[1] * scene.h; width: spot[2] * scene.w; height: spot[3] * scene.h
        vertexShader: "shaders/live.vert.qsb"; fragmentShader: "shaders/live.frag.qsb"; blending: true
    }
    Repeater {
        model: scene.parts.filter(p => scene.kindOf(p.kind) >= 0 && scene.kindOf(p.kind) < 9)
        Part {
            required property var modelData
            edge: modelData.edge ?? []
            spot: { if (modelData.area) return modelData.area; const xs = edge.map(p => p[0]), ys = edge.map(p => p[1]), l = Math.min(...xs), t = Math.min(...ys); return [l, t, Math.max(...xs) - l, Math.max(...ys) - t] }
            kind: scene.kindOf(modelData.kind); soft: modelData.soft ?? .03; amount: modelData.amount ?? 1; speed: modelData.speed ?? 1; seed: modelData.seed ?? 0
            to: Qt.point(...(modelData.to ?? [0, 0])); tint: Qt.vector4d(...(modelData.tint ?? [1, 1, 1, 1]))
        }
    }
    Repeater {      // fireflies, sparks and floating seeds
        model: scene.parts.filter(p => p.kind === "flies").reduce((all, p, g) => all.concat(Array.from({ length: p.count }, (_, i) => ({ area: p.area, size: p.size, tint: p.tint, n: i * 1.618 + g * 5.3 + 1 }))), [])
        Part {
            id: fly
            required property var modelData
            readonly property real n: modelData.n
            readonly property real wide: .024 * modelData.size * (.75 + .5 * (n * 3.7 % 1))
            spot: [modelData.area[0] + modelData.area[2] * (.5 + .42 * scene.wave(n, .085 + .03 * (n % 1)) + .06 * scene.wave(n * 3, .4)) - wide / 2, modelData.area[1] + modelData.area[3] * (.5 + .42 * scene.wave(n * 1.7 + 2, .07 + .03 * (n * 2 % 1)) + .05 * scene.wave(n * 5, .5)) - wide * 8 / 9, wide, wide * 16 / 9]
            tint: Qt.vector4d(...modelData.tint); amount: Math.max(0, .5 + .75 * scene.wave(n * 7, .55 + .3 * (n % 1)))
            visible: amount > .02
        }
    }
    Repeater {      // leaves on the wind
        model: scene.parts.filter(p => p.kind === "leaves").reduce((all, p) => all.concat(Array.from({ length: p.count }, (_, i) => ({ area: p.area, to: p.to, n: i * 1.618 + .7 }))), [])
        Shape {
            id: leaf
            required property var modelData
            readonly property real n: modelData.n
            readonly property real t: scene.time * (.8 + .4 * (n % 1))
            function round(v) { return ((v % 1) + 1) % 1 }
            readonly property real u: round(n * .37 + t * modelData.to[0] / modelData.area[2])
            readonly property real v: round(n * .73 + t * modelData.to[1] / modelData.area[3] + .05 * Math.sin(t * .8 + n * 5))
            x: scene.x0 + (modelData.area[0] + modelData.area[2] * u) * scene.w; y: scene.y0 + (modelData.area[1] + modelData.area[3] * v) * scene.h
            opacity: .85 * Math.min(1, u * 8, (1 - u) * 8, v * 8, (1 - v) * 8)
            preferredRendererType: Shape.CurveRenderer
            transform: [Scale { xScale: scene.w / 1920 * (.5 + .35 * (leaf.n % 1)); yScale: xScale * (.25 + .75 * Math.abs(Math.cos(leaf.t * .9 + leaf.n * 3))) }, Rotation { angle: 40 + 60 * Math.sin(leaf.t * .5 + leaf.n * 2) + leaf.n * 70 }]
            ShapePath { strokeColor: "#38501f"; strokeWidth: 1.6; fillColor: "#8fa845"; joinStyle: ShapePath.RoundJoin; PathSvg { path: "M-17 2C-9 -8 6 -9 18 -2C8 7 -8 9 -17 2z" } }
            ShapePath { strokeColor: "#5d7a2c"; strokeWidth: 1.3; fillColor: "#a9be5a"; PathSvg { path: "M-17 2C-9 -8 6 -9 18 -2C6 -1 -6 0 -17 2z" } }
        }
    }
}
