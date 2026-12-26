pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Where the pictures of the chosen pack of icons lie. They are opened as files: by name one would get the picture that was read first, whatever pack and colour it is by now.
Singleton {
    id: root
    property var at: ({})      // name: path
    property var near: ({ small: {}, dock: {}, mid: {} })      // the same for up to 24, 32 and 48 px: programs, settings and the bin have pictures of their own there
    readonly property string folder: Theme.home + "/.local/share/icons/"
    function look() { if (list.running) list.again = true; else list.running = true }
    Process {
        id: list; property bool again: false
        running: true; command: ["find", ...["hicolor/scalable/apps", "Avela/Style", ...["Plate/scalable", "Plate/small", "Plate/dock", "Plate/mid", "Brand/scalable", "Brand/small", "Brand/dock", "Brand/mid"].map(d => "Avela/" + d + "/")].map(f => root.folder + f), "-name", "*.svg", "(", "-path", "*/Avela/*", "-o", "-name", "avela-*", ")"]
        stdout: StdioCollector { onStreamFinished: { const r = {}, n = { small: {}, dock: {}, mid: {} }; for (const l of text.split("\n")) if (l) (n[l.match(/\/(?:Brand|Plate)\/(\w+)\//)?.[1]] ?? r)[l.slice(l.lastIndexOf("/") + 1, -4)] = l; root.near = n; root.at = r } }
        onExited: if (again) { again = false; running = true }
    }
    Connections { target: Theme; function onPainted() { root.look() } }
}
