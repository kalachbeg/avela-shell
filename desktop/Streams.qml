pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import "I18n.js" as T

// The programs that play or record now, one entry for each; only followed while a list of them is on show.
Singleton {
    id: root
    property int watchers: 0
    property string held: ""      // the entry whose slider is being pulled: it stays
    property double since: 0      // the list was opened
    property var known: ({})      // key: { key, out, title, icon, streams: [{ node, id, what }], gone }
    property var order: []
    property var named: ({})      // names found by the helper, by process id
    readonly property var blank: ({ key: "", out: true, title: "", icon: "", streams: [], gone: 0 })
    readonly property var nodes: watchers > 0 ? Pipewire.nodes.values.filter(n => n.isStream && n.audio && !Sound.ours(n)) : []
    PwObjectTracker { objects: root.watchers > 0 ? [...root.nodes, ...Sound.devices] : [] }

    // names come from outside: one short line without control signs
    function clean(t) { return String(t ?? "").replace(/[\u0000-\u001f\u007f-\u009f\u200b-\u200f\u2028-\u202e\u2060-\u2069\ufeff]+/g, " ").replace(/\s+/g, " ").trim().slice(0, 80) }
    function odd(p) {      // says only what it was built with
        const bin = p["application.process.binary"] ?? "", name = p["application.name"] ?? ""
        return !p["pipewire.access.portal.app_id"] && (/^(wine|electron|java$|python)|preloader|\.exe$/i.test(bin) || /^wine|preloader|\.exe$/i.test(name) || /^chromium$/i.test(name) && !/^chrom/i.test(bin) && !DesktopEntries.heuristicLookup(bin))
    }
    function about(p) {      // [name, icon, key]
        if (/^(event|notification)$/i.test(p["media.role"] ?? "")) return [T.tr("System sounds"), "preferences-desktop-notification-bell", "system"]
        const app = p["pipewire.access.portal.app_id"] || p["application.id"] || "", icon = p["application.icon-name"] || p["application.icon_name"] || "", own = clean(p["application.name"] || p["node.name"]), said = named[p["application.process.id"]]
        const strange = odd(p), tries = strange ? [said?.name] : [app, p["application.process.binary"], own, icon]
        let e = app ? DesktopEntries.byId(app) : null; for (const t of tries) if (!e && t) e = DesktopEntries.heuristicLookup(clean(t))
        const bare = t => { const b = clean(t).replace(/\.exe$/i, "").replace(/([-_ ](win(32|64)|shipping|x64|x86(_64)?))+$/i, ""); return b.charAt(0).toUpperCase() + b.slice(1) }
        const title = clean(e?.name) || strange && (bare(said?.name) || !/^(wine|electron|java$|python|chromium$)|preloader/i.test(own) && bare(own)) || (strange && /wine|preloader/i.test(own) ? T.tr("Windows program") : own) || T.tr("Unknown program")
        const pic = [e?.icon, said?.icon, icon].find(i => i && (i === e?.icon || /^[\w.+-]+$/.test(i) && Quickshell.iconPath(i, true))) ?? (/wine|preloader|\.exe$/i.test(own + p["application.process.binary"]) ? "application-x-ms-dos-executable" : "applications-multimedia")
        return [title, pic, title.toLowerCase()]
    }
    function what(p, title) { const t = clean(p["media.name"]); return /^((audio|playback|record(ing)?|capture)[ -]?(stream)?|audiostream|input|output|.*\.exe|audio-src|alsa .*|)$/i.test(t) || t.toLowerCase() === title.toLowerCase() ? "" : t }

    readonly property var now: {
        const all = {}
        for (const n of nodes) {
            const p = n.properties; if (!n.ready || !p) continue
            if (p["node.link-group"] || p["stream.monitor"] === "true" || /peak/i.test(p["media.name"] ?? "") || p["node.name"] === "quickshell") continue      // filters and level meters
            const [title, icon, id] = about(p), key = (n.isSink ? "out:" : "in:") + id
            const e = all[key] ?? (all[key] = { key: key, out: n.isSink, title: title, icon: icon, streams: [], gone: 0 })
            e.streams.push({ node: n, id: n.id, what: what(p, title) })
        }
        return all
    }
    onNowChanged: merge()
    onWatchersChanged: if (watchers === 0) { known = {}; order = []; named = {} } else if (order.length === 0) since = Date.now()
    // what is new comes last, what stops keeps its place for a few seconds
    function merge() {
        const next = {}, at = Date.now()
        for (const key of order) {
            if (now[key]) next[key] = now[key]
            else { const old = known[key], gone = old.gone || at; if (at - gone < 6000 || held === key) next[key] = Object.assign({}, old, { streams: [], gone: gone }) }
        }
        for (const key in now) next[key] = now[key]
        known = next
        const keys = Object.keys(next); if (at - since < 700) keys.sort((a, b) => next[a].title.localeCompare(next[b].title))      // the first look: by name
        if (keys.join("\n") !== order.join("\n")) order = keys
    }
    Timer { interval: 700; repeat: true; running: root.watchers > 0 && root.order.some(k => root.known[k]?.gone); onTriggered: root.merge() }

    // ---- several streams of one program move together and keep their distance
    function level(e) { return Math.max(...e.streams.map(s => s.node?.audio?.volume ?? 0)) }
    function silent(e) { return e.streams.every(s => s.node?.audio?.muted ?? true) }
    function set(e, v) { const top = level(e); for (const s of e.streams) Sound.set(s.node?.audio, top > .005 ? s.node.audio.volume * v / top : v) }
    function mute(e) { const m = !silent(e); for (const s of e.streams) if (s.node?.audio) s.node.audio.muted = m }

    // ---- where they play: "" follows the chosen device
    property var sent: ({})      // stream id: serial number of the device
    function goal(n) { return Pipewire.linkGroups.values.find(g => g.source === n)?.target ?? null }
    function device(e) {      // the one it is heard on now
        const t = e.streams.length ? goal(e.streams[0].node) : null; if (!t) return null
        const name = (t.name ?? "").replace(/^avela\.eq\./, ""); return Sound.devices.find(d => d.isSink && d.name === name) ?? null
    }
    function bound(e) { return e.streams.length > 0 && e.streams.every(s => sent[s.id]) }
    function send(e, d) {
        const serial = d ? d.properties["object.serial"] : "-1"; if (!serial) return
        for (const s of e.streams) Quickshell.execDetached(["pw-metadata", String(s.id), "target.object", "--", String(serial), "Spa:Id"])
        again.restart()
    }
    function ask() { again.restart() }
    readonly property string ids: Object.values(now).map(e => e.streams.map(s => s.id).join(" ")).join(" ")
    onIdsChanged: if (watchers > 0) again.restart()
    Timer { id: again; interval: 250; onTriggered: { goals.running = true; root.name() } }
    Process {
        id: goals; command: ["pw-metadata", "-n", "default"]
        stdout: StdioCollector { onStreamFinished: { const to = {}, one = /id:(\d+) key:'target\.(?:object|node)' value:'(\d+)'/g; let m; while (m = one.exec(text)) to[m[1]] = m[2]; root.sent = to } }
    }
    function name() {
        const pids = nodes.filter(n => n.ready && n.properties && odd(n.properties)).map(n => n.properties["application.process.id"]).filter(p => /^\d+$/.test(p ?? "") && !named[p])
        if (pids.length && !helper.running) { helper.command = [Prefs.folder + "/session/sound.py", "who", ...new Set(pids)]; helper.running = true }
    }
    Process { id: helper; stdout: StdioCollector { onStreamFinished: { try { root.named = Object.assign({}, root.named, JSON.parse(text)) } catch (e) { } } } }
}
