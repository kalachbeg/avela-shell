import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

// Caps Lock and the keyboard layout in use, for the lock and the login screen. The window manager tells; what is typed is never looked at.
Scope {
    id: root
    property bool caps: false
    property string layout: ""      // "TR"; empty when there is only one
    function look() { if (ask.running) again.restart(); else ask.running = true }
    function next() { change.running = true }
    Component.onCompleted: look()
    Connections { target: Hyprland; function onRawEvent(e) { if (e.name === "activelayout") root.look() } }
    Timer { id: again; interval: 80; onTriggered: root.look() }
    Process { id: change; command: ["hyprctl", "switchxkblayout", "all", "next"]; onExited: root.look() }
    Process {
        id: ask
        command: ["hyprctl", "-j", "devices"]
        stdout: StdioCollector { onStreamFinished: {
            let all = []
            try { all = JSON.parse(text).keyboards ?? [] } catch (e) { return }
            const k = all.find(k => k.main) ?? all[0], names = (k?.layout ?? "").split(",").filter(l => l)
            root.caps = all.some(k => k.capsLock); root.layout = names.length > 1 ? (names[k.active_layout_index ?? 0] ?? "").trim().toUpperCase() : ""
        } }
    }
}
