pragma Singleton
import QtQuick
import Quickshell

// The common clock of everything that moves on the desktop, thirty beats a second: two things that move cost one picture, not two. It stands still without anybody listening.
Singleton {
    id: root
    property int ears: 0
    signal beat(real passed)      // seconds since the last one
    property bool led: false      // a video plays: the beats fall on its pictures, so that both cost one picture of the screen
    property real last: 0
    onEarsChanged: if (!ears) last = 0
    function step() { const n = Date.now(), s = last ? (n - last) / 1000 : 0; last = n; beat(Math.max(0, Math.min(.1, s))) }
    // a new picture of a video; of sixty a second every other one is a beat
    function tap() { if (!ears || Date.now() - last < 25) return; led = true; clock.restart(); step() }
    Timer { id: clock; interval: root.led ? 120 : 33; repeat: true; running: root.ears > 0; onTriggered: { root.led = false; root.step() } }
}
