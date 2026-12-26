import QtQuick

// What surfaces are made of: glass, noisy glass with a fine grain, or plain. Theme and the theme of the lock screen each hold one;
// everything Avela draws takes its fill, its edge, its grain and its wish for blur from here.
QtObject {
    id: it
    property string kind: "glass"
    property real wish: .1      // how much shows through, 0 to 1
    property real rough: .5     // how strong the grain is, 0 to 1
    property color base; property color ink; property color soft
    readonly property bool plain: kind === "plain"
    readonly property real clear: plain ? 0 : Math.max(0, Math.min(most, isFinite(wish) ? wish : .1))
    readonly property bool sheer: clear > 0      // something shows through, so what is behind has to be blurred
    readonly property real grain: kind === "noisy" ? .025 + .075 * Math.max(0, Math.min(1, isFinite(rough) ? rough : .5)) : 0      // opacity of the tile
    readonly property color surface: Qt.alpha(base, over(.9))
    readonly property color edge: Qt.alpha(ink, kind === "noisy" ? .2 : .13)
    // the same share for things that let more or less through than a panel does; .1 leaves everything as it was drawn
    function over(a) { return 1 - Math.min((1 - a) * clear / .1, Math.max(1 - a, clear)) }

    // Text stays readable: 4.5 to 1 on a raised tile of a panel in front of the worst there can be, pure white for light text and black for dark.
    function part(v) { return v <= .04045 ? v / 12.92 : Math.pow((v + .055) / 1.055, 2.4) }
    function light(c) { return .2126 * part(c.r) + .7152 * part(c.g) + .0722 * part(c.b) }
    function mix(a, b, n) { return Qt.rgba(a.r + (b.r - a.r) * n, a.g + (b.g - a.g) * n, a.b + (b.b - a.b) * n, 1) }
    function ground(n) { return mix(mix(base, day ? Qt.rgba(0, 0, 0, 1) : Qt.rgba(1, 1, 1, 1), n), ink, .1) }
    readonly property bool day: light(base) > light(ink)
    function apart(text, n) { const a = light(text) + .05, b = light(ground(n)) + .05; return a > b ? a / b : b / a }
    readonly property real most: { let n = .1; while (n < .4 && apart(ink, n + .01) >= 5.6) n += .01; return Math.round(n * 100) / 100 }
    // quieter text gets as much stronger as it has to
    readonly property real quiet: { let a = .68; if (clear > .1) while (a < 1 && apart(mix(ground(clear), ink, a), clear) < 4.55) a += .02; return Math.min(1, a) }
    readonly property color hushed: { let n = 0; if (clear > .1) while (n < 1 && apart(mix(soft, ink, n), clear) < 4.55) n += .05; return n ? mix(soft, ink, Math.min(1, n)) : soft }
}
