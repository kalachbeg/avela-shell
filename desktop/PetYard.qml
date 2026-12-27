import QtQuick
import QtQuick.Window

// Where animals live: each with its toy, on one or more pieces of free ground.
Item {
    id: yard
    property var names: []
    property var gaps: []            // [[from, to], ...]
    property int k: 2
    property bool awake: true
    readonly property var wide: gaps.filter(g => g[1] - g[0] > 60 * k)
    readonly property var toys: ({ cat: "wool", dog: "ball", fox: "wings", rabbit: "carrot", penguin: "snow", hedgehog: "apple" })
    function touch(i, part) { return all.count > i ? all.itemAt(i)?.[part] ?? null : null }      // what takes a click
    Item { id: floor; anchors.fill: parent }      // the toys lie behind the animals, so that they never hide a face
    Repeater {
        id: all; model: yard.names.slice(0, Math.floor(yard.wide.reduce((n, g) => n + g[1] - g[0], 0) / (34 * yard.k)))      // no more than there is room for
        Item {
            id: home; required property string modelData; required property int index
            readonly property var gap: yard.wide[index % Math.max(1, yard.wide.length)] ?? [0, 0]
            readonly property Item body: stroke
            readonly property Item toy: thing.item
            readonly property alias who: pet
            onGapChanged: Qt.callLater(() => { for (let i = 0; i < (little?.count ?? 0); i++) { const c = little.itemAt(i); if (c?.goal) c.x = c.goal() } })
            property bool behind: false      // the young still have a way to go
            function follow() { let more = false; for (let i = 0; i < little.count; i++) more = little.itemAt(i).step() || more; return more }
            anchors.fill: parent
            Pet {
                id: pet; kind: home.modelData; k: yard.k; spot: (home.index + .5) / Math.max(1, all.count); y: yard.height - height; from: home.gap[0]; to: home.gap[1]; awake: yard.awake; toy: thing.item
                clear: m => { for (let i = 0; i < all.count; i++) { const o = all.itemAt(i)?.who; if (o && o !== pet && Math.abs((o.mode === "walk" ? o.goal + o.width / 2 : o.middle) - m) < width * .8) return false } return true }
                MouseArea { id: stroke; x: 5 * pet.k; y: 5 * pet.k; width: 24 * pet.k; height: 18 * pet.k; cursorShape: Qt.PointingHandCursor; onClicked: pet.stroke() }
                onStepped: home.behind = home.follow()
            }
            Loader { id: thing; y: yard.height - 14 * yard.k; active: Animals.toys && !!yard.toys[Animals.family(home.modelData)]; sourceComponent: PetToy { parent: floor; y: yard.height - height; kind: yard.toys[Animals.family(home.modelData)] ?? ""; k: yard.k; from: home.gap[0]; to: home.gap[1]; awake: yard.awake } }
            // two ducklings go after the duck and stop when they have caught up
            Repeater {
                id: little; model: home.modelData === "duck" ? 2 : 0
                Item {
                    id: chick; required property int index
                    property int beat: 0
                    property bool turned: false
                    width: 14 * yard.k; height: width; y: yard.height - height; clip: true; visible: pet.visible; x: goal()
                    function goal() { return Math.max(home.gap[0], Math.min(pet.middle - pet.side * (18 + 13 * index) * yard.k - width / 2, home.gap[1] - width)) }
                    function step() { const d = goal() - x, s = (Math.abs(d) > 16 * yard.k ? 2.6 : 1.35) * yard.k; if (Math.abs(d) < s) { beat = 0; return false } turned = d < 0; x += d < 0 ? -s : s; beat++; return true }
                    transform: Scale { origin.x: chick.width / 2; xScale: chick.turned ? -1 : 1 }
                    Component.onCompleted: x = goal()
                    Image { x: -(25 + chick.beat % 4) * chick.width + Math.round(chick.x) - chick.x; width: chick.width * 29; height: chick.height; source: Animals.sheet("toys"); sourceSize: Animals.sharp(width, height, Screen.devicePixelRatio) }
                }
            }
            PetClock { running: home.behind && yard.awake && pet.mode !== "walk"; onTick: home.behind = home.follow() }
        }
    }
}
