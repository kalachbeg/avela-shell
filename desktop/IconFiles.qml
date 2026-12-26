pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Where the pictures of the chosen pack of icons lie. They are opened as files: by name one would get the picture that was read first, whatever pack and colour it is by now.
Singleton {
    id: root
    property var at: ({})      // name: path
    property var small: ({})   // the same for 8 to 24 px, where a program has a picture of its own for that
    readonly property string folder: Theme.home + "/.local/share/icons/"
    function look() { if (list.running) list.again = true; else list.running = true }
    Process {
        id: list; property bool again: false
        running: true; command: ["find", ...["hicolor/scalable/apps", "Avela/Plate/scalable/", "Avela/Style", "Avela/Brand/scalable/", "Avela/Brand/small/"].map(f => root.folder + f), "-name", "*.svg", "(", "-path", "*/Avela/*", "-o", "-name", "avela-*", ")"]
        stdout: StdioCollector { onStreamFinished: { const r = {}, s = {}; for (const l of text.split("\n")) if (l) (l.includes("/Brand/small/") ? s : r)[l.slice(l.lastIndexOf("/") + 1, -4)] = l; root.small = s; root.at = r } }
        onExited: if (again) { again = false; running = true }
    }
    Connections { target: Theme; function onPainted() { root.look() } }
}
