import QtQuick

// What a widget stands on and the colours that can be read there: for the desktop (WidgetFrame.qml), the gallery and the settings (WidgetSample.qml) alike.
QtObject {
    id: skin
    property var it: ({})
    property var under: null          // how light the wallpaper is there, see Ground.qml
    readonly property var mat: Theme.material
    readonly property string ground: Widgets.ground(it)
    readonly property bool plate: ground !== "none"
    readonly property bool round: Widgets.trait(it, "round")
    readonly property bool own: Widgets.trait(it, "own")
    readonly property var free: Ground.ink(under)

    readonly property color colour: ({ warm: "#f0a54a", cool: "#58b4e6", rose: "#ee7ba4", pink: "#f5b3cd", lilac: "#c3b0f0", mint: "#a5dfc4", ink: plate ? Theme.ink : free.ink })[it.tone] ?? Theme.accent
    // a coloured sheet: the colour, softened until dark letters stand on it well
    readonly property bool plain: it.look === "paper" && !it.tone       // the note as it always was
    readonly property color sheet: { if (plain) return mat.mix(Theme.solid, mat.night ? Theme.ink : Theme.base, .42); const pale = Ground.pale; let n = .18, c = mat.mix(colour, pale, n); while (n < .8 && Ground.apart(mat.light(c), .012) < 7.5) { n += .06; c = mat.mix(colour, pale, n) } return c }
    readonly property color pen: plain ? Theme.textOn(sheet) : mat.mix(Qt.rgba(.07, .06, .06, 1), sheet, .06)
    // glass is as solid as the wallpaper needs for the quieter text on it: its bright places for light text, its dark ones for dark
    readonly property real solid: { if (ground !== "glass") return 1; const m = mat, g = under; if (!g) return .7; const e = (m.night ? g.high : g.low) ** .45, v = Qt.rgba(e, e, e, 1); let a = .66; while (a < .94 && (Ground.apart(m.light(m.mix(m.mix(v, Theme.base, a), Theme.ink, .68)), m.light(m.mix(v, Theme.base, a)))) < 5.4) a += .02; return a }

    readonly property color fill: ground === "tint" ? sheet : ground === "solid" ? Theme.base : Qt.alpha(Theme.base, solid)
    readonly property color back: ground === "tint" ? sheet : plate ? Theme.base : free.back
    readonly property color ink: ground === "tint" ? pen : plate ? Theme.ink : free.ink
    readonly property color dim: ground === "tint" ? Qt.alpha(pen, .78) : plate ? Theme.dim : Qt.alpha(free.ink, .86)
    readonly property color tint: ground === "tint" ? pen : it.tone === "ink" ? ink : Ground.tint({ back: back, ink: ink }, colour)
    // the colour itself, for areas that no text stands on
    readonly property color bright: ground === "tint" ? pen : colour

    function dress(item) {
        item.plate = Qt.binding(() => skin.plate); item.ink = Qt.binding(() => skin.ink); item.dim = Qt.binding(() => skin.dim); item.back = Qt.binding(() => skin.back); item.tint = Qt.binding(() => skin.tint); item.ground = Qt.binding(() => skin.ground)
    }
}
