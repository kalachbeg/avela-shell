pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "I18n.js" as T

// The calendar: what is written in the .ics files, and the reminders. The files are read and changed by session/calendar.py.
Singleton {
    id: root
    property var entries: []        // the days on show, sorted
    property var soon: []           // the next two weeks
    property var month: []          // this month, for the widget on the desktop, while eyes > 0
    property int eyes: 0
    onEyesChanged: if (eyes) look()
    property var one: []            // the chosen day, which may be outside the month on show
    property string chosen: ""
    property var bad: []            // files that could not be read
    property string gone: ""        // the title of what was removed just now
    property bool back: false       // it can still come back
    property string from: ""
    property string to: ""
    readonly property var here: Qt.locale()
    // day -> its entries
    readonly property var days: { const r = {}; for (const e of entries) for (let d = day(e.first), n = 0; iso(d) <= e.last && n < 400; d = shift(d, 1), n++) { const k = iso(d); if (r[k]) r[k].push(e); else r[k] = [e] } return r }
    onChosenChanged: { one = days[chosen] ?? []; look() }
    signal saved()
    signal failed()

    function iso(d) { return d.getFullYear() + "-" + String(d.getMonth() + 1).padStart(2, "0") + "-" + String(d.getDate()).padStart(2, "0") }
    function day(s) { const p = s.slice(0, 10).split("-"); return new Date(p[0], p[1] - 1, p[2]) }
    function shift(d, n) { return new Date(d.getFullYear(), d.getMonth(), d.getDate() + n) }
    function minutes(s) { return Number(s.slice(11, 13)) * 60 + Number(s.slice(14, 16)) }
    function clock(m) { return here.toString(new Date(2000, 0, 1, Math.floor(m / 60), m % 60), here.timeFormat(Locale.ShortFormat)) }
    function big(s) { return s.charAt(0).toLocaleUpperCase(here.name.replace("_", "-")) + s.slice(1) }
    function near(s) {      // "Today", "Tomorrow", else the date
        const t = new Date(), d = day(s); return s.slice(0, 10) === iso(t) ? T.tr("Today") : s.slice(0, 10) === iso(shift(t, 1)) ? T.tr("Tomorrow") : big(here.toString(d, "ddd d. MMM")) }
    // the time of an entry on one day
    function time(e, on) {
        if (e.allday) return e.first === e.last ? T.tr("All day") : here.toString(day(e.first), "d. MMM") + " – " + here.toString(day(e.last), "d. MMM")
        const a = clock(minutes(e.start)), b = clock(minutes(e.end))
        return e.start === e.end ? a : e.first === e.last ? a + " – " + b : on === e.first ? a + " →" : on === e.last ? "→ " + b : T.tr("All day")
    }

    // the colours of the palette, kept in the files under names that other programs know; without one: the main colour
    readonly property var names: [["", "Main colour"], ["khaki", "Butter"], ["darksalmon", "Terracotta"], ["palevioletred", "Rose"], ["mediumpurple", "Lavender"], ["cornflowerblue", "Sky"], ["mediumaquamarine", "Sea"], ["silver", "Stone"]]
    readonly property var palette: Colours.st.palette ?? []
    function shade(name) {
        const own = names.find(n => n[0] === name), p = own && palette.find(x => x[1] === own[1])
        if (p) return p[0]
        if (!name || own || !palette.length) return Theme.accent
        const c = Qt.color(name); if (!c.valid) return Theme.accent      // another program chose it: the nearest of ours
        if (c.hslSaturation < .1) return palette[palette.length - 1][0]
        const far = x => { const d = Math.abs(Qt.color(x[0]).hslHue - c.hslHue); return Math.min(d, 1 - d) }
        return palette.slice(0, -1).reduce((a, b) => far(b) < far(a) ? b : a)[0]
    }

    function ask(q) { if (helper.running) helper.write(JSON.stringify(q) + "\n"); else failed() }
    function show(a, b) { from = iso(a); to = iso(b); look() }
    function look() {
        if (from) ask({ do: "list", n: "shown", from: from, to: to })
        const t = new Date(); ask({ do: "list", n: "soon", from: iso(t), to: iso(shift(t, 13)) })
        if (eyes) ask({ do: "list", n: "month", from: iso(new Date(t.getFullYear(), t.getMonth(), 1)), to: iso(new Date(t.getFullYear(), t.getMonth() + 1, 0)) })
        if (chosen) ask({ do: "list", n: chosen, from: chosen, to: chosen })
    }
    function save(e) { ask(Object.assign({ do: "save" }, e)) }
    function remove(e, only) { gone = e.title || T.tr("Untitled"); ask(only ? { do: "delete", id: e.id, day: e.day } : { do: "delete", id: e.id }) }
    function undo() { back = false; ask({ do: "undo" }) }
    function tick(e) { ask({ do: "done", id: e.id, day: e.day, on: !e.done }) }

    function remind(e) {
        const t = [near(e.first) + (e.allday ? "" : " · " + time(e, e.first)), e.text].filter(x => x).join("\n")
        // stays for a minute; the notification centre keeps it
        Quickshell.execDetached(["busctl", "--user", "call", "--", "org.freedesktop.Notifications", "/org/freedesktop/Notifications", "org.freedesktop.Notifications", "Notify", "susssasa{sv}i", T.tr("Calendar"), "0", "office-calendar", e.title || T.tr("Untitled"), t.slice(0, 1000), "0", "0", "60000"])
    }
    function hear(line) {
        let m; try { m = JSON.parse(line) } catch (e) { return }
        if (m.do === "changed") look()
        else if (m.do === "remind") remind(m.entry)
        else if (m.do === "list" && !m.error) { if (m.n === "soon") soon = m.entries; else if (m.n === "month") month = m.entries; else if (m.n === chosen) one = m.entries; else if (m.n === "shown") { entries = m.entries; bad = m.bad } }
        else if (m.error) { console.warn("calendar:", m.error); failed() }
        else if (m.do === "save") saved()
        else if (m.do === "delete") { back = true; later.restart() }
    }
    Process {
        id: helper; running: true; stdinEnabled: true
        command: ["python3", "-I", Prefs.folder + "/session/calendar.py", "serve"]
        stdout: SplitParser { onRead: line => root.hear(line) }
        onExited: again.start()
    }
    Timer { id: again; interval: 5000; onTriggered: helper.running = true }
    Timer { id: later; interval: 8000; onTriggered: { root.back = false; root.ask({ do: "forget" }) } }
}
