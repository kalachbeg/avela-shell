pragma Singleton
import QtQuick
import Quickshell

// Every program that the shell starts goes through here.
Singleton {
    // as a service the shell gives each one a unit of its own, as KDE does: it does not end with the shell, and when the memory runs out only the greedy one is closed
    readonly property bool units: Quickshell.env("AVELA_UNITS") === "1"
    // what the shell was told about itself is nobody else's business: a program from the menu does not get it
    readonly property var mine: ({ AVELA_DIR: null, AVELA_LIVE: null, AVELA_SHELL: null, AVELA_WAIT: null, AVELA_UNITS: null, AVELA_PAGE: null, QS_DISABLE_CRASH_HANDLER: null, MALLOC_CONF: null })
    function run(id, command, folder, foreign) {
        const name = id.replace(/[^A-Za-z0-9:_.]/g, c => "\\x" + c.charCodeAt(0).toString(16).padStart(2, "0")).slice(0, 150)
        Quickshell.execDetached({ command: units ? ["systemd-run", "--user", "--scope", "--quiet", "--collect", "--slice=app.slice", "--unit=app-avela-" + name + "-" + Date.now().toString(36) + ".scope", "--", ...command] : command, workingDirectory: folder ?? "", environment: foreign ? mine : ({}) })
    }
    // anything else that opens a window: a page of the settings, a folder, an address
    function go(command, folder) { const n = String(command[0]).split("/").pop(); run(n === "avela" || n === "sh" ? "avela-settings" : n, command, folder) }
    // a: an entry of the menu; act: one of its actions
    function app(a, act) {
        if (!a) return
        // the entry may belong to an older Avela with other settings
        if (a.id === "avela-settings") { Windows.starts(a.id); Start.go([Prefs.folder + "/bin/avela", "settings"]); return }
        const c = Array.from((act ?? a).command)
        if (!c.length) return
        if (a.runInTerminal && !act) run(a.id, ["python3", "-I", Prefs.folder + "/session/terminal.py", "run", ...c], a.workingDirectory, true)
        else { if (!act) Windows.starts(a.id); run(a.id, c, a.workingDirectory, true) }
    }
}
