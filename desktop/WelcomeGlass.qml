import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import "I18n.js" as T

// Glass or matte: a panel of each in front of your own wallpaper, in your own colours. The desktop beside them changes with it.
ColumnLayout {
    id: f
    readonly property bool plain: Theme.material.plain
    property color ground: Theme.material.worst      // of the wallpaper, the spot that is hardest to read on
    spacing: 14
    RowLayout {
        Layout.fillWidth: true; Layout.preferredHeight: Math.min(310, f.height - 106); spacing: 12; uniformCellSizes: true
        Repeater {
            model: [["glass", T.tr("Glass")], ["plain", T.tr("Matte")]]
            SetTile {
                id: tile
                required property var modelData
                readonly property bool matte: modelData[0] === "plain"
                Layout.fillHeight: true; tall: height - 52; group: T.tr("Surfaces"); text: modelData[1]; on: f.plain === matte
                onHit: Prefs.setAll(matte ? { pane: Prefs.surface, surface: "plain" } : { surface: Prefs.pane })
                Material { id: stuff; kind: tile.matte ? "plain" : f.plain ? Prefs.pane : Prefs.surface; wish: Prefs.clear; rough: Prefs.grain; base: tile.matte || Theme.black ? Theme.base : Qt.tint(Theme.base, Qt.alpha(Theme.accent, Theme.light ? .03 : .05)); ink: Theme.ink; soft: Theme.material.soft }
                Image { id: wall; anchors.fill: parent; source: Picture.source; sourceSize: Qt.size(640, 0); fillMode: Image.PreserveAspectCrop; asynchronous: true; mipmap: true }
                ClippingRectangle {      // a panel
                    id: pane; x: 24; width: parent.width - 48; height: Math.min(176, parent.height - 40); y: Math.round((parent.height - height) / 2); radius: Theme.radius; color: "transparent"
                    Image { visible: !tile.matte; x: -pane.x; y: -pane.y; width: wall.width; height: wall.height; source: tile.matte ? "" : Picture.source; sourceSize: Qt.size(stuff.kind === "clear" ? 56 : 20, 0); fillMode: Image.PreserveAspectCrop; asynchronous: true }      // so few points that it is soft when stretched
                    Rectangle { anchors.fill: parent; color: stuff.fill(f.ground) }
                    Grain { anchors.fill: parent; strength: stuff.grain }
                    Column {
                        x: 16; anchors.verticalCenter: parent.verticalCenter; width: parent.width - 32; spacing: 12
                        Text { text: T.here().toString(new Date(), T.here().timeFormat(Locale.ShortFormat)); color: Theme.ink; font.pixelSize: 24; font.weight: Font.DemiBold }
                        Row { spacing: 8; Rectangle { width: 58; height: 22; radius: 11; color: Theme.fill } Rectangle { width: 40; height: 22; radius: 11; color: Qt.alpha(Theme.ink, .14) } }
                        Rectangle { width: parent.width; height: 6; radius: 3; color: Qt.alpha(Theme.ink, .15); Rectangle { width: parent.width * .6; height: 6; radius: 3; color: Theme.fill } }
                    }
                }
                Rectangle { id: shape; anchors.fill: pane; radius: pane.radius; visible: false }
                Item { anchors.fill: pane; Rim { pane: shape; material: stuff; room: 14 } }
            }
        }
    }
    Text { Layout.fillWidth: true; text: f.plain ? T.tr("Everything is solid, and nothing is blurred.") : T.tr("Bar, dock and menus let the wallpaper shine through, softly blurred."); color: Theme.dim; font.pixelSize: 13; wrapMode: Text.Wrap }
    SetGround { Layout.topMargin: 4 }
    Item { Layout.fillHeight: true; Sample { source: Picture.source; onRead: m => f.ground = m.soft.reduce(Behind.harder) } }
}
