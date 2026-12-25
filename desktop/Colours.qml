pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The colour engine. A click shows at once; the latest one wins.
Singleton {
    id: root
    readonly property string engine: Prefs.folder + "/color/avela-color"
    property var st: ({ mode: "", accent: "", pick: 0, colors: [], palette: [], custom: "#d3b492" })
    property var next: null
    signal read()
    function refresh() { if (!ask.running && !apply.running && !next) ask.running = true }
    function choose(mode, arg, patch) { st = Object.assign({}, st, { mode: mode }, patch); next = [engine, mode, ...(arg === "" ? [] : [arg])]; go() }
    function go() { if (next && !apply.running) { const c = next; next = null; apply.exec(c) } }
    Process { id: ask; command: [root.engine, "status"]; stdout: StdioCollector { onStreamFinished: { if (root.next || apply.running) return; try { root.st = JSON.parse(text); root.read() } catch (e) { console.warn("colours:", e) } } } }
    Process { id: apply; onExited: { if (root.next) root.go(); else root.refresh() } }
}
