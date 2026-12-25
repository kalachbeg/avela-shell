pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Brightness: the panel of a laptop, or a monitor that listens over its cable (DDC).
Singleton {
    id: root
    property string kind: ""      // "", light, ddc
    property real level: 0
    property real wanted: -1
    function set(v) { level = wanted = Math.max(.01, Math.min(1, v)); send.start() }
    // from the keys: the first press may have to ask the monitor first
    signal stepped()
    property real later: 0
    function step(d) { if (kind) { set(level + d); stepped() } else { later += d; look() } }
    function look() { if (!probe.running && wanted < 0) probe.running = true }
    Process {
        id: probe
        command: ["sh", "-c", "if ls /sys/class/backlight/* >/dev/null 2>&1; then echo light $(brightnessctl -m | cut -d, -f4 | tr -d %) 100; else ddcutil getvcp 10 --brief 2>/dev/null | awk '$1==\"VCP\" && $3==\"C\" {print \"ddc\", $4, $5; exit}'; fi"]
        stdout: StdioCollector { onStreamFinished: { const [k, v, m] = text.trim().split(" "); root.kind = Number(m) > 0 ? k : ""; if (root.kind && root.wanted < 0) root.level = v / m; const d = root.later; root.later = 0; if (d && root.kind) root.step(d) } }
    }
    Timer { id: send; interval: 120; onTriggered: { if (apply.running) { start(); return } const p = String(Math.round(root.wanted * 100)); root.wanted = -1; apply.exec(root.kind === "light" ? ["brightnessctl", "-q", "set", p + "%"] : ["ddcutil", "setvcp", "10", p, "--noverify"]) } }
    Process { id: apply }
}
