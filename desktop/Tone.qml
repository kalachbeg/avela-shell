pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire

// The equaliser and the quiet microphone, both made by session/sound.py.
Singleton {
    id: root
    property var st: null      // { noise, eq: { device: { on, preset, bands } }, missing: { noise, eq } }
    property var next: []      // what still has to be done
    readonly property bool busy: helper.running || next.length > 0
    // only the last of several quick changes to the same thing counts
    function ask(...args) {
        const same = a => a[0] === "eq" && args[0] === "eq" && a[1] === args[1] && a[2] === "own" && args[2] === "own"
        next = [...next.filter(a => !same(a)), args.map(String)]; go()
    }
    function go() { if (helper.running || !next.length) return; helper.command = [Prefs.folder + "/session/sound.py", ...next[0]]; next = next.slice(1); helper.running = true }
    function eq(device) { return st?.eq[device] ?? { on: false, preset: "flat", bands: [0, 0, 0, 0, 0] } }
    // it is on, but the part never came up: sound then goes past it
    function broken(on, node) { return on && settled && !Pipewire.nodes.values.some(n => n.name === node) }
    property bool settled: true
    onBusyChanged: if (busy) settled = false; else wait.restart()
    Timer { id: wait; interval: 3000; onTriggered: root.settled = true }
    Component.onCompleted: ask("look")
    Process {
        id: helper
        stdout: StdioCollector { onStreamFinished: { try { const d = JSON.parse(text); if (!root.next.length) root.st = d } catch (e) { } } }
        onExited: Qt.callLater(root.go)
    }
}
