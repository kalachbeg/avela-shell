pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Colours and sizes, the same as in Avela on Plasma. The colour engine writes both files.
Singleton {
    readonly property string home: Quickshell.env("HOME")
    readonly property color accent: store.accent
    readonly property color ink: { const m = store.parts?.text ? scheme.text().match(/\[Colors:Window\][^\[]*?ForegroundNormal=(\d+),(\d+),(\d+)/) : null; return m ? Qt.rgba(m[1] / 255, m[2] / 255, m[3] / 255, 1) : "#f7f5f1" }
    readonly property bool oneClick: /^\[KDE\]\n(?:(?!\[).*\n)*?SingleClick=true/m.test(scheme.text())      // files open with one click
    signal painted()      // new colours are in place, the icons too
    readonly property color dim: Qt.alpha(ink, .68)
    readonly property color dark: "#1f1a16"      // text on the accent
    readonly property color fill: Qt.darker(accent, 1.12)
    readonly property color soft: "#b3a99d"
    readonly property color base: { const m = scheme.text().match(/\[Colors:Window\][^\[]*?BackgroundNormal=(\d+),(\d+),(\d+)/); return m && Math.max(m[1], m[2], m[3]) < 90 ? Qt.rgba(m[1] / 255, m[2] / 255, m[3] / 255, 1) : "#1a1915" }      // text is light, so never a light scheme
    readonly property color surface: Qt.alpha(base, .9)
    readonly property color line: Qt.alpha(ink, .13)
    readonly property int radius: 14

    FileView {
        path: home + "/.config/avela-color.json"
        watchChanges: true; printErrors: false
        onFileChanged: reload()
        JsonAdapter { id: store; property string accent: "#c6c452"; property var parts: ({}) }
    }
    FileView { id: scheme; onTextChanged: painted(); path: home + "/.config/kdeglobals"; watchChanges: true; printErrors: false; onFileChanged: reload() }
}
