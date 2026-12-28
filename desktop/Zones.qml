pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "I18n.js" as T

// How far other towns are from Greenwich time, for the world clock. session/zones.py is asked once for each, and again only when summer time begins or ends there.
Singleton {
    id: root
    property var known: ({})      // zone: [seconds, until] or null
    property var wanted: []
    function want(l) { const n = l.filter(z => !wanted.includes(z)); if (n.length) { wanted = [...wanted, ...n]; ask() } }
    function ask() { if (run.running) run.again = true; else if (wanted.length) run.exec(["python3", "-I", Prefs.folder + "/session/zones.py", "at", ...wanted.slice(-20)]) }
    Process { id: run; property bool again: false; stdout: StdioCollector { onStreamFinished: { try { root.known = Object.assign({}, root.known, JSON.parse(text)) } catch (e) { console.warn("zones:", e) } } } onExited: if (again) { again = false; Qt.callLater(root.ask) } }
    readonly property date now: Widgets.now
    onNowChanged: if (!run.running && wanted.some(z => known[z] && known[z][1] * 1000 <= now.getTime())) ask()
    // a date whose hours and minutes are those of the town; null as long as nothing is known
    function at(zone, t) { const k = known[zone]; return k ? new Date(t.getTime() + (k[0] + t.getTimezoneOffset() * 60) * 1000) : null }
    function apart(zone, t) { const k = known[zone]; return k ? k[0] / 60 + t.getTimezoneOffset() : 0 }      // minutes before us
    // names that are written another way; everything else is called as in the list of the system
    readonly property var names: ({ da: { Copenhagen: "København", Moscow: "Moskva", Rome: "Rom", Lisbon: "Lissabon", Vienna: "Wien", Prague: "Prag", Warsaw: "Warszawa", Athens: "Athen", Brussels: "Bruxelles", Bucharest: "Bukarest", "Mexico City": "Mexico City", Kolkata: "Kolkata", Singapore: "Singapore" },
        tr: { London: "Londra", Copenhagen: "Kopenhag", Moscow: "Moskova", Rome: "Roma", Lisbon: "Lizbon", Vienna: "Viyana", Prague: "Prag", Warsaw: "Varşova", Athens: "Atina", Brussels: "Brüksel", Bucharest: "Bükreş", Kolkata: "Kalküta", Singapore: "Singapur", Cairo: "Kahire", Sofia: "Sofya", Tehran: "Tahran", Baghdad: "Bağdat", Damascus: "Şam", Riyadh: "Riyad", Seoul: "Seul", Stockholm: "Stokholm", Istanbul: "İstanbul", Jerusalem: "Kudüs", Tbilisi: "Tiflis", Baku: "Bakü", Tashkent: "Taşkent" } })
    function town(zone) { const n = zone.split("/").pop().replace(/_/g, " "); return names[T.here().name.slice(0, 2)]?.[n] ?? n }
    // ---- all of them, for the list to choose from; read when it is opened
    property var towns: []
    function list() { if (!towns.length && !all.running) all.running = true }
    Process { id: all; command: ["python3", "-I", Prefs.folder + "/session/zones.py", "towns", T.here().name.slice(0, 2)]; stdout: StdioCollector { onStreamFinished: { try { root.towns = JSON.parse(text).map(t => ({ id: t[0], text: root.town(t[0]), sub: t[2], also: t[1] })).sort((a, b) => a.text.localeCompare(b.text)) } catch (e) { console.warn("zones:", e) } } } }
}
