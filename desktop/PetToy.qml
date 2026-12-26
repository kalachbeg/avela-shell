import QtQuick
import QtQuick.Window

// What an animal plays with. It only moves after a push, and rolls until it lies still.
Item {
    id: toy
    property string kind             // wool, ball, snow, apple, carrot, wings
    property int k: 2
    property real from: 0
    property real to: 0
    property bool awake: true
    property real v: 0               // points in one step
    property real turn: 0            // how far it has rolled
    property real lift: 0            // over the ground
    property int bites: 0            // of the carrot
    property bool flap: false
    property real tail: 0            // the thread of the wool lies from here
    readonly property real middle: x + 6 * k
    readonly property int roll: ((Math.round(turn / (4.2 * k)) % 8) + 8) % 8      // eight pictures for once around, so that the light stays where it is
    readonly property int frame: kind === "wings" ? lift > 0 ? flap ? 24 : 22 : 23 : kind === "carrot" ? 18 + Math.min(3, bites) : kind === "wool" ? roll : kind === "ball" ? 8 + roll : kind === "snow" ? 16 : 17
    signal thrown()
    width: 14 * k; height: 14 * k; visible: to - from > 60 * k && bites < 4
    function any(a, b) { return a + Math.random() * (b - a) }
    function put() { x = any(from, Math.max(from, to - width)); tail = middle }
    function hit(side, force) { v = side * force * k; if (kind === "wool" && Math.abs(tail - middle) > 60 * k) tail = middle }
    Component.onCompleted: put()
    onToChanged: x = Math.max(from, Math.min(x, to - width))
    onFromChanged: x = Math.max(from, Math.min(x, to - width))
    // a ball rolls until it lies still, the butterfly comes down again by itself
    property int beat: 0
    PetClock {
        running: toy.awake && toy.visible && (toy.v !== 0 || toy.kind === "wings" && toy.lift > 0)
        onRunningChanged: toy.flap = false
        onTick: {
            if (toy.v) {
                let n = toy.x + toy.v * 1.9
                if (n < toy.from || n > toy.to - toy.width) { toy.v *= -.6; n = Math.max(toy.from, Math.min(n, toy.to - toy.width)) }
                toy.turn += n - toy.x; toy.x = n; toy.v *= toy.kind === "wings" ? .82 : .91; if (Math.abs(toy.v) < .22 * toy.k) toy.v = 0
            }
            if (toy.kind === "wings" && ++toy.beat % 2) { toy.flap = !toy.flap; toy.lift = Math.max(0, toy.lift - toy.k * (toy.v ? .1 : .5)) }
        }
    }
    Rectangle { visible: toy.kind === "wool" && Math.abs(toy.tail - toy.middle) > 5 * toy.k; color: "#d2587f"; height: Math.max(1, toy.k * .6); radius: height / 2; y: 12.3 * toy.k; x: Math.min(0, toy.tail - toy.middle) + 6 * toy.k; width: Math.abs(toy.tail - toy.middle) }
    Item {
        x: Math.round(toy.x) - toy.x; width: toy.width; height: toy.height; y: -toy.lift; clip: true
        Image { x: -toy.frame * toy.width; width: toy.width * 29; height: toy.height; source: Animals.sheet("toys"); sourceSize: Animals.sharp(width, height, Screen.devicePixelRatio) }
    }
    MouseArea { x: 0; y: 2 * toy.k; width: 12 * toy.k; height: 12 * toy.k; enabled: toy.bites < 4; cursorShape: Qt.PointingHandCursor; onClicked: e => { toy.hit(e.x < width / 2 ? 1 : -1, toy.kind === "carrot" || toy.kind === "apple" ? 1.5 : 6); if (toy.kind === "wings") toy.lift = 12 * toy.k; toy.thrown() } }
}
