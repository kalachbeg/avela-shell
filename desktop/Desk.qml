pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "I18n.js" as T

// The files on the desktop: what is there, where each one stands, and what can be done with them. session/files.py does the work on the disk.
// Places are kept in ~/.config/avela/desktop-icons.json as { name: [column, row] }.
Singleton {
    id: root
    readonly property bool on: Prefs.ready && Prefs.icons
    property var state: ({})      // the last answer: folder, items, and which helpers there are
    readonly property var items: on ? state.items ?? [] : []
    readonly property var byId: { const m = {}; for (const i of items) m[i.id] = i; return m }
    readonly property string folder: state.folder ?? ""

    // ---- what lies there. gio sleeps until something changes in the folder, only then the list is read again
    onOnChanged: if (on) read()
    Component.onCompleted: if (on) read()
    function read() { if (!on) return; if (list.running) list.again = true; else list.running = true }
    Process {
        id: list; property bool again: false; property string old
        command: ["python3", "-I", Prefs.folder + "/session/files.py", "list"]
        stdout: StdioCollector { onStreamFinished: { if (text === list.old) return; try { root.state = JSON.parse(text); list.old = text } catch (e) { console.warn("desktop:", e) } } }
        onExited: { if (again) { again = false; soon.restart() } }
    }
    Timer { id: soon; interval: 90; onTriggered: root.read() }
    Process {
        id: watch; running: root.on && root.folder !== ""; environment: ({ LC_ALL: "C" })
        command: ["gio", "monitor", "-d", root.folder]
        stdout: SplitParser { onRead: line => { if (!/: changed$/.test(line) && !soon.running) soon.start() } }      // a file that is being written says "changes done" at the end
        onStarted: soon.restart()
    }

    // ---- the grid. The view says how large it is; a place outside of it is kept for when the screen is larger again
    readonly property int cw: 116      // the size of a place, and where the first one is: clear of the bar, the dock has its room below
    readonly property int ch: 118
    readonly property int left: 12
    readonly property int top: 52
    property int columns: 0
    property int rows: 0
    readonly property int room: columns * rows
    property var taken: ({})      // the places below a widget, see WidgetLayer.qml: whoever stood there stands elsewhere, and comes back when it is gone
    readonly property int fit: room - Object.keys(taken).length
    readonly property int end: { let n = room - 1; while (n > 0 && taken[n]) n--; return n }
    readonly property int more: Math.max(0, items.length > fit ? items.length - fit + 1 : 0)      // these do not fit, the last place says so
    readonly property var cells: {
        const m = {}, full = Object.assign({}, taken), rest = [], put = (id, n) => { m[id] = n; full[n] = true }
        if (!room) return m
        if (more) full[end] = true
        for (const i of items) { const n = spot(places[i.id]); if (n >= 0 && !full[n]) put(i.id, n); else rest.push(i) }
        let n = 0; for (const id of sorted(rest, false)) { while (n < room && full[n]) n++; if (n === room) break; put(id, n) }
        return m
    }
    property var places: ({})
    function spot(p) { return Array.isArray(p) && Number.isInteger(p[0]) && Number.isInteger(p[1]) && p[0] >= 0 && p[1] >= 0 && p[0] < columns && p[1] < rows ? p[0] * rows + p[1] : -1 }
    function px(n) { return left + Math.floor(n / rows) * cw }
    function py(n) { return top + (n % rows) * ch }
    function at(n) { return [Math.floor(n / rows), n % rows] }
    onCellsChanged: Qt.callLater(keep)
    // new ones keep the place they got, gone ones are forgotten
    function keep() {
        if (!file.ready || !room || !state.items || !on) return
        const p = {}; for (const i of items) { if (Array.isArray(places[i.id])) p[i.id] = places[i.id]; else if (cells[i.id] !== undefined) p[i.id] = at(cells[i.id]) }
        for (const id of ahead) if (places[id]) p[id] = places[id]
        ahead = ahead.filter(id => !byId[id])
        save(p)
    }
    property var ahead: []      // have a place, but were not read yet
    function save(p) { if (JSON.stringify(p) === JSON.stringify(places)) return; places = p; if (file.ready) file.setText(JSON.stringify(p) + "\n") }
    FileView {
        id: file; property bool ready: false
        path: Quickshell.env("HOME") + "/.config/avela/desktop-icons.json"; printErrors: false; blockLoading: true
        onLoaded: { if (ready) return; try { const p = JSON.parse(text()); if (p && typeof p === "object" && !Array.isArray(p)) root.places = p } catch (e) {} ready = true; root.keep() }
        onLoadFailed: { ready = true; root.keep() }
    }
    // puts these at the wished places; where another one stands, the next free place is taken
    function put(ids, wished, gone) {
        const p = Object.assign({}, places), full = Object.assign({}, taken)
        for (const id in cells) if (!ids.includes(id) && id !== gone) { full[cells[id]] = true; p[id] = at(cells[id]) }
        if (more) full[end] = true
        ids.forEach((id, k) => { let n = Math.max(0, Math.min(room - 1, wished[k])); for (let i = 0; i < room && full[n]; i++) n = (n + 1) % room; full[n] = true; p[id] = at(n) })
        save(p)
    }
    function sorted(l, byType) {
        const rank = i => i.what === "folder" ? 0 : 1, kind = i => i.what === "program" ? "" : i.type
        const name = i => label(i).replace(/\d+/g, n => n.padStart(12, "0"))      // 9 comes before 10
        return l.slice().sort((a, b) => rank(a) - rank(b) || (byType ? kind(a).localeCompare(kind(b)) : 0) || name(a).localeCompare(name(b))).map(i => i.id)
    }
    function sort(byType) { const p = {}, free = Array.from({ length: room }, (_, n) => n).filter(n => !taken[n] && !(more && n === end)); sorted(items, byType).forEach((id, n) => { if (n < free.length) p[id] = at(free[n]) }); save(p) }

    // ---- how one looks. Signs that turn or hide text are left out, a name must not pretend to be another one
    function label(i) { return (i.label || i.name).replace(/[\u202a-\u202e\u2066-\u2069\u200e\u200f]/g, "").replace(/[\x00-\x1f\x7f]+/g, " ") }
    function icon(i) {
        const known = n => n && Quickshell.hasThemeIcon(n)
        if (i.what === "folder") return "folder"
        if (i.what === "program" || i.what === "link") return i.icon?.[0] === "/" || known(i.icon) ? i.icon : known((i.icon ?? "").replace(/\.(png|svg|xpm)$/, "")) ? i.icon.replace(/\.\w+$/, "") : i.what === "link" ? "text-html" : "application-x-executable"
        const t = i.type || "text/plain", main = t.split("/")[0]
        if (/opendocument.text|msword|wordprocessingml|rtf/.test(t) && !known(t.replace("/", "-"))) return "x-office-document"
        return [t.replace("/", "-"), main + "-x-generic", "text-x-generic"].find(known) ?? "text-x-generic"
    }
    function picture(i) { return i.what === "file" && i.size > 0 && i.size < 4e7 && /^image\/(png|jpeg|webp|gif|bmp|avif|jxl)$/.test(i.type) ? i.uri + "#" + i.stamp : "" }

    // ---- what is chosen
    property var chosen: []
    property string current: ""      // where the keys are
    readonly property var picked: chosen.filter(id => byId[id])
    function choose(ids, cur) { chosen = ids; current = cur ?? ids[0] ?? "" }
    function flip(id) { choose(chosen.includes(id) ? chosen.filter(x => x !== id) : [...chosen, id], id) }
    function uris(ids) { return ids.map(id => byId[id]?.uri).filter(u => u) }

    // ---- work on the disk
    Component { id: job; Process {
        id: one; property var then; property var stood      // where all of them were before
        stdout: StdioCollector { onStreamFinished: { let r = {}; try { r = JSON.parse(text) } catch (e) { r = { why: " " } } if (r.why || r.failed?.length) root.trouble(r.why ?? ""); if (r.back?.length) root.steps = [...root.steps.slice(-29), { what: one.command[3], back: r.back.reduce((l, b) => l.concat(b), []), stood: one.stood }]; if (one.then) one.then(r); root.read() } }
        onExited: destroy()
    } }
    function work(args, then) { job.createObject(root, { command: ["python3", "-I", Prefs.folder + "/session/files.py", ...args], then: then ?? null, stood: cells, running: true }) }
    function trouble(why) { Quickshell.execDetached(["notify-send", "-a", "Avela", "-i", "dialog-warning", "--", T.tr("That did not work"), why.trim().replace(/&/g, "&amp;").replace(/</g, "&lt;")]) }
    function idsOf(r) { return (r.made ?? []).filter(u => u.startsWith(folder + "/") && !u.slice(folder.length + 1).includes("/")).map(u => u.slice(u.lastIndexOf("/") + 1).replace(/[!$&'()*+,;=:@]/g, c => "%" + c.charCodeAt(0).toString(16).toUpperCase())) }      // an address, written like the ids
    // new ones get the place that was asked for and are chosen
    function made(r, cell, name, gone) {
        const ids = idsOf(r); if (!ids.length) return
        ahead = ids.filter(id => !byId[id])
        if (cell >= 0) put(ids, ids.map((_, k) => cell + k), gone)
        choose(ids); if (name) { naming = ids[0]; nameIt() }
    }
    function decode(n) { try { return decodeURIComponent(n) } catch (e) { return n } }
    property string naming: ""      // is to be named as soon as it is there
    onItemsChanged: Qt.callLater(nameIt)
    function nameIt() { if (naming && byId[naming] && cells[naming] !== undefined) { const id = naming; naming = ""; rename(id) } }

    function open(ids) { const l = uris(ids); if (l.length) work(["open", ...l], r => { if (r.ask?.length) show("ask", { list: r.ask }); else if (r.failed?.length === 1 && byId[ids[0]]?.what === "file") openWith(ids) }) }
    function openWith(ids) { const l = uris(ids); if (l.length) work(["apps", l[0]], r => show("with", { uris: l, apps: Array.isArray(r) ? r : [], point: data.point })) }
    function rename(id) { if (byId[id] && cells[id] !== undefined) show("rename", { id: id }) }
    function named(id, name) { const old = places[id]; work(["rename", byId[id].uri, name], r => made(r, old ? spot(old) : -1, false, id)) }
    function trash(ids) { const l = uris(ids); if (l.length) work(["trash", ...l]) }
    // ---- cut: they turn pale and stay until they are pasted, here or in Dolphin; session/cut.py ends when something else is copied
    readonly property var cut: knife.running ? knife.ids : []
    Process { id: knife; property var ids: []; onExited: code => { if (code === 1) root.trouble("") } }
    function take(ids) { const l = uris(ids); if (!l.length) return; knife.ids = ids; knife.exec(["python3", "-I", Prefs.folder + "/session/cut.py", ...l]) }
    function letGo() { knife.running = false }

    // ---- the way back, the latest first: files.py says how, places are ours
    property var steps: []
    property bool undoing: false
    readonly property string undoes: steps.length ? T.tr({ trash: "Move to trash", rename: "Rename", move: "Move here", copy: "Copy here", link: "Link here", folder: "New folder", text: "New text file" }[steps[steps.length - 1].what]) : ""
    function undo() {
        if (undoing || !steps.length) return
        const s = steps[steps.length - 1]; steps = steps.slice(0, -1); undoing = true
        work(["undo", ...s.back], r => { undoing = false; const l = idsOf(r); if (!l.length) return; ahead = l.filter(id => !byId[id]); const old = l.filter(id => s.stood[id] !== undefined); put(old, old.map(id => s.stood[id])); choose(l) })
    }

    function clip(ids) { const l = uris(ids); if (l.length) work(["clip", ...l]) }
    function paste(cell) { work(["clipped"], r => { if (r.files?.length) bring(r.cut ? "move" : "copy", "", r.files, cell, r.cut) }) }
    function bring(how, to, l, cell, cut) { work([how, to, ...l], r => { if (!to) made(r, cell); if (cut && !r.why) work(["pasted", ...l]) }) }
    function make(what, name, cell) { work([what, name], r => made(r, cell, true)) }

    // ---- the small window above everything: a menu, a new name, a question, a choice of programs
    property string mode: ""
    property var data: ({})
    function show(what, d, on) { Ui.popup = ""; mode = ""; data = d; mode = what; Ui.screen = on ?? Quickshell.screens[0]; Ui.popup = "desk" }

    readonly property bool canPaste: !!state.clip
    function menuFor(p, screen, byKey) {
        const ids = picked, one = ids.length === 1 ? byId[ids[0]] : null, l = [{ text: T.tr("Open it"), icon: "document-open-symbolic", run: () => open(ids) }]
        if (["file", "folder"].some(w => ids.every(id => byId[id].what === w))) l.push({ text: T.tr("Open with…"), icon: "system-run-symbolic", run: () => openWith(ids) })
        l.push(null)
        if (state.clip) l.push({ text: T.tr("Cut"), icon: "edit-cut-symbolic", run: () => take(ids) }, { text: T.tr("Copy"), icon: "edit-copy-symbolic", run: () => clip(ids) })
        if (one) l.push({ text: T.tr("Rename"), icon: "document-edit-symbolic", run: () => rename(one.id) })
        l.push({ text: T.tr("Move to trash"), icon: "user-trash-symbolic", run: () => trash(ids) })
        if (one && state.about) l.push(null, { text: T.tr("Properties"), icon: "document-properties-symbolic", run: () => Start.go(["kioclient", "openProperties", one.uri]) })
        show("menu", { point: p, entries: l, byKey: byKey }, screen)
    }
    function menuHere(p, cell, screen, main) {
        const l = [], settings = page => Start.go([Prefs.folder + "/bin/avela", "settings", page])
        if (main && on) {
            l.push({ text: T.tr("New folder"), icon: "folder-new-symbolic", run: () => make("folder", T.tr("New folder"), cell) }, { text: T.tr("New text file"), icon: "document-new-symbolic", run: () => make("text", T.tr("New text file") + ".txt", cell) })
            if (state.clip) l.push({ text: T.tr("Paste"), icon: "edit-paste-symbolic", run: () => paste(cell) })
            if (undoes) l.push({ text: T.tr("Undo") + ": " + undoes, icon: "edit-undo-symbolic", run: () => undo() })
            l.push(null, { text: T.tr("Open the folder"), icon: "document-open-folder-symbolic", run: () => work(["open", folder]) })
            if (state.terminal) l.push({ text: T.tr("Terminal here"), icon: "utilities-terminal-symbolic", run: () => Start.go(["konsole"], decode(folder.slice(7))) })
            l.push(null, { text: T.tr("Sort by name"), icon: "view-sort-ascending-symbolic", run: () => sort(false) }, { text: T.tr("Sort by type"), icon: "view-sort-symbolic", run: () => sort(true) }, null)
        }
        l.push({ text: T.tr("Add widget"), icon: "list-add-symbolic", run: () => Ui.toggle("widgets", screen) })
        if (Widgets.list.length) l.push({ text: T.tr("Edit widgets"), icon: "document-edit-symbolic", run: () => Widgets.edit() })
        if (Widgets.gone) l.push({ text: T.tr("Bring back: %1").replace("%1", Widgets.kind(Widgets.gone.kind).name), icon: "edit-undo-symbolic", run: () => Widgets.back() })
        l.push(null, { text: T.tr("Change wallpaper"), icon: "insert-image-symbolic", run: () => settings("wallpaper") }, { text: T.tr("Display settings"), icon: "video-display-symbolic", run: () => settings("screen") })
        if (main) l.push({ text: Prefs.icons ? T.tr("Hide icons") : T.tr("Show icons"), icon: Prefs.icons ? "view-hidden-symbolic" : "view-visible-symbolic", run: () => Prefs.set("icons", !Prefs.icons) })
        if (Widgets.list.length) l.push({ text: Widgets.on ? T.tr("Hide widgets") : T.tr("Show widgets"), icon: Widgets.on ? "view-hidden-symbolic" : "view-visible-symbolic", run: () => Widgets.turn() })
        show("menu", { point: p, entries: l }, screen)
    }
    function menuDrop(p, l, to, cell, screen) {
        const go = how => () => bring(how, to, l, cell)
        show("menu", { point: p, entries: [{ text: T.tr("Move here"), icon: "go-jump-symbolic", run: go("move") }, { text: T.tr("Copy here"), icon: "edit-copy-symbolic", run: go("copy") }, { text: T.tr("Link here"), icon: "insert-link-symbolic", run: go("link") }, null, { text: T.tr("Cancel"), icon: "dialog-cancel-symbolic", run: () => {} }] }, screen)
    }
}
