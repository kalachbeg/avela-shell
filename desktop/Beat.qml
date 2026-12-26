pragma Singleton
import QtQuick
import Quickshell

// The common clock of everything that moves on the desktop, thirty beats a second: two things that move cost one picture, not two. It stands still without anybody listening.
Singleton {
    id: root
    property int ears: 0
    signal beat(real passed)      // seconds since the last one
    Timer { interval: 33; repeat: true; running: root.ears > 0; onRunningChanged: last = 0; onTriggered: { const n = Date.now(), s = last ? (n - last) / 1000 : 0; last = n; root.beat(Math.max(0, Math.min(.1, s))) } property real last: 0 }
}
