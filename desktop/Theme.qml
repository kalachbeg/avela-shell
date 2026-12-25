pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Colours and sizes. The accent is the one the colour engine chose.
Singleton {
    readonly property color accent: store.accent
    readonly property color ink: "#f7f5f1"
    readonly property color soft: "#b3a99d"
    readonly property color surface: "#e61b1a19"
    readonly property int radius: 16
    function hover(on) { return Qt.alpha(ink, on ? .1 : 0) }

    FileView {
        path: Quickshell.env("HOME") + "/.config/avela-color.json"
        watchChanges: true; printErrors: false
        onFileChanged: reload()
        JsonAdapter { id: store; property string accent: "#c6c452" }
    }
}
