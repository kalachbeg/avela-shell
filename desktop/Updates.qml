pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "I18n.js" as T

// Looks for updates now and then, if you said yes in the settings. Never right after the login, never on a connection paid by amount (updates.py sees to that).
Singleton {
    id: root
    property int waiting: 0
    readonly property bool running: job.running
    readonly property bool sign: Prefs.updates === "on" && waiting > 0 || running
    readonly property string words: running ? T.tr("Installing updates") : waiting === 1 ? T.tr("One update is waiting") : T.tr("%1 updates are waiting").replace("%1", waiting)
    function open() { Quickshell.execDetached(["sh", "-c", 'quickshell ipc -p "$1" call settings open updates >/dev/null 2>&1 || AVELA_PAGE=updates exec quickshell -n -p "$1"', "sh", Prefs.folder + "/desktop/settings.qml"]) }
    IpcHandler { target: "updates"; function look(): void { file.reload(); job.look() } function waiting(): string { return `${root.waiting} ${root.running}` } }
    FileView {
        id: file; path: Quickshell.env("HOME") + "/.cache/avela/updates.json"; printErrors: false; watchChanges: true; onFileChanged: reload()
        onLoaded: { let d; try { d = JSON.parse(text()) } catch (e) { return } root.waiting = (d.packages?.length ?? 0) + (d.flatpaks?.length ?? 0) }
    }
    PackageJob {
        id: job; kind: "update"
        // the page tells it when you are looking at it, otherwise a message does
        onDone: s => { if (!Windows.active || Windows.active.appId !== "avela-settings") Quickshell.execDetached(["notify-send", "-a", "Avela", "-i", "system-software-update", s.result !== "failed" ? T.tr("The updates are installed") : words(s)[0], s.result !== "failed" ? "" : s.changed ? T.tr("It stopped in the middle.") : T.tr("Your system is as it was.")]) }
    }
    Timer { property bool late: false; running: Prefs.updates === "on"; repeat: true; interval: late ? 3600000 : 600000; onTriggered: { late = true; if (!root.running) look.running = true } }
    Process { id: look; command: ["python3", "-I", Prefs.folder + "/session/updates.py", "check", "--auto"] }
}
