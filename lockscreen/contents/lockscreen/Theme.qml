pragma Singleton
import QtQuick

// The names of desktop/Theme.qml, filled from the colour scheme of KDE: here nothing of Quickshell is there to read files.
Item {
    id: theme
    SystemPalette { id: pal }
    function dark_(c) { return Math.max(c.r, c.g, c.b) < .36 }
    readonly property color accent: pal.highlight
    readonly property color ink: Math.min(pal.windowText.r, pal.windowText.g, pal.windowText.b) > .7 ? pal.windowText : "#f7f5f1"
    readonly property color dim: Qt.alpha(ink, material.quiet)
    readonly property color dark: "#1f1a16"
    readonly property color fill: Qt.darker(accent, 1.12)
    readonly property color soft: material.hushed
    readonly property color base: dark_(pal.window) ? pal.window : "#1a1915"      // text is light, so never a light scheme
    readonly property color line: Qt.alpha(ink, .13)
    readonly property int radius: 14
    readonly property Material material: Material { base: theme.base; ink: theme.ink; soft: "#b3a99d" }      // AvelaLock tells it which kind was chosen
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
