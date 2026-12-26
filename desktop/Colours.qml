pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The colour engine. A click shows at once; the latest one wins.
Singleton {
    id: root
    readonly property string engine: Prefs.folder + "/color/avela-color"
    property var st: ({ mode: "", accent: "", pick: 0, colors: [], palette: [], custom: "#d3b492", parts: {}, follow: {}, sets: [], set: "", style: "matte", styles: ["matte"], mark: "", marks: [] })
    property var queue: []      // choices that wait for the one being painted
    readonly property var next: queue[0] ?? null
    signal read()
    function refresh() { if (!ask.running && !apply.running && !next) ask.running = true }
    function choose(mode, arg, patch) { st = Object.assign({}, st, { mode: mode, set: "" }, patch); add([mode, ...(arg === "" ? [] : [arg])], c => /^(auto|palette|custom)$/.test(c[0])) }

    // folders, icons, text, terminal and surface: { text: "#b5a3d6", icons: "follow" }
    function part(changes) {
        const own = Object.assign({}, st.parts, changes); for (const k in own) if (own[k] === "follow") delete own[k]
        st = Object.assign({}, st, { parts: own, set: "" })
        add(["part", ...[].concat(...Object.entries(changes))], c => c[0] === "part" && c.every((k, i) => i % 2 === 0 || k in changes))
    }
    function reset() { st = Object.assign({}, st, { parts: {}, set: "" }); add(["reset"], c => c[0] === "part" || c[0] === "reset") }
    function mark(name) { st = Object.assign({}, st, { mark: name }); add(["mark", name], c => c[0] === "mark") }      // the sign of the start button
    function style(name) { st = Object.assign({}, st, { style: name }); add(["style", name], c => c[0] === "style") }      // matte, gloss, drawn or glass
    function pickSet(s) { st = Object.assign({}, st, { parts: s.parts, accent: s.accent, mode: "palette", lastPalette: s.accent, follow: s.shown, set: s.name }); add(["set", s.name], c => c[0] !== "style" && c[0] !== "mark") }

    // a newer choice of the same kind takes the place of one that still waits
    function add(c, old) { queue = [...queue.filter(q => !old(q)), c]; go() }
    function go() { if (next && !apply.running) { const c = next; queue = queue.slice(1); apply.exec([engine, ...c]) } }
    Process { id: ask; command: [root.engine, "status"]; stdout: StdioCollector { onStreamFinished: { if (root.next || apply.running) return; try { root.st = JSON.parse(text); root.read() } catch (e) { console.warn("colours:", e) } } } }
    Process { id: apply; onExited: { if (root.next) root.go(); else root.refresh() } }
}
