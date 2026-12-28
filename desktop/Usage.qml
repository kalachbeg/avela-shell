pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "I18n.js" as T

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
    function size(b) { const g = b / 1073741824; return T.here().toString(g >= 1000 ? g / 1024 : g, "f", g < 10 || g >= 1000 ? 1 : 0) + (g >= 1000 ? " TB" : " GB") }
    FileView {
        id: stat; path: root.eyes ? "/proc/stat" : ""; printErrors: false
        onLoaded: { const n = text().split("\n")[0].trim().split(/\s+/).slice(1, 9).map(Number), all = n.reduce((a, b) => a + b, 0), idle = n[3] + n[4]; const d = all - root.last[0]; if (d > 0 && root.last[0]) root.cpu = 100 * (1 - (idle - root.last[1]) / d); root.last = [all, idle] }
    }
    FileView { id: mem; path: root.eyes ? "/proc/meminfo" : ""; printErrors: false; onLoaded: { const v = k => Number(text().match(new RegExp(k + ":\\s+(\\d+)"))?.[1] ?? 0); root.total = v("MemTotal") * 1024; if (root.total) { root.taken = root.total - v("MemAvailable") * 1024; root.ram = 100 * root.taken / root.total } } }
    Timer { interval: 1500; running: root.eyes > 0; repeat: true; onTriggered: { stat.reload(); mem.reload(); if (root.net) lines.reload(); if (root.gpu >= 0 && root.busy) card.reload(); if (root.curves) root.remember() } }

    // ---- how it went in the last minute and a half, kept only while a curve is shown
    property int curves: 0
    property var past: ({ cpu: [], ram: [], gpu: [], down: [], up: [] })
    onCurvesChanged: if (!curves) past = { cpu: [], ram: [], gpu: [], down: [], up: [] }
    function remember() { const p = {}, now = { cpu: cpu, ram: ram, gpu: Math.max(0, gpu), down: down, up: up }; for (const k in now) p[k] = [...past[k].slice(-59), now[k]]; past = p }

    // ---- the network, all real connections together, in bytes a second
    property int net: 0
    property real down: 0
    property real up: 0
    property var before: null
    onNetChanged: if (!net) before = null
    function speed(b) { const k = b / 1024, m = k / 1024; return m >= 1 ? T.here().toString(m, "f", m < 10 ? 1 : 0) + " MB/s" : T.here().toString(k, "f", 0) + " kB/s" }
    FileView {
        id: lines; path: root.net ? "/proc/net/dev" : ""; printErrors: false
        onLoaded: {
            let d = 0, u = 0; for (const l of text().split("\n").slice(2)) { const m = l.match(/^\s*((?:en|eth|wl|ww|usb)[^:]*):\s*(.*)$/); if (!m) continue; const n = m[2].trim().split(/\s+/); d += +n[0]; u += +n[8] }
            const t = Date.now(), b = root.before; if (b && t > b.t) { root.down = Math.max(0, (d - b.d) * 1000 / (t - b.t)); root.up = Math.max(0, (u - b.u) * 1000 / (t - b.t)) } root.before = { t: t, d: d, u: u }
        }
    }

    // ---- the graphics card. The driver tells it in a file, or one small program of the maker goes on telling it. A second card that sleeps is never woken for this
    property int cards: 0
    property real gpu: -1         // -1: not known
    property string busy: ""
    FileView { id: card; path: root.cards ? root.busy : ""; printErrors: false; onLoaded: root.gpu = Number(text()) || 0 }
    Process {
        running: root.cards > 0
        command: ["sh", "-c", 'for f in /sys/class/drm/card[0-9]/device/gpu_busy_percent; do [ -r "$f" ] && { echo "file $f"; exit; }; done; set -- /sys/class/drm/card[0-9]; [ $# = 1 ] && [ -d /proc/driver/nvidia ] && command -v nvidia-smi >/dev/null && exec nvidia-smi --query-gpu=utilization.gpu --format=csv,noheader,nounits -l 3']
        stdout: SplitParser { onRead: l => { if (l.startsWith("file ")) { root.busy = l.slice(5); root.gpu = Math.max(0, root.gpu) } else if (/^\s*\d+\s*$/.test(l)) root.gpu = +l } }
    }

    // ---- which programs work hardest and which take the most memory; only for the widget that shows them
    property int tops: 0
    property var busiest: []      // [name, percent]
    property var largest: []      // [name, bytes]
    property var spent: null
    onTopsChanged: if (!tops) spent = null
    Timer { interval: 4000; running: root.tops > 0; repeat: true; triggeredOnStart: true; onTriggered: if (!all.running) all.running = true }
    Process {
        id: all; command: ["sh", "-c", "exec cat /proc/uptime /proc/[0-9]*/stat 2>/dev/null"]
        stdout: StdioCollector { onStreamFinished: root.sum(text) }
    }
    property real uptime: 0
    function sum(t) {
        const ls = t.split("\n"), up = parseFloat(ls[0]), time = {}, use = {}, mem = {}
        for (let i = 1; i < ls.length; i++) { const l = ls[i], a = l.indexOf("("), b = l.lastIndexOf(")"); if (a < 0) continue; const f = l.slice(b + 2).split(" "), id = l.slice(0, a), name = l.slice(a + 1, b), v = +f[11] + +f[12]; time[id] = v; mem[name] = (mem[name] ?? 0) + f[21] * 4096; if (spent && id in spent.time) use[name] = (use[name] ?? 0) + v - spent.time[id] }
        const best = o => Object.entries(o).sort((x, y) => y[1] - x[1]).slice(0, 3)
        largest = best(mem); if (spent && up > spent.up) busiest = best(use).map(e => [e[0], e[1] / (up - spent.up) / cores]); if (!spent) again.start(); spent = { up: up, time: time }; uptime = up
    }
    Timer { id: again; interval: 1000; onTriggered: if (root.tops) all.running = true }
    property int cores: 1
    FileView { path: root.tops ? "/proc/stat" : ""; printErrors: false; onLoaded: root.cores = Math.max(1, (text().match(/^cpu\d+ /gm) ?? []).length) }
    // the disk with the home folder; it changes slowly
    Process {
        id: df; command: ["df", "-B1", "--output=used,avail", "--", Quickshell.env("HOME")]
        stdout: StdioCollector { onStreamFinished: { const n = text.trim().split("\n").pop().trim().split(/\s+/).map(Number); if (n.length === 2 && n[0] + n[1] > 0) { root.room = n[1]; root.disk = 100 * n[0] / (n[0] + n[1]) } } }
    }
    Timer { interval: 300000; running: root.wide > 0; repeat: true; triggeredOnStart: true; onTriggered: df.running = true }
}
