pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The settings that belong to KDE: screens, mouse, keyboard, movement. A click shows at once; for each setting the latest one wins.
Singleton {
    id: root
    readonly property string helper: Prefs.folder + "/session/settings.py"
    property var s: ({ ready: false, screens: [], animations: true, pace: 1, buttons: "right", speed: 0, accel: true, natural: false, wheel: 1, touchnatural: false, touchpad: false, layout: "", layouts: "", layoutkey: "" })
    property var queue: ({})
    readonly property bool busy: apply.running || Object.keys(queue).length > 0
    function title(name) { const s = Quickshell.screens.find(s => s.name === name); return [s?.manufacturer, s?.model].filter(x => x && x !== "Unknown" && x !== "unknown").join(" ") || name }
    // keyboards by what somebody types, in any of our languages and without accents: whole languages before their variants
    function fold(t) { return t.toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "").replace(/ı/g, "i") }
    function seek(list, text) {
        const t = fold(text.trim()), near = l => Math.min(...l.names.filter(n => n.startsWith(t)).map(n => n.length))      // the shortest name is the closest
        const rank = l => l[0] === t ? 0 : (near(l) < Infinity ? 1 : 3) + (l[0].includes("(") ? 1 : 0)
        return list.map(l => Object.assign([...l], { names: [l[1], ...l[2].split("|")].map(fold) })).filter(l => l[0].includes(t) || l.names.some(n => n.includes(t))).sort((a, b) => rank(a) - rank(b) || (near(a) < Infinity ? near(a) - near(b) : 0))
    }
    // the keyboards in use, the main one first
    readonly property var boards: s.layouts.split(",").filter(l => l)
    function board(list) {
        if (boards.length < 2 && list.length > 1 && s.layoutkey === "") s = Object.assign({}, s, { layoutkey: "alt_shift_toggle" })      // the helper does the same
        set("layouts", list.join(","))
    }
    function boardSwitch(on) { s = Object.assign({}, s, { layoutkey: on ? "alt_shift_toggle" : "" }); send("layoutkey", ["set", "layoutkey", String(on)]) }
    function mainBoard(id) { board([id, ...(boards.includes(id) ? boards : boards.slice(1)).filter(l => l !== id)]) }
    readonly property string boardKey: s.layoutkey === "" ? "" : ({ alt_shift_toggle: "Alt+Shift", lalt_lshift_toggle: "Alt+Shift", win_space_toggle: "Win+Space", ctrl_shift_toggle: "Ctrl+Shift", ctrl_alt_toggle: "Ctrl+Alt", alt_space_toggle: "Alt+Space", caps_toggle: "Caps Lock" })[s.layoutkey] ?? s.layoutkey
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
