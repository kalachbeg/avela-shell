pragma Singleton
import QtQuick
import Quickshell
import "I18n.js" as T

// All programs, and those that fit what was typed, best first. The viewer of ImageMagick came along with Avela, nobody asked for it.
Singleton {
    readonly property var all: DesktopEntries.applications.values.filter(a => !a.noDisplay && !/^display-im\d/.test(a.id)).sort((a, b) => a.name.localeCompare(b.name))
    function find(text) {
        const q = T.low(text.trim())
        if (!q) return []
        const rank = a => { const n = T.low(a.name); return n.startsWith(q) ? 0 : n.includes(q) ? 1 : T.low([a.genericName, a.comment, ...a.keywords].join(" ")).includes(q) ? 2 : 3 }
        return all.map(a => [rank(a), a]).filter(x => x[0] < 3).sort((x, y) => x[0] - y[0]).map(x => x[1])
    }
}
