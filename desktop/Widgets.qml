pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "I18n.js" as T

// The widgets on the desktop: which there are, which ones were put there, and where. Kept in ~/.config/avela/widgets.json; nothing of what is not there is loaded.
// A place is written as the nearer edge (or the middle) and the way from it, so that it survives another screen size: x: ["a" left | "m" middle | "z" right, pixels].
Singleton {
    id: root
    // looks: [name, words, sizes when not those of the kind, traits when not those of the kind]; a size is counted in places of the desktop icons, so both share one grid. bare: without a plate at first
    readonly property var kinds: [
        { id: "clock", name: T.tr("Clock"), icon: "clock", bare: true, first: "m", sizes: { s: [2, 1], m: [4, 2], l: [6, 3] }, looks: [["thin", T.tr("Thin")], ["tall", T.tr("Poster"), { s: [2, 2], m: [3, 3], l: [4, 4] }], ["dots", T.tr("Dots"), { s: [2, 1], m: [4, 2], l: [6, 3] }], ["pill", T.tr("Capsules"), { s: [2, 1], m: [4, 2], l: [6, 3] }], ["serif", T.tr("Classic")], ["fine", T.tr("Elegant")], ["words", T.tr("In words")], ["today", T.tr("Day and time")], ["column", T.tr("Column"), { s: [1, 2], m: [2, 3] }], ["lines", T.tr("Two lines"), { s: [2, 2], m: [3, 3], l: [4, 4] }], ["hands", T.tr("Hands"), { s: [2, 2], m: [3, 3], l: [4, 4] }, { round: true }], ["cut", T.tr("Cut letters"), { m: [4, 2], l: [6, 2] }], ["slice", T.tr("Sliced"), { s: [2, 1], m: [4, 2], l: [6, 3] }], ["square", T.tr("Square"), { s: [2, 2], m: [3, 3], l: [4, 4] }, { bare: false }], ["station", T.tr("Large numerals"), { s: [2, 2], m: [3, 3], l: [4, 4] }, { bare: false }], ["dial", T.tr("Quiet dial"), { s: [2, 2], m: [3, 3], l: [4, 4] }, { round: true }]] },
        { id: "calendar", name: T.tr("Calendar"), icon: "office-calendar", first: "m", sizes: { s: [2, 2], m: [3, 2], l: [3, 3] }, looks: [["day", T.tr("What is next")], ["month", T.tr("Month"), { s: [2, 2], m: [3, 3] }], ["week", T.tr("Week"), { m: [3, 1], l: [4, 2] }], ["date", T.tr("Big day"), { s: [2, 2], m: [3, 3] }]] },
        { id: "weather", name: T.tr("Weather"), icon: "weather-few-clouds", first: "m", sizes: { s: [2, 2], m: [3, 2], l: [3, 4] }, looks: [["plate", T.tr("Card")], ["curve", T.tr("Through the day"), { m: [3, 2], l: [4, 2] }], ["type", T.tr("Large letters"), { s: [2, 2], m: [3, 2], l: [4, 3] }], ["open", T.tr("Without a card"), { s: [2, 1], m: [3, 2] }, { bare: true }]] },
        { id: "music", name: T.tr("Music"), icon: "elisa", first: "m", sizes: { s: [2, 2], m: [3, 1], l: [3, 3] }, looks: [["cover", T.tr("Cover")], ["disc", T.tr("Record"), { s: [2, 2], m: [4, 2] }], ["title", T.tr("Large letters"), { m: [3, 2], l: [4, 2] }], ["wide", T.tr("Wide"), { m: [4, 1], l: [4, 2] }], ["level", T.tr("Sound level"), { m: [3, 1], l: [4, 2] }]] },
        { id: "system", name: T.tr("System"), icon: "utilities-system-monitor", first: "m", sizes: { s: [2, 2], m: [3, 1], l: [3, 2] }, looks: [["rings", T.tr("Rings"), { s: [2, 2], m: [3, 1] }], ["bars", T.tr("Bars"), { s: [2, 2], m: [3, 2] }], ["line", T.tr("Curve"), { s: [2, 2], m: [3, 2] }], ["panel", T.tr("Tall panel"), { l: [3, 4] }], ["list", T.tr("Short list"), { m: [2, 2], l: [3, 3] }], ["text", T.tr("All in text"), { l: [3, 4] }]] },
        { id: "battery", name: T.tr("Batteries"), icon: "battery", first: "m", sizes: { s: [2, 2], m: [3, 1] }, looks: [["rings", T.tr("Rings")], ["bars", T.tr("Bars"), { s: [2, 2], m: [3, 2] }], ["cells", T.tr("Filled"), { s: [2, 2], m: [3, 2] }]] },
        { id: "notes", name: T.tr("Notes"), icon: "knotes", first: "s", sizes: { s: [2, 2], m: [3, 2], l: [3, 3] }, looks: [["paper", T.tr("Paper"), null, { sheet: true }], ["hand", T.tr("Handwriting"), null, { sheet: true }], ["glass", T.tr("Card")], ["quote", T.tr("Large letters"), { m: [3, 2], l: [4, 3] }]] },
        { id: "focus", name: T.tr("Focus"), icon: Prefs.folder + "/assets/focus.svg", first: "s", sizes: { s: [2, 2], m: [3, 1] }, looks: [["dial", T.tr("Avocado")], ["time", T.tr("Large letters"), { s: [2, 2], m: [3, 2] }]] },
        { id: "photo", name: T.tr("Picture"), icon: "applications-graphics", own: true, first: "m", sizes: { s: [2, 2], m: [3, 2], l: [4, 3] }, looks: [["plain", T.tr("Whole")], ["print", T.tr("Print"), { s: [2, 2], m: [3, 3], l: [4, 4] }], ["round", T.tr("Round"), { s: [2, 2], m: [3, 3], l: [4, 4] }], ["arch", T.tr("Window"), { s: [2, 2], m: [2, 3], l: [3, 4] }]] },
        { id: "date", name: T.tr("Date"), icon: "gnome-calendar", first: "s", sizes: { s: [2, 2], m: [3, 2] }, looks: [["number", T.tr("Large number")], ["leaf", T.tr("Tear-off"), { s: [2, 2], m: [3, 3] }], ["week", T.tr("Week"), { m: [4, 1], l: [6, 1] }], ["open", T.tr("In letters"), { s: [3, 1], m: [4, 2], l: [6, 2] }, { bare: true }]] },
        { id: "greeting", name: T.tr("Greeting"), icon: "user-info", bare: true, first: "m", sizes: { s: [3, 1], m: [4, 2], l: [6, 3] }, looks: [["fine", T.tr("Elegant")], ["loud", T.tr("Loud")], ["hand", T.tr("Handwriting")]] },
        { id: "countdown", name: T.tr("Countdown"), icon: "ktimer", first: "s", sizes: { s: [2, 2], m: [3, 2] }, looks: [["number", T.tr("Large number")], ["line", T.tr("Line"), { s: [3, 1], m: [4, 1] }], ["open", T.tr("Without a card"), { m: [4, 2], l: [6, 3] }, { bare: true }]] },
        { id: "year", name: T.tr("Year"), icon: "merkuro-calendar", first: "m", sizes: { s: [2, 2], m: [4, 2] }, looks: [["dots", T.tr("Dots"), { s: [2, 2], m: [4, 2], l: [6, 2] }], ["bars", T.tr("Bars"), { s: [2, 2], m: [3, 2] }], ["percent", T.tr("Percent"), { s: [2, 2], m: [4, 1] }]] },
        { id: "world", name: T.tr("World clock"), icon: "marble", first: "m", sizes: { s: [2, 2], m: [3, 2], l: [3, 3] }, looks: [["rows", T.tr("List")], ["dials", T.tr("Dials"), { s: [2, 2], m: [3, 1], l: [4, 2] }], ["open", T.tr("One town"), { s: [2, 1], m: [4, 2] }, { bare: true }]] },
        { id: "todo", name: T.tr("To do"), icon: "kalarm", first: "m", sizes: { s: [2, 2], m: [3, 2], l: [3, 3] }, looks: [["list", T.tr("Card")], ["count", T.tr("With a count"), { m: [4, 2], l: [4, 3] }], ["paper", T.tr("Paper"), null, { sheet: true }]] },
        { id: "sun", name: T.tr("Sun and moon"), icon: "kweather", first: "m", sizes: { s: [2, 2], m: [3, 2] }, looks: [["arc", T.tr("Path of the sun")], ["moon", T.tr("Moon"), { s: [2, 2], m: [3, 1] }], ["open", T.tr("Large moon"), { s: [2, 2], m: [3, 3] }, { bare: true }]] },
        { id: "text", name: T.tr("Own words"), icon: "preferences-desktop-font", bare: true, first: "m", sizes: { s: [3, 1], m: [4, 2], l: [6, 3] }, looks: [["large", T.tr("Large")], ["quote", T.tr("Quote")], ["hand", T.tr("Handwriting")]] },
        { id: "apps", name: T.tr("Programs"), icon: "kmenuedit", first: "m", sizes: { s: [2, 2], m: [4, 1], l: [4, 2] }, looks: [["names", T.tr("With names")], ["icons", T.tr("Only icons"), { s: [2, 2], m: [3, 1], l: [4, 1] }], ["open", T.tr("Without a card"), { s: [2, 2], m: [4, 1], l: [6, 1] }, { bare: true }]] },
        { id: "games", name: T.tr("Games"), icon: "applications-games", first: "m", sizes: { s: [2, 2], m: [3, 2], l: [4, 2] }, looks: [["shelf", T.tr("Covers"), { s: [2, 2], m: [4, 2], l: [6, 2] }], ["list", T.tr("List"), { s: [2, 2], m: [3, 2], l: [3, 3] }], ["last", T.tr("Played last"), { m: [3, 2] }]] },
        { id: "commits", name: T.tr("Commits"), icon: "kdevelop", first: "l", sizes: { s: [2, 2], m: [4, 2], l: [6, 2] }, looks: [["grid", T.tr("Year")], ["number", T.tr("Today"), { s: [2, 2], m: [3, 2] }]] },
        { id: "code", name: T.tr("Projects"), icon: "folder", first: "m", sizes: { s: [2, 2], m: [3, 2], l: [3, 3] }, looks: [["list", T.tr("Card")], ["open", T.tr("One project"), { s: [3, 1], m: [4, 1] }, { bare: true }]] },
        { id: "cat", name: T.tr("Cat"), icon: "clock", bare: true, first: "m", sizes: { s: [2, 2], m: [3, 3] }, looks: [["sit", T.tr("With numbers")], ["dial", T.tr("With hands")]] },
        { id: "plant", name: T.tr("Plant"), icon: "preferences-desktop-wallpaper", bare: true, first: "s", sizes: { s: [2, 2], m: [3, 3] }, looks: [["flower", T.tr("Flower")], ["cactus", T.tr("Cactus")]] }
    ]
    readonly property var tones: [["accent", T.tr("Accent")], ["ink", T.tr("Quiet")], ["warm", T.tr("Warm")], ["cool", T.tr("Cool")], ["rose", T.tr("Rose")], ["pink", T.tr("Pink")], ["lilac", T.tr("Lilac")], ["mint", T.tr("Mint")]]      // the colour of what stands out
    readonly property var grounds: [["none", T.tr("None")], ["glass", T.tr("Glass")], ["solid", T.tr("Solid")], ["tint", T.tr("Coloured")]]
    // what a design is by itself: round, on nothing (bare), on a coloured sheet (sheet), or with a ground of its own that is not changed (own)
    function trait(e, what) { const k = kind(e.kind); return !!(k && (look(e)[3]?.[what] ?? k[what])) }
    function ground(e) { return e.ground ?? (trait(e, "own") ? "none" : trait(e, "round") ? "glass" : e.plate === true ? "glass" : e.plate === false || trait(e, "bare") ? "none" : trait(e, "sheet") ? "tint" : "glass") }
    readonly property var names: ({ s: T.tr("Small"), m: T.tr("Medium"), l: T.tr("Large") })
    function kind(id) { return kinds.find(k => k.id === id) ?? null }
    function look(e) { const k = kind(e.kind); return k.looks.find(l => l[0] === e.look) ?? k.looks[0] }
    function cells(e) { const k = kind(e.kind), own = look(e)[2] ?? {}; return own[e.size] ?? k.sizes[e.size] ?? Object.values(own)[0] ?? Object.values(k.sizes)[0] }
    function sizes(e) { const own = look(e)[2], k = kind(e.kind); return ["s", "m", "l"].filter(s => k.sizes[s] && (!own || own[s])) }
    function box(e) { const c = cells(e); return Qt.size(c[0] * Desk.cw - 10, c[1] * Desk.ch - 8) }

    // ---- what is there
    property bool on: true
    property var list: []
    property bool ready: false
    property var over: null      // one in the hand: { screen, place } where it would stand
    property string arrived: ""      // was put there just now
    property var gone: null      // what was removed last, it can still come back

    // ---- arranging them: every widget shows its handles, one of them is chosen and has the panel beside it (WidgetPanel.qml)
    property bool editing: false
    property string chosen: ""
    property var steps: []       // the list before each change, for "Undo"
    function edit(id) { steps = editing ? steps : []; chosen = id ?? ""; on = true; editing = true }
    function done() { editing = false; chosen = ""; if (aside) { aside = false; bare(false) } }
    // asked for from the settings: the windows step aside until it is done
    property bool aside: false
    function bare(on) { Quickshell.execDetached(["busctl", "--user", "call", "org.kde.KWin", "/KWin", "org.kde.KWin", "showDesktop", "b", on ? "true" : "false"]) }
    function arrange() { if (!editing) edit(""); if (!aside) { aside = true; bare(true) } }
    function note() { if (editing) steps = [...steps.slice(-39), list] }
    function undo() { if (!steps.length) return; const l = steps[steps.length - 1]; steps = steps.slice(0, -1); list = l; if (chosen && !find(chosen)) chosen = ""; save() }
    function copy(id) {
        const e = find(id), s = Quickshell.screens.find(s => s.name === e?.screen) ?? Quickshell.screens[0]; if (!e) return
        const all = layout(those(s), s.width, s.height), r = all[id], n = Object.assign({}, e, { id: fresh() }), p = clear(Qt.rect(r.x + 24, r.y + 24, r.width, r.height), Object.values(all), s.width, s.height), at = written(p, s.width, s.height)
        n.x = at[0]; n.y = at[1]; note(); list = [...list, n]; chosen = arrived = n.id; save()
    }
    // the next larger or smaller one
    function grow(id, by) { const e = find(id); if (!e) return; const s = sizes(e), i = s.indexOf(e.size) + by; if (s[i]) change(id, { size: s[i] }) }
    readonly property bool any: on && list.length > 0
    function find(id) { return list.find(e => e.id === id) ?? null }
    function change(id, what) { if (!("text" in what)) note(); list = list.map(e => e.id === id ? tidy(Object.assign({}, e, what)) : e); save() }
    function remove(id) { gone = find(id); if (!gone) return; note(); if (chosen === id) chosen = ""; list = list.filter(e => e.id !== id); save() }
    function back() { if (!gone) return; note(); list = [...list, gone]; gone = null; save() }
    function turn() { on = !on; save() }
    // for samples: one of Avela's own pictures that is not the wallpaper
    readonly property url picture: Picture.link(Prefs.folder + "/assets/wallpapers/avela-" + (/avela-ridges\./.test(Picture.file) ? "dunes" : "ridges") + ".jpg")
    function fresh() { let n = 1; while (list.some(e => e.id === "w" + n)) n++; return "w" + n }
    // place: [x, y] as they are written; without one it looks for room by itself
    function add(kind, look, size, screen, place) {
        const e = tidy({ id: fresh(), kind: kind, look: look, size: size, screen: screen === Quickshell.screens[0] ? "" : screen?.name ?? "" })
        const p = place ?? room(e, screen ?? Quickshell.screens[0]); e.x = p[0]; e.y = p[1]; note(); on = true; if (editing) chosen = e.id; list = [...list, e]; save(); return e.id
    }

    function known(d) { return typeof d === "string" && /^[12]\d{3}-\d\d-\d\d$/.test(d) && Cal.iso(Cal.day(d)) === d }      // a day that there is
    // only what is known and can be; the file may have been changed by hand or cut short
    function tidy(e) {
        const k = e && typeof e === "object" ? kind(e.kind) : null; if (!k) return null
        const side = p => Array.isArray(p) && ["a", "m", "z"].includes(p[0]) && isFinite(p[1]) ? [p[0], Math.round(Math.max(-9999, Math.min(9999, p[1])))] : ["m", 0], text = (t, n) => typeof t === "string" ? t.slice(0, n) : ""
        const r = { id: text(e.id, 20), kind: k.id, look: (k.looks.find(l => l[0] === e.look) ?? k.looks[0])[0], size: e.size, screen: text(e.screen, 60), x: side(e.x), y: side(e.y) }
        const s = sizes(r); if (!s.includes(r.size)) r.size = s.includes(k.first) ? k.first : s[0]
        if (typeof e.plate === "boolean") r.plate = e.plate
        if (Faces.find(e.face)) r.face = e.face      // its lettering, colour and ground, when they are not those of the design
        if (tones.some(t => t[0] === e.tone)) r.tone = e.tone
        if (grounds.some(g => g[0] === e.ground)) { r.ground = e.ground; r.plate = e.ground !== "none" }
        if (e.seconds === true) r.seconds = true
        if (text(e.file, 4000)) r.file = text(e.file, 4000)
        if (text(e.text, 1)) r.text = text(e.text, 20000)
        // what one kind alone has: a name and a day to count to, a list of things to do, towns, programs, folders with git in them
        const line = (t, n) => text(t, n).replace(/[\x00-\x1f\x7f]+/g, " "), some = (l, n, fit) => (Array.isArray(l) ? l : []).filter((v, i, a) => typeof v === "string" && fit.test(v) && a.indexOf(v) === i).slice(0, n)
        if (k.id === "countdown") { if (line(e.title, 1)) r.title = line(e.title, 60); for (const d of ["day", "from"]) if (known(e[d])) r[d] = e[d] }
        if (k.id === "todo") { const l = (Array.isArray(e.items) ? e.items : []).filter(i => i && line(i.t, 1).trim()).slice(0, 30).map(i => ({ t: line(i.t, 120), d: i.d === true })); if (l.length) r.items = l }
        if (k.id === "world") { const l = some(e.zones, 4, /^[A-Za-z0-9_+-]{1,30}(\/[A-Za-z0-9_+-]{1,30}){0,2}$/); if (l.length) r.zones = l }
        if (k.id === "commits" && typeof e.user === "string" && /^[A-Za-z0-9](?:[A-Za-z0-9-]{0,38})$/.test(e.user)) r.user = e.user
        if (k.id === "commits" || k.id === "code") { const l = some(e.folders, 20, /^\/[^\x00-\x1f]{1,1000}$/); if (l.length) r.folders = l }
        if (k.id === "games") { const l = some(e.from, 2, /^(steam|lutris)$/); if (l.length) r.from = l }
        if (Array.isArray(e.parts)) r.parts = some(e.parts, 8, /^[a-z]{1,12}$/)      // what it shows
        if (k.id === "apps") { const l = some(e.apps, 8, /^[^\/\x00-\x1f]{1,200}$/); if (l.length) r.apps = l }
        return r
    }
    property string last: ""      // as it is on the disk
    property bool broken: false
    function take(t) {
        if (t === last) return; last = t
        let d = null; try { d = JSON.parse(t) } catch (e) {}
        broken = !d || typeof d !== "object" || !Array.isArray(d.list); if (broken) { console.warn("widgets: the file is damaged"); ready = true; return }
        const seen = {}; list = d.list.slice(0, 60).map(tidy).filter(e => e && e.id && !seen[e.id] && (seen[e.id] = true)); on = d.on !== false; ready = true
    }
    function save() {
        if (broken) { broken = false; Quickshell.execDetached(["cp", "--", file.path, file.path + ".damaged"]) ; wait.restart(); return }      // before the first change to it
        last = JSON.stringify({ on: on, list: list }, null, 1) + "\n"; file.setText(last)
    }
    Timer { id: wait; interval: 400; onTriggered: root.save() }
    FileView {
        id: file; path: Quickshell.env("HOME") + "/.config/avela/widgets.json"; watchChanges: true; printErrors: false
        onFileChanged: reload()
        onLoaded: root.take(text())
        onLoadFailed: root.start()
    }
    // nothing is on the desktop until somebody puts it there, and an update changes nothing in this list
    property bool keeper: false
    onKeeperChanged: start()
    Connections { target: Prefs; function onReadyChanged() { root.start() } }
    function start() { if (Prefs.ready && keeper && !file.loaded) ready = true }

    // ---- places on a screen of this size. "others" are the rectangles that are taken
    readonly property int above: Desk.top + 4       // clear of the bar and of the dock
    readonly property int below: 72
    readonly property int edge: Desk.left + 5
    function where(e, w, h) {
        const b = box(e), at = (p, all, own) => p[0] === "a" ? p[1] : p[0] === "z" ? all - own - p[1] : (all - own) / 2 + p[1]
        return inside(Qt.rect(at(e.x, w, b.width), at(e.y, h, b.height), b.width, b.height), w, h)
    }
    function inside(r, w, h) { return Qt.rect(Math.round(Math.max(8, Math.min(w - r.width - 8, r.x))), Math.round(Math.max(above, Math.min(h - r.height - below, r.y))), r.width, r.height) }
    function written(r, w, h) {
        const one = (p, all, own) => { const m = p + own / 2 - all / 2; return Math.abs(m) < 1 ? ["m", 0] : Math.abs(m) < all / 8 ? ["m", Math.round(m)] : m < 0 ? ["a", Math.round(p)] : ["z", Math.round(all - own - p)] }
        return [one(r.x, w, r.width), one(r.y, h, r.height)]
    }
    function hits(a, b) { return a.x < b.x + b.width + 7 && b.x < a.x + a.width + 7 && a.y < b.y + b.height + 7 && b.y < a.y + a.height + 7 }
    // the nearest place where nothing else is
    function clear(r, others, w, h) {
        const good = p => { const q = inside(p, w, h); return others.some(o => hits(q, o)) ? null : q }
        const now = good(r); if (now) return now
        const xs = [r.x, edge, w - edge - r.width], ys = [r.y, above, h - below - r.height]; let best = null, far = 1e9
        for (const o of others) { xs.push(o.x - r.width - 10, o.x + o.width + 10, o.x); ys.push(o.y - r.height - 8, o.y + o.height + 8, o.y) }
        for (const x of xs) for (const y of ys) { const d = Math.hypot(x - r.x, y - r.y); if (d < far) { const q = good(Qt.rect(x, y, r.width, r.height)); if (q) { best = q; far = Math.hypot(q.x - r.x, q.y - r.y) } } }
        return best ?? inside(r, w, h)
    }
    // all of them on one screen: { id: rectangle }
    function layout(mine, w, h) { const r = {}, taken = []; for (const e of mine) { const p = clear(where(e, w, h), taken, w, h); r[e.id] = p; taken.push(p) } return r }
    // one that is held near a line of the grid, the middle, or the edge of a neighbour goes there
    function snap(held, others, w, h) {
        const r = inside(held, w, h)
        const near = (v, lines, reach) => lines.reduce((a, l) => Math.abs(l - v) < Math.abs(a - v) ? l : a, 1e9), pull = (v, mid, lines) => { if (Math.abs(v - mid) < 14) return mid; const l = near(v, lines); return Math.abs(l - v) < 11 ? l : v }
        const xs = [], ys = [h - below - r.height], right = r.x + r.width / 2 > w / 2
        for (let i = 0; i * Desk.cw < w / 2; i++) xs.push(right ? w - edge - r.width - i * Desk.cw : edge + i * Desk.cw)      // counted from the nearer side
        for (let i = 0; i * Desk.ch < h; i++) ys.push(above + i * Desk.ch)
        for (const o of others) { xs.push(o.x, o.x + o.width - r.width, o.x + o.width + 10, o.x - r.width - 10); ys.push(o.y, o.y + o.height - r.height, o.y + o.height + 8, o.y - r.height - 8) }
        return clear(Qt.rect(pull(r.x, (w - r.width) / 2, xs), pull(r.y, (h - r.height) / 2, ys), r.width, r.height), others, w, h)
    }
    function those(screen) { const first = screen === Quickshell.screens[0]; return list.filter(e => e.screen === screen?.name || first && !Quickshell.screens.some(s => s.name === e.screen)) }
    // for a new one: a clock belongs in the middle, everything else down the right side, where no icons are
    function room(e, screen) {
        const w = screen.width, h = screen.height, taken = Object.values(layout(those(screen), w, h)), b = box(e)
        const from = e.kind === "clock" ? Qt.rect((w - b.width) / 2, (h - b.height) / 2, b.width, b.height) : Qt.rect(w - edge - b.width, above, b.width, b.height)
        return written(clear(from, taken, w, h), w, h)
    }

    // ---- the time, for all that show it: one beat a minute, seconds only while somebody wants them
    property int eyes: 0
    property int quick: 0
    property date now: Moment.date()
    function tick() { now = Moment.date() }
    SystemClock { enabled: root.eyes > 0; precision: root.quick > 0 ? SystemClock.Seconds : SystemClock.Minutes; onDateChanged: root.tick() }
    onEyesChanged: if (eyes) tick()
    Connections { target: Moment; function onMoved() { root.tick() } }
}
