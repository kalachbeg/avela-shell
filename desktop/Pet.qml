import QtQuick

// One animal. It walks somewhere, plays with what it has, sits down, blinks, has a nap and goes on. Between its steps nothing happens, and while "awake" is false it stands still.
Item {
    id: pet
    property string kind
    property int k: 2                   // points of the screen for one of its own
    property real from: 0               // it stays between these two
    property real to: 0
    property bool awake: true
    property bool sample: false         // in the settings: it only sits and blinks
    property var clear: x => true       // is there room to sit here?
    property Item toy: null             // PetToy.qml
    readonly property real middle: x + width / 2
    property string mode: "sit"         // walk, sit, sleep
    property string game: ""            // go: to the toy; push, carry: with it; eat
    property int rounds: 0
    property real spot: .5              // where it is at first, 0 to 1
    property bool turned: false         // looks to the left
    property int beat: 0
    property real goal: 0
    property real up: 0
    signal stepped()
    readonly property int side: turned ? -1 : 1
    readonly property int frame: mode === "walk" ? Math.floor(beat / (game === "go" ? 1 : 2)) % 4 : mode === "sleep" ? 6 + beat % 2 : wink.running ? 5 : 4
    readonly property bool roomy: to - from > width * 1.5
    width: 34 * k; height: 24 * k; visible: roomy || sample

    Item {
        y: -pet.up; width: pet.width; height: pet.height; clip: true; transform: Scale { origin.x: pet.width / 2; xScale: pet.side }
        Image { x: -pet.frame * pet.width; width: pet.width * 8; height: pet.height; source: Animals.sheet(pet.kind); smooth: false }
    }

    function late() { const h = Moment.date().getHours(); return h >= 23 || h < 6 }
    function any(a, b) { return a + Math.random() * (b - a) }
    function inside(v) { return Math.max(from, Math.min(v, to - width)) }
    function pause(a, b) { wait.interval = any(a, b); wait.restart() }
    function rest() { game = ""; mode = "sit"; beat = 0; pause(2200, 8000) }
    function away() { for (let i = 0; i < 12; i++) { const g = any(from, to - width); if (Math.abs(g - x) > width * .6 && clear(g + width / 2)) { goal = g; return true } } return false }      // a free place, if there is one
    function next() {
        if (sample || !awake || !roomy) { game = ""; mode = "sit"; pause(1800, 4200); return }
        if (mode !== "sleep" && !clear(middle) && away()) { beat = 0; mode = "walk"; return }      // somebody is here already
        const luck = Math.random(), night = late()
        if (mode !== "sleep" && toy && luck < (night ? .1 : .5)) play(Math.round(any(3, 6)))
        else if (mode !== "sleep" && luck < (night ? .3 : .85) && away()) { beat = 0; mode = "walk" }
        else if (mode === "sleep" && luck > .6 || mode === "sit" && luck > (night ? .3 : .9)) { beat = 0; mode = "sleep"; pause(14000, 40000) }
        else rest()
    }
    function play(n) { wait.stop(); if (toy.bites > 3) { toy.bites = 0; toy.put() } rounds = n; game = "go"; beat = 0; mode = "walk" }
    readonly property real reach: 12 * k      // from its middle to a toy at its nose
    function step() {
        beat++
        if (game === "go") {
            const d = toy.middle - middle; if (Math.abs(d) > k) turned = d < 0
            if (Math.abs(d) <= reach + k) { there(); return }
            goal = inside(toy.middle - side * reach - width / 2); if (Math.abs(goal - x) < 1) { there(); return }
        } else if (Math.abs(goal - x) > k) turned = goal < x
        const s = k * (game === "go" ? 2.4 : game === "push" ? .9 : 1.2), d = goal - x
        x = Math.abs(d) <= s ? goal : x + (d < 0 ? -s : s)
        if (game === "push") { const was = toy.x; toy.x = Math.max(toy.from, Math.min(middle + side * reach - 6 * k, toy.to - toy.width)); toy.turn += toy.x - was }
        if (game === "carry") bear()
        if (x === goal && game !== "go") { if (game === "carry") { toy.lift = 0; toy.x = Math.max(toy.from, Math.min(middle + side * reach - 6 * k, toy.to - toy.width)) } rest() }
    }
    function bear() { toy.x = middle - 6 * k; toy.lift = (15 + Math.floor(beat / 2) % 2) * k }
    // it has reached its toy; at the end of the ground it strikes it back
    function there() {
        beat = 0
        const side = (turned ? toy.x - toy.from : toy.to - toy.width - toy.x) < 14 * k ? -pet.side : pet.side
        if (toy.kind === "snow") { game = "push"; goal = turned ? from : to - width; if (Math.abs(goal - x) < width) { toy.hit(-side, 3.5); hopping(3); rest() } return }
        if (toy.kind === "apple") { if (away()) { game = "carry"; bear() } else rest(); return }
        mode = "sit"
        if (toy.kind === "carrot") { game = "eat"; pause(700, 1200); return }
        if (toy.kind === "wings") { hopping(9); toy.lift = any(9, 15) * k; toy.hit(Math.random() < .25 ? -side : side, any(3, 5)) } else { hopping(2); toy.hit(side, any(2.5, 5)) }
        rounds--; pause(300, 800)
    }
    Component.onCompleted: { if (!sample) x = inside(from + spot * (to - from) - width / 2); turned = !sample && Math.random() < .5; pause(300, 2500) }
    onToyChanged: if (!toy && game) rest()
    onAwakeChanged: if (awake) next(); else { if (game === "carry") toy.lift = 0; game = ""; if (mode === "walk") mode = "sit"; wait.stop() }
    onToChanged: x = inside(x)
    onFromChanged: x = inside(x)
    Connections { target: pet.toy; function onThrown() { if (pet.awake && pet.game !== "carry") pet.play(2) } }
    Timer {
        id: wait
        onTriggered: {
            if (pet.game === "go") { if (pet.rounds > 0) pet.mode = "walk"; else pet.rest() }
            else if (pet.game === "eat") { pet.toy.bites++; pet.hopping(1); if (pet.toy.bites > 3) pet.rest(); else pet.pause(700, 1500) }
            else if (pet.mode === "sit" && !wink.running && Math.random() < .6) { wink.start(); pet.pause(900, 3200) }
            else pet.next()
        }
    }
    Timer { id: wink; interval: 170 }
    PetClock { running: pet.awake && pet.visible && pet.mode === "walk"; onTick: { pet.step(); pet.stepped() } }
    Timer { running: pet.awake && pet.visible && pet.mode === "sleep"; repeat: true; interval: 1300; onTriggered: pet.beat++ }

    // somebody strokes it
    function stroke() { if (game !== "carry") rest(); heart.restart(); hopping(5) }
    function hopping(n) { hop.high = n * k; hop.restart() }
    Text { id: love; text: "♥"; opacity: 0; color: Theme.accent; style: Text.Outline; styleColor: Theme.base; font.pixelSize: 9 * pet.k; x: (pet.turned ? .14 : .62) * pet.width }
    ParallelAnimation { id: heart; NumberAnimation { target: love; property: "y"; from: 4 * pet.k; to: -6 * pet.k; duration: 900; easing.type: Easing.OutCubic } SequentialAnimation { NumberAnimation { target: love; property: "opacity"; to: 1; duration: 120 } PauseAnimation { duration: 420 } NumberAnimation { target: love; property: "opacity"; to: 0; duration: 360 } } }
    SequentialAnimation { id: hop; property real high; NumberAnimation { target: pet; property: "up"; to: hop.high; duration: 130; easing.type: Easing.OutQuad } NumberAnimation { target: pet; property: "up"; to: 0; duration: 150; easing.type: Easing.InQuad } }
}
