import QtQuick
import QtQuick.Layouts
import "I18n.js" as T

// Windows that arrange themselves, off until somebody wants it.
SetCard {
    id: card
    property int gap: Prefs.gap
    icon: "preferences-system-windows"; title: T.tr("Windows arrange themselves"); sub: T.tr("Drag one onto another and they change places. Pull at an edge and the others follow.")
    Timer { id: soon; interval: 250; onTriggered: Prefs.set("gap", card.gap) }
    Connections { target: Prefs; function onGapChanged() { if (!soon.running) card.gap = Prefs.gap } }
    GridLayout {
        Layout.fillWidth: true; columns: 3; columnSpacing: 10; rowSpacing: 10; uniformCellWidths: true
        Repeater {
            model: [["off", T.tr("Off"), [[.1, .16, .5, .5], [.36, .36, .54, .5]]], ["halves", T.tr("Each takes half"), [[0, 0, .5, 1], [.5, 0, .5, .5], [.5, .5, .25, .5], [.75, .5, .25, .5]]], ["main", T.tr("One large"), [[0, 0, .55, 1], [.55, 0, .45, .3333], [.55, .3333, .45, .3333], [.55, .6666, .45, .3334]]]]
            SetTile {
                id: way; required property var modelData
                group: T.tr("Windows arrange themselves"); text: modelData[1]; on: Prefs.tiles === modelData[0]; tall: 86; onHit: Prefs.set("tiles", modelData[0])
                Item {
                    id: shown; readonly property real space: way.modelData[0] === "off" ? 0 : 2 + card.gap / 8
                    width: parent.width; height: way.tall
                    Image { anchors.fill: parent; source: Picture.source; sourceSize: Qt.size(480, 0); fillMode: Image.PreserveAspectCrop; asynchronous: true; mipmap: true }
                    Repeater {
                        model: way.modelData[2]
                        Rectangle {
                            required property var modelData; required property int index
                            readonly property real s: shown.space; readonly property real w: shown.width - s; readonly property real h: shown.height - s
                            x: s + modelData[0] * w; y: s + modelData[1] * h; width: modelData[2] * w - s; height: modelData[3] * h - s; radius: 4
                            color: Qt.alpha(Theme.base, .9); border { width: 1; color: index === 0 ? Theme.accent : Theme.edge }
                            Behavior on x { Glide { duration: Theme.quick } } Behavior on width { Glide { duration: Theme.quick } }
                        }
                    }
                }
            }
        }
    }
    SetLine { visible: Prefs.tiles !== "off"; text: T.tr("Room between them"); SetSlide { Layout.fillWidth: false; Layout.preferredWidth: Math.min(300, card.width * .42); name: T.tr("Room between them"); label: card.gap; value: card.gap / 40; by: .05; onMoved: v => { card.gap = Math.round(v * 40); soon.restart() } } }
    SetLine { visible: Prefs.tiles !== "off"; text: T.tr("Let one float"); sub: T.tr("This key frees the window you are in, and takes it back"); Text { text: "Super + Shift + Space"; color: Theme.dim; font.pixelSize: 13 } }
}
