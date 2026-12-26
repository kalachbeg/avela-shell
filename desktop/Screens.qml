pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Brightness, of a laptop panel or a monitor that listens over its cable. KDE's power service does it, so its keys, its dimming and this slider agree.
Singleton {
    id: root
    property string kind: ""      // the screen's name there; empty: its brightness cannot be changed
    property int most: 1
    property real level: 0
    property real wanted: -1
    signal stepped()      // the keys changed it
    function set(v) { level = wanted = Math.max(.01, Math.min(1, v)); send.start() }
    function look() { if (!names.running && wanted < 0) names.running = true }
    readonly property string at: "org.kde.ScreenBrightness"
    Process {
        id: names; command: ["busctl", "--user", "--json=short", "get-property", root.at, "/org/kde/ScreenBrightness", root.at, "DisplaysDBusNames"]
        stdout: StdioCollector { onStreamFinished: {
            let all = []; try { all = JSON.parse(text).data } catch (e) {}
            const n = String(all[0] ?? ""); if (/^\w+$/.test(n)) read.exec(["busctl", "--user", "--json=short", "get-property", root.at, "/org/kde/ScreenBrightness/" + n, root.at + ".Display", "Brightness", "MaxBrightness"]); else root.kind = ""
            read.of = n
        } }
    }
    Process {
        id: read; property string of
        stdout: StdioCollector { onStreamFinished: { try { const [v, m] = text.trim().split("\n").map(l => JSON.parse(l).data); if (m > 0) { root.most = m; root.kind = read.of; if (root.wanted < 0) root.level = v / m } } catch (e) { root.kind = "" } } }
    }
    // the keys: KDE's power service changes it and asks the shell to show it. [per cent, the screen, its name, ...]
    Connections { target: Hotkeys; function onOsd(what, a) {
        if (what !== "screenBrightnessChanged" && what !== "brightnessChanged") return
        root.level = Math.max(0, Math.min(1, a[0] / 100)); root.stepped(); root.look()
    } }
    Component.onCompleted: look()
    // 1: without a sign on the screen from the power service
    Timer { id: send; interval: 120; onTriggered: { if (apply.running) { start(); return } const v = Math.round(root.wanted * root.most); root.wanted = -1; if (root.kind) apply.exec(["busctl", "--user", "call", root.at, "/org/kde/ScreenBrightness/" + root.kind, root.at + ".Display", "SetBrightnessWithContext", "ius", String(v), "1", "avela"]) } }
    Process { id: apply; onExited: code => { if (code !== 0) root.look() } }      // a screen gets a new name when it was away
}
