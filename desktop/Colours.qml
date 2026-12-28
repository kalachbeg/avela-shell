pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The colour engine. A click shows at once; the latest one wins.
Singleton {
    id: root
    readonly property string engine: Prefs.folder + "/color/avela-color"
    property var st: ({ mode: "", accent: "", pick: 0, colors: [], palette: [], lastPalette: "", custom: "#d3b492", parts: {}, own: {}, follow: {}, tones: "", looks: {}, sets: [], set: "", style: "normal", styles: ["normal"], mark: "", coat: "plain", marks: [], system: "", systems: ({}), ground: "dark", power: 100, ideas: [] })
    property var queue: []      // choices that wait for a free hand
    readonly property var next: queue[0] ?? null
    readonly property bool busy: next !== null || one.running || two.running
    readonly property bool matching: st.mode === "auto"      // the colours come from the wallpaper
    readonly property var looks: st.looks?.[st.mode] ?? {}      // the ways to mix the present colours, each with a colour for every part
    signal read()
    function refresh() { if (!ask.running && !busy) ask.running = true }
    function patch(p) { st = Object.assign({}, st, p) }
    // everything takes its colour from here: "auto" from the wallpaper, "palette" and "custom" from the one given
    function choose(mode, colour) {
        const tones = st.tones || "natural", t = st.looks?.[mode]?.[tones], known = t && (mode === "auto" || !colour)
        patch(Object.assign({ mode: mode, set: "", parts: {}, tones: tones }, known ? { accent: t.accent, follow: t } : colour ? { accent: colour, follow: {} } : {}, colour && mode !== "auto" ? { [mode === "custom" ? "custom" : "lastPalette"]: colour } : {}))
        add([mode, ...(colour ? [colour] : [])], c => !["style", "mark", "ground", "power"].includes(c[0]))
    }
    function match(on) { if (on) choose("auto"); else choose(st.custom && st.custom !== "#d3b492" ? "custom" : "palette") }      // without it the colour from before comes back
    function main(i) { patch({ pick: i, parts: {}, accent: st.colors[i] }); add(["auto", String(i)], c => c[0] === "auto" || c[0] === "part") }      // another colour of the picture as the main one
    function mix(name) { const t = looks[name]; patch(Object.assign({ tones: name, set: "", parts: {} }, t ? { accent: t.accent, follow: t } : {})); add(["tones", name], c => /^(tones|part|reset)$/.test(c[0])) }

    // folders, icons, text, terminal and surface: { text: "#b5a3d6", icons: "follow" }
    function part(changes) {
        const own = Object.assign({}, st.parts, changes); for (const k in own) if (own[k] === "follow") delete own[k]
        patch({ parts: own, set: "" })
        add(["part", ...[].concat(...Object.entries(changes))], c => c[0] === "part" && c.every((k, i) => i % 2 === 0 || k in changes))
    }
    function reset() { patch({ parts: {}, set: "", tones: st.tones || "natural" }); add(["reset"], c => /^(part|reset|mine)$/.test(c[0])) }
    function mine() { patch({ parts: st.own ?? {} }); add(["mine"], c => /^(part|reset|mine)$/.test(c[0])) }      // the own colours of the parts from before
    function mark(name) { patch({ mark: name }); add(["mark", name], c => c[0] === "mark") }      // the sign of the start button
    function coat(name) { patch({ coat: name }); add(["coat", name], c => c[0] === "coat") }      // what the sign is made of: plain, glass, ice
    function ground(name) { patch({ ground: name }); add(["ground", name], c => c[0] === "ground") }      // dark or light
    function power(n) { patch({ power: n }); add(["power", String(n)], c => c[0] === "power") }      // how strong they are, 0 to 200
    function glow(name) { patch({ glow: name }); add(["glow", name], c => c[0] === "glow") }      // a light round the windows: off, line, soft, wide
    function style(name) { patch({ style: name }); add(["style", name], c => c[0] === "style") }      // normal, light, dark or clear

    // A newer choice of the same kind takes the place of one that still waits. The engine notes it at once, tells how it looks and
    // only then paints; a second one may start meanwhile, the first then stops where it is.
    property int count: 0
    function add(c, old) { queue = [...queue.filter(q => !old(q)), c]; go() }
    function go() {
        const hand = !one.running ? one : !two.running ? two : null; if (!next || !hand || [one, two].some(h => h.running && !h.noted)) return      // in the order of the clicks
        const c = next; queue = queue.slice(1); hand.number = ++count; hand.noted = false; hand.exec([engine, "--tell", ...c])
    }
    function take(text, number) { if (number !== count || next) return; try { patch(JSON.parse(text)) } catch (e) { console.warn("colours:", e) } }
    component Hand: Process {
        property int number
        property bool noted
        stdout: SplitParser { onRead: line => { if (line[0] !== "{") return; noted = true; root.take(line, number); root.go() } }
        onExited: code => { if (root.next) root.go(); else if (code !== 0) root.refresh(); else if (!root.busy) root.read() }
    }
    Hand { id: one }
    Hand { id: two }
    Process { id: ask; command: [root.engine, "status"]; stdout: StdioCollector { onStreamFinished: { if (root.busy) return; try { root.patch(JSON.parse(text)); root.read() } catch (e) { console.warn("colours:", e) } } } }

    // ---- the shell keeps the colours in step: with the wallpaper, whoever changes it, and with an accent chosen in KDE's settings
    property bool keeper: false
    onKeeperChanged: if (keeper) look.restart()
    Connections { target: Picture; enabled: root.keeper; function onFileChanged() { look.interval = 60; look.restart() } }
    Connections { target: Theme; enabled: root.keeper; function onForeign() { look.interval = 700; look.restart() } }
    Timer { id: look; interval: 3000; onTriggered: { const h = [keep, also].find(p => !p.running); if (h) h.running = true; else restart() } }
    Process { id: keep; command: [root.engine] }
    Process { id: also; command: [root.engine] }      // the next wallpaper need not wait for the last one
    // chosen in another program: what is shown here would be old
    Connections { target: Theme; function onChosen() { if (root.st.mode && !root.busy) again.restart() } }
    Timer { id: again; interval: 250; onTriggered: root.refresh() }
}
