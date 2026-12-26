pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The time of day for the parts that count time. A test can move it: AVELA_CLOCK names a file with the seconds to add.
Singleton {
    property real shift: 0
    signal moved()
    function now() { return Date.now() + shift }
    function date() { return new Date(now()) }
    function day() { const d = date(), two = n => String(n).padStart(2, "0"); return `${d.getFullYear()}-${two(d.getMonth() + 1)}-${two(d.getDate())}` }
    LazyLoader { active: !!Quickshell.env("AVELA_CLOCK"); FileView { path: Quickshell.env("AVELA_CLOCK"); watchChanges: true; printErrors: false; onFileChanged: reload(); onLoaded: { shift = Number(text().trim()) * 1000 || 0; moved() } } }
}
