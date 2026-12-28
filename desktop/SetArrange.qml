import QtQuick
import QtQuick.Layouts
import "I18n.js" as T

// Ready arrangements: one click sets bar, dock and windows together. Everything can be changed below as before.
SetCard {
    id: card
    readonly property var ways: [
        { name: T.tr("Avela"), says: T.tr("The dock steps aside when a window needs the space."), set: { bar: "full", dock: "away", magnify: false, tiles: "off" } },
        { name: T.tr("At hand"), says: T.tr("The dock always stays in sight, and its icons grow under the pointer."), set: { bar: "full", dock: "always", magnify: true, tiles: "off" } },
        { name: T.tr("All the room"), says: T.tr("All the room for your windows. The edge of the screen brings them back."), set: { bar: "hidden", dock: "hidden", magnify: false, tiles: "off" } },
        { name: T.tr("Side by side"), says: T.tr("Every window finds its place beside the others."), set: { bar: "full", dock: "hidden", magnify: false, tiles: "halves" } }]
    readonly property var current: ways.find(w => Object.keys(w.set).every(k => Prefs[k] === w.set[k])) ?? null
    property var before: null      // your own arrangement, for as long as the settings are open
    function take(w) { if (!current) before = Object.keys(w.set).reduce((r, k) => { r[k] = Prefs[k]; return r }, {}); Prefs.setAll(w.set) }
    icon: "preferences-desktop-theme"; title: T.tr("Ready arrangements"); sub: current ? current.says : T.tr("You arranged them yourself in the settings.")
    GridLayout {
        Layout.fillWidth: true; columns: card.width < 520 ? 2 : 4; columnSpacing: 10; rowSpacing: 10; uniformCellWidths: true
        Repeater {
            model: card.ways
            SetTile {
                id: way; required property var modelData
                group: card.title; text: modelData.name; Accessible.description: modelData.says; on: card.current?.name === modelData.name; tall: Math.round((width - 16) * 9 / 16); onHit: card.take(modelData)
                SetDesk {
                    id: small; width: parent.width; bar: way.modelData.set.bar; dock: way.modelData.set.dock; window: !split && dock !== "away"; filled: dock === "away"
                    readonly property bool split: way.modelData.set.tiles !== "off"
                    Repeater {
                        model: small.split ? [[0, 0, .5, 1], [.5, 0, .5, .5], [.5, .5, .5, .5]] : []
                        Rectangle {
                            required property var modelData; required property int index
                            readonly property real s: 5 * small.u; readonly property real w: small.width - s; readonly property real under: 20 * small.u; readonly property real h: small.height - under - 10 * small.u
                            x: s + modelData[0] * w; y: under + s + modelData[1] * h; width: modelData[2] * w - s; height: modelData[3] * h - s; radius: 5 * small.u
                            color: Qt.alpha(Theme.base, .92); border { width: 1; color: index === 0 ? Theme.accent : Theme.edge }
                        }
                    }
                }
            }
        }
    }
    SetLine { visible: card.before !== null && card.current !== null; text: T.tr("Your own arrangement"); SetPill { text: T.tr("Bring it back"); onHit: { Prefs.setAll(card.before); card.before = null } } }
}
