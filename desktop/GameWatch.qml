import QtQuick
import Quickshell
import Quickshell.Io

// Finds a game that fills the screen, and holds what game mode changes for as long as it is on.
Scope {
    id: root
    // the window in front goes first, then one on another screen
    readonly property var full: { const l = Windows.list.filter(w => w.full && !w.minimized && w.here); return l.find(w => w.active) ?? l.find(w => before.key === w.id + " " + w.appId) ?? l[0] ?? null }
    property string key: ""
    readonly property var before: ({ key: "" })      // the same key, for the line above: read there without being asked again when it changes
    onFullChanged: { const k = full ? full.id + " " + full.appId : ""; if (k !== key) { before.key = k; key = k; settle.restart() } }
    readonly property bool wanted: Game.auto
    readonly property string rules: Game.yes.join("/")
    onRulesChanged: settle.restart()
    onWantedChanged: settle.restart()
    Component.onCompleted: { settle.restart(); mend.running = true }

    // it starts a moment after the window fills the screen, and stops a little later: many games flicker between sizes
    Timer { id: settle; property int tries: 0; interval: root.key && !Game.found ? 1200 : 4000; onTriggered: { tries = 0; root.judge() } }
    Timer { id: again; interval: 8000; onTriggered: root.judge() }
    function judge() {
        again.stop(); if (!full || !Game.auto) { leave(); Game.skipped = ""; return }
        const id = full.appId, app = DesktopEntries.heuristicLookup(id), is = app?.categories ?? []
        if (Game.yes.includes(id) || app && Game.yes.includes(app.id)) return take(app)
        if (!id || /^(steam|steamwebhelper|net\.lutris\.Lutris|lutris|heroic|com\.heroicgameslauncher\.hgl|com\.usebottles\.bottles)$/i.test(id) || ["WebBrowser", "AudioVideo", "Video", "Office", "Development", "System"].some(c => is.includes(c))) return leave()
        if (/^(steam_app_\d+|steam_proton|gamescope)$/i.test(id) || is.includes("Game")) return take(app)
        if (ask.running) return again.restart()
        ask.key = key; ask.exec(["python3", "-I", Prefs.folder + "/session/game.py", "sign", String(full.pid ?? 0), id])
    }
    function take(app) { Game.name = app?.name || full?.title || ""; Game.found = key }
    function leave() { Game.found = ""; Game.name = "" }
    // it may be a game that says so only through its process
    Process {
        id: ask; property string key; stdout: StdioCollector { id: said }
        onExited: { if (key !== root.key) settle.restart(); else if (said.text.trim() === "yes") root.take(null); else { root.leave(); if (++settle.tries < 3) again.restart() } }
    }

    // The helper undoes everything when it is told to stop, and also when the shell is gone: then its input ends.
    readonly property string wishes: [Game.effects ? "effects" : "", Game.power ? "power" : "", Game.awake ? "awake" : ""].filter(x => x).join(" ")
    onWishesChanged: if (hold.running) hold.stdinEnabled = false      // and anew with the new wishes
    readonly property bool on: Game.on
    onOnChanged: if (!on) hold.stdinEnabled = false; else if (!hold.running) hold.go()
    Process {
        id: hold; property int fails: 0
        function go() { stdinEnabled = true; exec(["python3", "-I", Prefs.folder + "/session/game.py", "hold", ...root.wishes.split(" ").filter(x => x)]) }
        onExited: code => { fails = code ? fails + 1 : 0; if (root.on && fails < 3) back.restart() }
    }
    Timer { id: back; interval: 500; onTriggered: if (root.on && !hold.running) hold.go() }
    Process { id: mend; command: ["python3", "-I", Prefs.folder + "/session/game.py", "mend"] }      // after a crash
}
