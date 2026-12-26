pragma Singleton
import QtQuick
import Quickshell

// Icons are read in the main thread; many at once take their turn here, a few in each picture, so that nothing stands still
Singleton {
    id: root
    property var waiting: new Set()
    function add(icon) { waiting.add(icon); turn.start() }
    function drop(icon) { waiting.delete(icon) }
    Timer {
        id: turn; interval: 8; repeat: true
        onTriggered: { const until = Date.now() + 5; for (const i of root.waiting) { root.waiting.delete(i); i.read(); if (Date.now() >= until) break } if (!root.waiting.size) stop() }
    }
}
