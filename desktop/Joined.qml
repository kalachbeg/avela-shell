import QtQuick
import QtQuick.Shapes
import Quickshell

// A panel that is one piece with the bar: the bar's edge flows in two soft curves into it, as if it was poured out.
// It draws only what is outside the bar; there Edge.qml leaves its line open from gapFrom to gapTo. x, y, width and height are the place of the panel itself.
//   Joined { x: ..; y: edge + 12; width: ..; height: ..; edge: 44; from: 850; to: 1070; part: 0..1; ...what is in it... }
//   up: true for a dock below. Blur: BackgroundEffect.blurRegion: box.region
Item {
    id: form
    default property alias content: inside.data
    property real edge: 0           // where the bar ends; from, to: the button that opened it; all in the coordinates of the parent
    property real from: x + width / 2 - 20
    property real to: x + width / 2 + 20
    property real first: 0          // the ends of the bar: there the side runs straight down
    property real last: parent?.width ?? 0
    property bool up: false
    property real part: 1           // how far it has come out, evenly in time
    property color color: Theme.surface
    property color line: Theme.edge
    property real radius: Theme.radius
    readonly property bool still: part === 1
    readonly property bool shown: part > 0 || was !== null
    readonly property real gap: up ? edge - y - height : y - edge

    // ---- the form in numbers: neck a b, sides l r, depth g d from the edge of the bar; then for both ends of the neck
    // how far the curve reaches over the bar's edge (lip), inwards (waist), over the panel (flare), and the panel's upper corner
    readonly property real middle: (from + to) / 2
    readonly property bool flushA: from - x < radius + 16       // no room for a curve on this side
    readonly property bool flushB: x + width - to < radius + 16
    readonly property var goal: held ?? {
        a: flushA ? x : from, b: flushB ? x + width : to, l: x, r: x + width, g: gap, d: gap + height,
        lipA: !flushA ? 14 : x - first < radius ? 0 : 8, lipB: !flushB ? 14 : last - x - width < radius ? 0 : 8, waistA: flushA ? 0 : 7, waistB: flushB ? 0 : 7,
        flareA: flushA ? 0 : Math.min(26, from - x - radius), flareB: flushB ? 0 : Math.min(26, x + width - to - radius), topA: flushA ? 0 : radius, topB: flushB ? 0 : radius
    }
    readonly property var drop: { const m = flushA ? goal.a : flushB ? goal.b : (goal.a + goal.b) / 2; return { a: m, b: m, l: m, r: m, g: 0, d: 0, lipA: 0, lipB: 0, waistA: 0, waistB: 0, flareA: 0, flareB: 0, topA: 0, topB: 0 } }
    property var was: null       // the panel it takes over from: its form turns into this one
    property var held: null      // closed before that was done: from here it goes back into the bar
    function soft(t) { return 1 - Math.pow(1 - Math.max(0, Math.min(1, t)), 3.2) }
    readonly property var now: {
        if (part === 1) return goal
        const s = was ?? drop, neck = soft(was ? part : part / .3), body = soft(was ? part : (part - .08) / .92), o = {}
        for (const k in goal) o[k] = s[k] + (goal[k] - s[k]) * ("lrd".includes(k) ? body : neck)
        o.d = Math.max(o.d, o.g); o.l = Math.min(o.l, o.a - o.flareA - o.topA); o.r = Math.max(o.r, o.b + o.flareB + o.topB)
        return o
    }
    readonly property real filled: Math.max(0, Math.min(1, (part - .3) / .45))
    readonly property real gapFrom: shown ? now.a - now.lipA : 0
    readonly property real gapTo: shown ? now.b + now.lipB : 0
    function hold() { if (was) { held = now; was = null; return true } return false }
    onStillChanged: if (still) was = held = null
    onShownChanged: if (!shown) held = null

    // its outline from one side of the opening to the other, "i" further in
    function outline(i) {
        const n = now, p = (v, w) => (v - x).toFixed(2) + " " + (up ? height + gap - w : w - gap).toFixed(2), c = Math.min(radius, (n.d - n.g) / 2)
        const L = n.l + i, R = n.r - i, G = n.g + i, D = n.d - i, q = Math.max(0, c - i), z = q * .4477, ta = Math.max(0, Math.min(c, n.topA) - i), tb = Math.max(0, Math.min(c, n.topB) - i), ya = ta ? G : n.g, yb = tb ? G : n.g
        const ua = n.lipA && i < 1 ? -i : 0, ub = n.lipB && i < 1 ? -i : 0      // the line runs on from the last row of the bar, the colour begins below it
        return `M${p(n.a - n.lipA + (n.lipA ? 0 : i), ua)}C${p(n.a + n.waistA + i, ua)} ${p(n.a + n.waistA + i, ya)} ${p(n.a - n.flareA + (ta ? 0 : i), ya)}L${p(L + ta, ya)}C${p(L + ta * .4477, ya)} ${p(L, ya + ta * .4477)} ${p(L, ya + ta)}`
            + `L${p(L, D - q)}C${p(L, D - z)} ${p(L + z, D)} ${p(L + q, D)}L${p(R - q, D)}C${p(R - z, D)} ${p(R, D - z)} ${p(R, D - q)}`
            + `L${p(R, yb + tb)}C${p(R, yb + tb * .4477)} ${p(R - tb * .4477, yb)} ${p(R - tb, yb)}L${p(n.b + n.flareB - (tb ? 0 : i), yb)}C${p(n.b - n.waistB - i, yb)} ${p(n.b - n.waistB - i, ub)} ${p(n.b + n.lipB - (n.lipB ? 0 : i), ub)}`
    }
    Item {      // stands in for the panel: its shadow and the light on its shoulders
        visible: form.shown && Theme.material.shade > 0; x: form.now.l - form.x; width: form.now.r - form.now.l; height: form.now.d - form.now.g; y: form.up ? form.height + form.gap - form.now.d : form.now.g - form.gap
        readonly property real round: Math.min(form.radius, height / 2)
        readonly property real topLeftRadius: Math.min(round, form.now.topA); readonly property real topRightRadius: Math.min(round, form.now.topB); readonly property real bottomLeftRadius: round; readonly property real bottomRightRadius: round
        Rim { hangs: true; gapFrom: form.up ? 0 : form.now.a - form.now.flareA - form.now.l; gapTo: form.up ? 0 : form.now.b + form.now.flareB - form.now.l }
    }
    Shape {
        visible: form.shown; width: form.width; height: form.height; preferredRendererType: Shape.CurveRenderer
        // as a Rectangle does it: the line does not lie on the colour but beside it
        ShapePath { strokeWidth: -1; fillColor: form.color; PathSvg { path: form.shown ? form.outline(1) + "Z" : "" } }
        ShapePath { strokeWidth: 1; strokeColor: form.line; fillColor: "transparent"; capStyle: ShapePath.FlatCap; PathSvg { path: form.shown ? form.outline(.5) : "" } }
        ShapePath { strokeWidth: 1; strokeColor: Qt.alpha(Theme.material.gloom, Theme.material.rind); fillColor: "transparent"; capStyle: ShapePath.FlatCap; PathSvg { path: form.shown && Theme.material.rind > 0 ? form.outline(-.5) : "" } }
    }
    Grain { width: form.width; height: form.height; path: active && form.shown ? form.outline(1) + "Z" : ""; place: Qt.point(form.x, form.y) }

    // ---- what is in it stands where it will be from the start and is never squeezed
    Item {
        id: view
        readonly property real deep: form.now.d - form.now.g
        x: form.now.l - form.x; width: form.now.r - form.now.l; clip: !form.still
        y: form.up ? form.height + form.gap - form.now.d : form.now.g - form.gap; height: deep
        opacity: form.filled; visible: opacity > 0
        Item { id: inside; x: -view.x; y: -view.y; width: form.width; height: form.height }
    }

    // ---- the same form for the blur, the neck in rows
    function row(n) {
        const o = now, s = Math.max(0, Math.min(1, (n + .5) / Math.max(1, o.g))), t = .5 - Math.sin(Math.asin(1 - 2 * s) / 3), u = 1 - t
        const at = (p, q, w) => u * u * u * p + 3 * u * t * q + t * t * t * w
        return [Math.round(at(o.a - o.lipA, o.a + o.waistA, o.a - o.flareA)), Math.round(at(o.b + o.lipB, o.b - o.waistB, o.b + o.flareB))]
    }
    readonly property Region region: Region { regions: form.shown && Theme.sheer ? [body, ...neck.instances] : [] }
    Region {
        id: body
        readonly property int round: Math.round(Math.min(form.radius, (form.now.d - form.now.g) / 2))
        x: Math.round(form.now.l); width: Math.round(form.now.r) - x; height: Math.round(form.now.d) - Math.round(form.now.g); y: form.up ? Math.round(form.edge - form.now.d) : Math.round(form.edge + form.now.g)
        bottomLeftRadius: form.up ? Math.min(round, form.now.topA) : round; bottomRightRadius: form.up ? Math.min(round, form.now.topB) : round
        topLeftRadius: form.up ? round : Math.min(round, form.now.topA); topRightRadius: form.up ? round : Math.min(round, form.now.topB)
    }
    Variants {
        id: neck; model: form.shown && Theme.sheer ? Array.from({ length: Math.round(form.gap) }, (_, n) => n) : []
        Region {
            required property int modelData
            readonly property var span: form.row(modelData)
            x: span[0]; width: modelData < form.now.g ? span[1] - span[0] : 0; height: 1; y: Math.round(form.up ? form.edge - 1 - modelData : form.edge + modelData)
        }
    }
}
