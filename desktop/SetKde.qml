pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The settings that belong to KDE: screens, mouse, keyboard, movement. A click shows at once; for each setting the latest one wins.
Singleton {
    id: root
    readonly property string helper: Prefs.folder + "/session/settings.py"
    property var s: ({ ready: false, screens: [], animations: true, speed: 0, accel: true, natural: false, touchnatural: false, touchpad: false, layout: "" })
    property var queue: ({})
    readonly property bool busy: apply.running || Object.keys(queue).length > 0
    function title(name) { const s = Quickshell.screens.find(s => s.name === name); return [s?.manufacturer, s?.model].filter(x => x && x !== "Unknown" && x !== "unknown").join(" ") || name }
    function refresh() { if (!busy && !trial && !ask.running) ask.running = true }
    function set(key, value) { s = Object.assign({}, s, { [key]: value }); send(key, ["set", key, typeof value === "number" ? value.toFixed(2) : String(value)]) }
    function send(slot, args) { queue = Object.assign({}, queue, { [slot]: args }); go() }
    function go() {
        if (apply.running) return
        const slot = Object.keys(queue)[0]; if (slot === undefined) { refresh(); return }
        const rest = Object.assign({}, queue), args = rest[slot]; delete rest[slot]
        apply.exec(["python3", "-I", helper, ...args]); queue = rest
    }
    Process { id: ask; running: true; command: ["python3", "-I", root.helper, "state"]; stdout: StdioCollector { onStreamFinished: { if (root.busy || root.trial) return; try { root.s = JSON.parse(text) } catch (e) { console.warn("settings:", e) } } } }
    Process { id: apply; onExited: root.go(); stderr: StdioCollector { onStreamFinished: if (text) console.warn("settings:", text.trim()) } }

    // A screen change goes back by itself, unless you say that you can see it.
    property var trial: null      // { name, before, after }, both [mode, scale]
    property int left: 0
    function now(m) { return [m.modes.find(x => x.startsWith(m.width + "x" + m.height + "@") && Math.abs(Number(x.split("@")[1]) - m.rate) < .02) ?? `${m.width}x${m.height}@${m.rate}`, m.scale] }
    function show(name, mode, scale) { const [w, h, r] = mode.split(/[x@]/).map(Number); s = Object.assign({}, s, { screens: s.screens.map(m => m.name === name ? Object.assign({}, m, { width: w, height: h, rate: r, scale: scale }) : m) }) }
    function sendScreen(name, v) { send("screen " + name, ["screen", name, v[0], String(Number(v[1].toFixed(6)))]) }
    function tryScreen(name, mode, scale) {
        if (trial && trial.name !== name) undo()
        trial = { name: name, before: trial ? trial.before : now(s.screens.find(m => m.name === name)), after: [mode, scale] }
        left = 15; show(name, mode, scale); sendScreen(name, trial.after)
    }
    function keep() { trial = null }
    function undo() { const t = trial; trial = null; show(t.name, ...t.before); sendScreen(t.name, t.before) }
    Timer { running: root.trial !== null; interval: 1000; repeat: true; onTriggered: if (--root.left <= 0) root.undo() }
}
