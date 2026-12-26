pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Where the icons lie that Avela paints in the chosen colour. They are opened as files: by name one would get the picture that was read first, whatever its colour is by now.
Singleton {
    id: root
    property var at: ({})      // name: path
    readonly property string folder: Theme.home + "/.local/share/icons/"
    function look() { if (list.running) list.again = true; else list.running = true }
    Process {
        id: list; property bool again: false
        running: true; command: ["find", root.folder + "hicolor/scalable/apps", root.folder + "Avela/Style", "-name", "*.svg", "(", "-path", "*/Style/*", "-o", "-name", "avela-*", ")"]
        stdout: StdioCollector { onStreamFinished: { const r = {}; for (const l of text.split("\n")) if (l) r[l.slice(l.lastIndexOf("/") + 1, -4)] = l; root.at = r } }
        onExited: if (again) { again = false; running = true }
    }
    Connections { target: Theme; function onPainted() { root.look() } }
}
