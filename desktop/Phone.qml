pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Your phone, through KDE Connect (session/phone.py). Looked at only while something shows it; nothing of it is kept.
Singleton {
    id: root
    property bool page: false          // the settings show it
    property string waits: ""          // the file window is open, or the files of the phone are being opened
    property string at: ""             // the one you chose, when there is more than one
    property var st: ({ state: "", devices: [] })
    property var word: ({ id: "", said: "" })      // how the last request went
    readonly property var mine: st.devices.filter(d => d.paired)
    readonly property var phone: mine.find(d => d.id === at) ?? mine[0] ?? null
    readonly property bool wanted: page || waits !== "" || Ui.popup === "control" || Ui.popup === "phone"
    onWantedChanged: if (!wanted) { word = { id: "", said: "" }; st = Object.assign({}, st, { devices: st.devices.map(d => Object.assign({}, d, { notes: [], music: null })) }) }
    function ask(what, id, more) { word = { id: "", said: "" }; if (what === "choose" || what === "browse") waits = what; helper.write(JSON.stringify(Object.assign({ do: what, id: id }, more)) + "\n") }
    function told(id, said) { return word.id === id && word.said === said }
    function battery(d) { return "battery-" + String(Math.round(d.charge / 10) * 10).padStart(3, "0") + (d.charging ? "-charging" : "") + "-symbolic" }
    function signal(d) { return "network-mobile-" + [0, 20, 40, 80, 100][d.bars] + "-symbolic" }
    function face(d) { return { tablet: "tablet", desktop: "computer", laptop: "computer-laptop", tv: "tv" }[d.type] ?? "smartphone" }
    // the files that are dropped on it
    function links(drop) { return drop.getDataAsString("text/uri-list").split(/\r?\n/).filter(l => l.startsWith("file:///")) }
    Timer { id: gone; interval: 5000; onTriggered: root.word = { id: "", said: "" } }
    Process {
        id: helper
        running: root.wanted; stdinEnabled: true; command: ["python3", "-I", Prefs.folder + "/session/phone.py", "watch"]
        stdout: SplitParser { onRead: line => {
            let d; try { d = JSON.parse(line) } catch (e) { return }
            if (d.said) { root.word = d; gone.restart(); root.waits = "" } else root.st = d
        } }
        onExited: root.waits = ""
    }
}
