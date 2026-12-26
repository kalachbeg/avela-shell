pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Colours and sizes, the same as in Avela on Plasma. The colour engine writes both files.
Singleton {
    id: theme
    readonly property string home: Quickshell.env("HOME")
    readonly property color accent: store.accent
    readonly property color ink: { const m = store.parts?.text ? scheme.text().match(/\[Colors:Window\][^\[]*?ForegroundNormal=(\d+),(\d+),(\d+)/) : null; return m ? Qt.rgba(m[1] / 255, m[2] / 255, m[3] / 255, 1) : "#f7f5f1" }
    readonly property bool oneClick: /^\[KDE\]\n(?:(?!\[).*\n)*?SingleClick=true/m.test(scheme.text())      // files open with one click
    signal painted()      // new colours are in place, the icons too
    readonly property color dim: Qt.alpha(ink, material.quiet)
    readonly property color dark: "#1f1a16"      // text on the accent
    readonly property color fill: Qt.darker(accent, 1.12)
    readonly property color soft: material.hushed
    readonly property color base: { const m = scheme.text().match(/\[Colors:Window\][^\[]*?BackgroundNormal=(\d+),(\d+),(\d+)/); return m && Math.max(m[1], m[2], m[3]) < 90 ? Qt.rgba(m[1] / 255, m[2] / 255, m[3] / 255, 1) : "#1a1915" }      // text is light, so never a light scheme
    readonly property Material material: Material { kind: Prefs.surface; wish: Prefs.clear; rough: Prefs.grain; base: theme.base; ink: theme.ink; soft: "#b3a99d" }
    readonly property color surface: material.surface      // in front of anything
    function glass(behind) { return material.fill(behind) }      // in front of what is known, see Behind.qml
    readonly property color edge: material.edge      // the line around a surface; the light on it is drawn by Rim.qml
    readonly property real grain: material.grain     // of Grain.qml, 0 for none
    readonly property bool sheer: material.sheer     // whether to ask for blur
    function over(a) { return material.over(a) }     // how solid something is that was drawn with "a"
    readonly property color line: Qt.alpha(ink, .13)
    readonly property int radius: 14
    // movement: KDE's own speed of animations, 0 is off. Durations go through ms(), "glide" is the common curve: a quick start and a long soft end
    readonly property real pace: { const m = scheme.text().match(/^\[KDE\]\n(?:(?!\[).*\n)*?AnimationDurationFactor=([\d.]+)/m); return m && isFinite(m[1]) ? Number(m[1]) : 1 }
    function ms(n) { return Math.round(n * pace) }
    readonly property var glide: [.2, .85, .2, 1, 1, 1]
    readonly property int quick: ms(130)       // colours, a hover, small signs
    readonly property int settle: ms(260)      // something finds its new place or size
    readonly property int come: ms(340)        // a panel opens
    readonly property int go: ms(180)          // and closes
    readonly property int slow: ms(520)        // measured values

    FileView {
        path: home + "/.config/avela-color.json"
        watchChanges: true; printErrors: false
        onFileChanged: reload()
        JsonAdapter { id: store; property string accent: "#c6c452"; property var parts: ({}) }
    }
    FileView { id: scheme; onTextChanged: painted(); path: home + "/.config/kdeglobals"; watchChanges: true; printErrors: false; onFileChanged: reload() }
}
