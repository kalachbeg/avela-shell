pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "I18n.js" as T

// The programs offered in the welcome, which of them are wanted, and how far they are. session/get.py fetches them, also when the welcome is long closed.
Singleton {
    id: root
    // [what for, [id, name, with what if it goes by another name, megabytes to fetch] ...]
    readonly property var groups: [
        [T.tr("Browser"), ["org.mozilla.firefox", "Firefox", "", 135], ["com.google.Chrome", "Chrome", "", 160], ["com.brave.Browser", "Brave", "", 240]],
        [T.tr("Messages"), ["com.rtosta.zapzap", "WhatsApp", "ZapZap", 145], ["com.discordapp.Discord", "Discord", "", 255], ["com.github.IsmaelMartinez.teams_for_linux", "Teams", "Teams for Linux", 145]],
        [T.tr("Music and pictures"), ["com.spotify.Client", "Spotify", "", 160], ["org.videolan.VLC", "VLC", "", 60], ["org.gimp.GIMP", "GIMP", "", 105]],
        [T.tr("Office"), ["org.libreoffice.LibreOffice", "LibreOffice", "", 335], ["org.onlyoffice.desktopeditors", "OnlyOffice", "", 440], ["org.mozilla.thunderbird", "Thunderbird", "", 135]],
        [T.tr("Games"), ["com.valvesoftware.Steam", "Steam", "", 40], ["com.heroicgameslauncher.hgl", "Epic Games", "Heroic", 325], ["com.usebottles.bottles", "Bottles", T.tr("For .exe files"), 195]]]
    readonly property var all: [].concat(...groups.map(g => g.slice(1)))
    function name(id) { return all.find(a => a[0] === id)?.[1] ?? id }

    property var wanted: []      // ticked, not begun yet
    property var there: []
    property bool shared: true
    property string why: "look"  // it cannot be done, or nobody has looked yet
    readonly property real size: wanted.reduce((n, id) => n + all.find(a => a[0] === id)[3], wanted.length && !shared ? 700 : 0)
    function tick(id) { wanted = wanted.includes(id) ? wanted.filter(x => x !== id) : [...wanted, id] }
    function look() { if (!ask.running) ask.exec(["python3", "-I", helper, "list"]) }
    function start() { if (!wanted.length) return; run.exec(["python3", "-I", helper, "add", ...wanted]); wanted = [] }
    readonly property string helper: Prefs.folder + "/session/get.py"
    Process { id: ask; stdout: StdioCollector { onStreamFinished: { try { const d = JSON.parse(text); root.there = d.there; root.shared = d.shared; root.why = d.why } catch (e) { console.warn("programs:", e) } } } }
    Process { id: run; onExited: file.reload() }

    // ---- how far it is
    property var s: ({ todo: [], now: "", part: 0, done: [], failed: [], why: "", ended: 0 })
    readonly property bool running: s.todo.length > 0 && !s.why
    readonly property int count: s.done.length + s.failed.length + s.todo.length
    readonly property string word: !running ? "" : s.now ? T.tr("%1 is being fetched").replace("%1", name(s.now)) + (count > 1 ? "  ·  " + T.tr("%1 of %2").replace("%1", s.done.length + s.failed.length + 1).replace("%2", count) : "") : T.tr("Your programs are being fetched")
    readonly property bool later: !String(Quickshell.env("XDG_DATA_DIRS") ?? "").includes("flatpak/exports")      // Flatpak itself is new here: this login does not know its programs yet
    Timer { id: icons; interval: 500; onTriggered: Theme.painted() }      // the new one has a picture of its own
    Timer { interval: 60000; repeat: true; running: root.s.why === "offline" && root.s.todo.length > 0; onTriggered: run.exec(["python3", "-I", root.helper, "on"]) }      // until there is a network
    signal ended()
    FileView {
        id: file; path: Theme.home + "/.local/state/avela/get.json"; watchChanges: true; printErrors: false; onFileChanged: reload()
        property bool known: false
        onLoaded: {
            let d; try { d = JSON.parse(text()) } catch (e) { return }
            const was = known && !root.s.ended, more = known && d.done.length > root.s.done.length; root.s = d; if (more) icons.start()
            if (!known && d.todo.length && d.why !== "space") run.exec(["python3", "-I", root.helper, "on"])      // left over from last time
            known = true; if (was && d.ended) root.ended()
        }
        onLoadFailed: known = true
    }
}
