pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Processor, memory and disk in use, straight from the kernel, and only while somebody looks.
Singleton {
    id: root
    property int eyes: 0
    property int wide: 0          // so many show the disk too
    property real cpu: 0          // in percent
    property real ram: 0
    property real disk: 0
    property real total: 0        // bytes
    property real taken: 0
    property real room: 0
    property var last: [0, 0]
    function size(b) { const g = b / 1073741824; return Qt.locale().toString(g >= 1000 ? g / 1024 : g, "f", g < 10 || g >= 1000 ? 1 : 0) + (g >= 1000 ? " TB" : " GB") }
    FileView {
        id: stat; path: root.eyes ? "/proc/stat" : ""; printErrors: false
        onLoaded: { const n = text().split("\n")[0].trim().split(/\s+/).slice(1, 9).map(Number), all = n.reduce((a, b) => a + b, 0), idle = n[3] + n[4]; const d = all - root.last[0]; if (d > 0 && root.last[0]) root.cpu = 100 * (1 - (idle - root.last[1]) / d); root.last = [all, idle] }
    }
    FileView { id: mem; path: root.eyes ? "/proc/meminfo" : ""; printErrors: false; onLoaded: { const v = k => Number(text().match(new RegExp(k + ":\\s+(\\d+)"))?.[1] ?? 0); root.total = v("MemTotal") * 1024; if (root.total) { root.taken = root.total - v("MemAvailable") * 1024; root.ram = 100 * root.taken / root.total } } }
    Timer { interval: 1500; running: root.eyes > 0; repeat: true; onTriggered: { stat.reload(); mem.reload() } }
    // the disk with the home folder; it changes slowly
    Process {
        id: df; command: ["df", "-B1", "--output=used,avail", "--", Quickshell.env("HOME")]
        stdout: StdioCollector { onStreamFinished: { const n = text.trim().split("\n").pop().trim().split(/\s+/).map(Number); if (n.length === 2 && n[0] + n[1] > 0) { root.room = n[1]; root.disk = 100 * n[0] / (n[0] + n[1]) } } }
    }
    Timer { interval: 300000; running: root.wide > 0; repeat: true; triggeredOnStart: true; onTriggered: df.running = true }
}
