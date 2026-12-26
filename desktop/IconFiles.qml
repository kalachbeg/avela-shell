pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Where the pictures of the chosen pack of icons lie. They are opened as files: by name one would get the picture that was read first, whatever pack and colour it is by now.
Singleton {
    id: root
    property var at: ({})      // name: path
    property var sized: ({})      // name: folder, for programs, settings and the bin. They have a picture for each of these sizes
    readonly property var steps: [16, 18, 20, 22, 24, 26, 28, 30, 32, 40, 48]
    function path(name, size) { const d = sized[name], s = d ? steps.find(v => v >= size) : undefined; return s ? `${folder}Avela/${d}/${s}/${name}.svg` : at[name] ?? "" }
    readonly property string folder: Theme.home + "/.local/share/icons/"
    function look() { if (list.running) list.again = true; else list.running = true }
    Process {
        id: list; property bool again: false
        running: true; command: ["find", ...["hicolor/scalable/apps", "Avela/Style", "Avela/Plate/scalable/", "Avela/Plate/48/", "Avela/Brand/scalable/", "Avela/Brand/48/"].map(f => root.folder + f), "-name", "*.svg", "(", "-path", "*/Avela/*", "-o", "-name", "avela-*", ")"]
        stdout: StdioCollector { onStreamFinished: { const r = {}, n = {}; for (const l of text.split("\n")) if (l) { const k = l.slice(l.lastIndexOf("/") + 1, -4), d = l.match(/\/(Brand|Plate)\/48\//); if (d) n[k] = d[1]; else r[k] = l } root.sized = n; root.at = r } }
        onExited: if (again) { again = false; running = true }
    }
    Connections { target: Theme; function onPainted() { root.look() } }
}
