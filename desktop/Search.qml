pragma Singleton
import QtQuick
import Quickshell

// All programs, and those that fit what was typed, best first.
Singleton {
    readonly property var all: DesktopEntries.applications.values.filter(a => !a.noDisplay).sort((a, b) => a.name.localeCompare(b.name))
    function find(text) {
        const q = text.trim().toLocaleLowerCase()
        if (!q) return []
        const rank = a => { const n = a.name.toLocaleLowerCase(); return n.startsWith(q) ? 0 : n.includes(q) ? 1 : [a.genericName, a.comment, ...a.keywords].join(" ").toLocaleLowerCase().includes(q) ? 2 : 3 }
        return all.map(a => [rank(a), a]).filter(x => x[0] < 3).sort((x, y) => x[0] - y[0]).map(x => x[1])
    }
}
