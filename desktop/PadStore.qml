pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "I18n.js" as T

// The order, folders and hidden programs of the launchpad. Kept in ~/.config/avela-launchpad.json.
// layout: a program is its id, a folder is { id: "folder/1", name, apps: [ids] }. Programs that are not listed come last, by name.
Singleton {
    id: root
    property bool all: false      // hidden programs are shown too
    readonly property var byId: { const m = {}; for (const a of Search.all) m[a.id] = a; return m }
    readonly property var hidden: Array.isArray(store.hidden) ? store.hidden.filter(x => typeof x === "string") : []
    readonly property var layout: {      // the file may have been edited by hand
        const seen = {}, one = id => typeof id === "string" && id !== "" && !id.startsWith("folder/") && !seen[id] && (seen[id] = true)
        const r = []
        for (const e of Array.isArray(store.layout) ? store.layout : []) {
            if (one(e)) r.push(e)
            else if (e && Array.isArray(e.apps) && /^folder\/\d+$/.test(e.id) && !seen[e.id]) { seen[e.id] = true; r.push({ id: e.id, name: String(e.name ?? ""), apps: e.apps.filter(one) }) }
        }
        return [...r, ...Search.all.map(a => a.id).filter(one)]
    }
    function shows(id) { return byId[id] !== undefined && (all || !hidden.includes(id)) }
    readonly property var folders: { const m = {}; for (const e of layout) if (e.id) m[e.id] = { name: e.name || T.tr("Folder"), apps: e.apps.filter(shows) }; return m }
    readonly property var keys: layout.filter(e => e.id ? folders[e.id].apps.length > 0 : shows(e)).map(e => e.id ?? e)
    readonly property int away: hidden.filter(id => byId[id] !== undefined).length

    function save(l) { store.layout = l; file.writeAdapter() }
    // the programs on the screen in a new order; what is not shown keeps its place
    function sorted(l, order) {
        const entry = {}; for (const e of l) entry[e.id ?? e] = e
        const next = order.filter(k => entry[k] !== undefined), moving = {}; for (const k of next) moving[k] = true
        return l.map(e => moving[e.id ?? e] ? entry[next.shift()] : e)
    }
    function arrange(order) { save(sorted(layout, order)) }
    function without(l, id) {      // a folder with one program left is no folder any more
        const r = []
        for (const e of l) {
            if (e === id) continue
            if (!e.id || !e.apps.includes(id)) { r.push(e); continue }
            const rest = e.apps.filter(x => x !== id)
            if (rest.length > 1) r.push(Object.assign({}, e, { apps: rest })); else r.push(...rest)
        }
        return r
    }
    // puts a program into a folder, or makes one with the program it was dropped on. Returns the id of a new folder.
    function join(target, id) {
        if (target === id || !byId[id]) return ""
        let made = ""
        save(without(layout, id).map(e => {
            if (e.id === target) return Object.assign({}, e, { apps: [...e.apps, id] })
            if (e !== target) return e
            made = "folder/" + (1 + Math.max(0, ...layout.map(x => x.id ? Number(x.id.slice(7)) : 0)))
            return { id: made, name: guess(target, id), apps: [target, id] }
        }))
        return made
    }
    // out of its folder, behind it; with an order of the screen, to the place it has there
    function takeOut(folder, id, order) {
        const old = layout.find(e => e.id === folder); if (!old) return
        const left = without(layout, id), i = left.findIndex(e => e.id === folder || old.apps.includes(e)), rest = left[i]
        left.splice(i + 1, 0, id)
        save(order ? sorted(left, order.map(k => k === folder ? rest.id ?? rest : k)) : left)
    }
    function arrangeIn(folder, ids) { save(layout.map(e => e.id === folder ? Object.assign({}, e, { apps: [...ids, ...e.apps.filter(x => !ids.includes(x))] }) : e)) }
    function undo(folder) { save([].concat(...layout.map(e => e.id === folder ? e.apps : [e]))) }
    function rename(folder, name) { if (folders[folder] && folders[folder].name !== name.trim()) save(layout.map(e => e.id === folder ? Object.assign({}, e, { name: name.trim().slice(0, 60) }) : e)) }
    function hide(id, on) { store.hidden = on ? [...hidden.filter(x => x !== id), id] : hidden.filter(x => x !== id); file.writeAdapter(); if (!away) all = false }
    function sort() { const n = k => folders[k]?.name ?? byId[k].name; arrange(keys.slice().sort((a, b) => n(a).localeCompare(n(b)))) }
    function guess(...ids) {      // a name for a new folder, from what the programs have in common
        const kinds = [["Game", "Games"], ["Development", "Development"], ["Graphics", "Pictures"], ["AudioVideo", "Sound and video"], ["Office", "Office"], ["Network", "Internet"], ["Settings", "Settings"], ["System", "System"], ["Utility", "Tools"]]
        const has = c => ids.filter(i => byId[i]?.categories.includes(c)).length
        const best = kinds.map(k => [has(k[0]), k[1]]).sort((a, b) => b[0] - a[0])[0]
        return T.tr(best[0] ? best[1] : "Folder")
    }
    FileView {
        id: file
        path: Quickshell.env("HOME") + "/.config/avela-launchpad.json"
        watchChanges: true; printErrors: false
        onFileChanged: reload()
        JsonAdapter { id: store; property var layout: []; property var hidden: [] }
    }
}
