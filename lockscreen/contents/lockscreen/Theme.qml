pragma Singleton
import QtQuick

// The names of desktop/Theme.qml, filled from the colour scheme of KDE: here nothing of Quickshell is there to read files.
Item {
    id: theme
    SystemPalette { id: pal }
    function dark_(c) { return Math.max(c.r, c.g, c.b) < .36 }
    readonly property bool turned: bright(pal.window) > .7      // a light scheme: light text on a darkened picture all the same, the two change places
    readonly property color accent: turned ? Qt.tint(pal.highlight, Qt.alpha(ink, .45)) : pal.highlight
    readonly property color words: turned ? pal.window : pal.windowText
    readonly property color ink: (bright(words) + .05) / (bright(base) + .05) >= 4.5 ? words : "#f7f5f1"
    readonly property color bad: "#ff8a7a"
    readonly property color dim: Qt.alpha(ink, material.quiet)
    readonly property color dark: { const l = bright(fill) + .05; return l / (bright("#1f1a16") + .05) >= (bright("#f7f5f1") + .05) / l ? "#1f1a16" : "#f7f5f1" }
    function bright(c) { const f = x => x <= .04045 ? x / 12.92 : Math.pow((x + .055) / 1.055, 2.4), q = Qt.color(c); return .2126 * f(q.r) + .7152 * f(q.g) + .0722 * f(q.b) }
    readonly property color fill: Qt.darker(accent, 1.12)
    readonly property color solid: fill      // the buttons are not of glass here
    readonly property bool glassy: false
    readonly property color shine: "transparent"
    readonly property color soft: material.hushed
    readonly property color base: dark_(pal.window) ? pal.window : turned && dark_(pal.windowText) ? pal.windowText : "#1a1915"
    readonly property color line: Qt.alpha(ink, .13)
    readonly property int radius: 14
    readonly property Material material: Material { base: theme.base; ink: theme.ink; soft: Qt.tint(theme.base, Qt.alpha(theme.ink, .69)) }      // AvelaLock tells it which kind was chosen
    readonly property real grain: material.grain
    readonly property bool sheer: material.sheer
    function over(a) { return material.over(a) }
    // movement, as in desktop/Theme.qml
    property real pace: 1      // Pace.qml knows KDE's own speed
    function ms(n) { return Math.round(n * pace) }
    readonly property var glide: [.2, .85, .2, 1, 1, 1]
    readonly property int quick: ms(130)
    readonly property int settle: ms(260)
    readonly property int come: ms(340)
    readonly property int go: ms(180)
}
