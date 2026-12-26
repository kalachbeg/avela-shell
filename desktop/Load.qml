import QtQuick
import Quickshell.Io

// Processor and memory in use, straight from the kernel.
Row {
    id: root
    property real cpu: 0
    property real ram: 0
    property var last: [0, 0]
    spacing: 16
    FileView {
        id: stat; path: "/proc/stat"
        onLoaded: { const n = text().split("\n")[0].trim().split(/\s+/).slice(1, 9).map(Number), all = n.reduce((a, b) => a + b, 0), idle = n[3] + n[4]; const d = all - root.last[0]; if (d > 0 && root.last[0]) root.cpu = 100 * (1 - (idle - root.last[1]) / d); root.last = [all, idle] }
    }
    FileView { id: mem; path: "/proc/meminfo"; onLoaded: { const v = k => Number(text().match(new RegExp(k + ":\\s+(\\d+)"))?.[1] ?? 0); if (v("MemTotal")) root.ram = 100 * (1 - v("MemAvailable") / v("MemTotal")) } }
    Timer { interval: 1500; running: true; repeat: true; onTriggered: { stat.reload(); mem.reload() } }
    component Gauge: Row {
        property string name; property real v
        spacing: 6
        Text { text: name; color: Theme.soft; font.pixelSize: 12 }
        Text { text: Math.round(v) + "%"; color: v > 85 ? Theme.bad : Theme.ink; font.pixelSize: 12; font.weight: Font.DemiBold; font.features: { "tnum": 1 } }
    }
    Gauge { name: "CPU"; v: root.cpu }
    Gauge { name: "RAM"; v: root.ram }
}
