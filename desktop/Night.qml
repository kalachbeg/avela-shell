pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The night light is KWin's own and is kept in kwinrc, so it is the same in Plasma. Three strengths; one that was set by hand counts as the nearest.
Singleton {
    id: root
    readonly property var heat: ({ light: 5500, medium: 4500, strong: 3400 })
    readonly property var kept: {
        const g = file.text().match(/^\[NightColor\]\n([^\[]*)/m)?.[1] ?? "", v = k => g.match(new RegExp("^" + k + "=(.*)$", "m"))?.[1]
        return { known: v("Active") !== undefined, on: v("Active") === "true", heat: Number(v("NightTemperature") ?? 4500) }
    }
    property var asked: ({})      // what was clicked, until the file has it
    readonly property bool on: asked.on ?? kept.on
    readonly property string warmth: asked.warmth ?? Object.keys(heat).reduce((a, b) => Math.abs(heat[b] - kept.heat) < Math.abs(heat[a] - kept.heat) ? b : a)
    function set(key, value) {
        if (key === "night") {
            asked = Object.assign({}, asked, { on: value })
            // never used before: on means on, not only after sunset. Who has chosen the hours in KDE's settings keeps them
            if (value && !kept.known) queue.push(["Mode", "Constant"])
            queue.push(["Active", String(value)])
        } else { asked = Object.assign({}, asked, { warmth: value }); queue.push(["NightTemperature", String(heat[value])]) }
        next()
    }
    property var queue: []
    readonly property bool busy: write.running || asked.on !== undefined || asked.warmth !== undefined
    function next() { if (write.running) return; const j = queue.shift(); if (j) write.exec(["kwriteconfig6", "--file", "kwinrc", "--group", "NightColor", "--notify", "--key", ...j]); else settle.restart() }
    Process { id: write; onExited: root.next() }
    Timer { id: settle; interval: 150; onTriggered: { file.reload(); file.waitForJob(); root.asked = {} } }
    FileView { id: file; path: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/kwinrc"; watchChanges: true; printErrors: false; onFileChanged: reload() }
}
