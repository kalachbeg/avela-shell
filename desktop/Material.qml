import QtQuick

// What surfaces are made of: frosted, clear or grainy glass, or plain. Theme and the theme of the lock screen each hold one;
// everything Avela draws takes its fill, its light, its shadow and its wish for blur from here. Works for light and dark surfaces alike.
QtObject {
    id: it
    property string kind: "glass"      // glass (frosted), clear, noisy (grainy), plain
    property real wish: 1       // how much shows through, .25 to 1: the share of what the text on it allows
    property real rough: .5     // how strong the grain is, 0 to 1
    property bool blurred: true      // while game mode rests the blur everything is denser: glass never shows things sharp
    property bool able: true      // KWin before 6.7 cannot blur behind a layer: nothing shows through then, but the colour of what is behind stays in the glass
    property color base; property color ink; property color soft
    readonly property bool plain: kind === "plain"
    readonly property real part: plain ? 0 : Math.max(.25, Math.min(1, isFinite(wish) ? wish : 1)) * (blurred ? 1 : .25)
    readonly property bool sheer: !plain && able      // something shows through, so what is behind has to be blurred
    readonly property real grain: kind === "noisy" ? .025 + .075 * Math.max(0, Math.min(1, isFinite(rough) ? rough : .5)) : 0      // opacity of the tile

    // ---- the light on its edge: strongest at the top, a quiet line at the sides, hardly any below; outside a fine dark line and a shadow
    readonly property bool night: light(base) < light(ink)
    readonly property color gleam: night ? ink : mix(base, Qt.rgba(1, 1, 1, 1), .8)
    readonly property color gloom: night ? mix(base, Qt.rgba(0, 0, 0, 1), .8) : mix(ink, Qt.rgba(0, 0, 0, 1), .4)
    readonly property color edge: Qt.alpha(ink, kind === "noisy" ? .17 : .13)
    readonly property real rim: plain ? 0 : (kind === "clear" ? .46 : .32) * (night ? 1 : 1.8)
    readonly property real rind: plain ? 0 : night ? .34 : .16
    readonly property real shade: plain ? 0 : night ? .34 : .2

    // ---- the fill in front of "behind", the colour there that is hardest to read on; nothing known: the worst there can be
    readonly property color worst: night ? "#ffffff" : "#000000"
    readonly property color surface: fill(worst)
    function fill(behind) { return able ? Qt.alpha(base, 1 - part * most(behind)) : Qt.colorEqual(behind, worst) ? Qt.alpha(base, 1) : mix(base, behind, part * most(behind) * .55) }
    // for things that are drawn with a see-through of their own
    function over(a) { return able ? 1 - (1 - a) * part : 1 }

    // Text stays readable: 4.5 to 1 on a tile that lies on another, for quieter text too, see "quiet". As much shows through as that leaves room for.
    function lin(v) { return v <= .04045 ? v / 12.92 : Math.pow((v + .055) / 1.055, 2.4) }
    function light(c) { return .2126 * lin(c.r) + .7152 * lin(c.g) + .0722 * lin(c.b) }
    function mix(a, b, n) { return Qt.rgba(a.r + (b.r - a.r) * n, a.g + (b.g - a.g) * n, a.b + (b.b - a.b) * n, 1) }
    function apart(a, b) { const x = light(a), y = light(b); return (Math.max(x, y) + .05) / (Math.min(x, y) + .05) }
    function tile(behind, n) { return mix(mix(base, behind, n), ink, .12) }
    function reads(ground, a) { return apart(mix(ground, ink, a), ground) >= 4.6 }
    readonly property real cap: kind === "clear" ? .85 : .66
    function most(behind) {
        if (reads(tile(behind, cap), .95)) return cap
        let a = 0, b = cap; for (let i = 0; i < 7; i++) { const n = (a + b) / 2; if (reads(tile(behind, n), .95)) a = n; else b = n }
        return a
    }
    // the windows of KDE in per cent: readable even with a white window below; their faint headings have a fixed colour and need 3 to 1 on the wallpaper
    function windows(behind) { let n = .4; const faint = mix(base, ink, .59), ok = () => reads(mix(base, worst, n), 1) && apart(faint, mix(base, behind, n)) >= 3; while (n > 0 && !ok()) n -= .01; return Math.round(100 * part * Math.max(0, n)) }
    // quieter text gets as much stronger as it has to
    readonly property color ground: tile(worst, part * most(worst))
    readonly property real quiet: { let a = .68; if (sheer) while (a < 1 && !reads(ground, a)) a += .02; return Math.min(1, a) }
    readonly property color hushed: { let n = 0; if (sheer) while (n < 1 && apart(mix(soft, ink, n), ground) < 4.6) n += .05; return n ? mix(soft, ink, Math.min(1, n)) : soft }
}
