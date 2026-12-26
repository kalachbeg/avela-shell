import QtQuick
import QtQuick.Effects
import Quickshell.Widgets
import "I18n.js" as T

// One file, folder or program on the desktop: a picture and a name. Whoever shows it decides what the pointer does.
MouseArea {
    id: tile
    // names lie on the picture itself: light on a dark plate, on a light ground too
    readonly property color ink: Theme.light ? Theme.base : Theme.ink
    readonly property color under: Theme.light ? Theme.ink : Theme.base
    property var it: ({})
    property bool chosen: false
    property bool lit: false         // the keys are on it
    property bool target: false      // something is about to be dropped into it
    property bool faint: false       // on its way elsewhere
    property int count: 0            // how many are in the hand together with it
    readonly property string preview: Desk.picture(it)
    hoverEnabled: true; preventStealing: true; acceptedButtons: Qt.LeftButton | Qt.RightButton
    opacity: faint ? .4 : 1
    Accessible.role: Accessible.ListItem; Accessible.name: Desk.label(it) + (it.what === "folder" ? ", " + T.tr("Folder") : ""); Accessible.selectable: true; Accessible.selected: chosen; Accessible.focusable: true; Accessible.focused: lit; Accessible.onPressAction: Desk.open([it.id])

    Rectangle {
        anchors.fill: parent; radius: Theme.radius; color: tile.chosen || tile.target ? Qt.alpha(Theme.fill, .42) : Qt.alpha(tile.under, .28); border { width: tile.target || tile.lit ? 2 : 1; color: tile.lit ? tile.ink : tile.chosen || tile.target ? Qt.alpha(Theme.accent, .8) : Theme.line }
        opacity: tile.chosen || tile.target || tile.lit || tile.containsMouse ? 1 : 0; Behavior on opacity { Glide { duration: Theme.quick } }
    }
    Item {
        id: art; width: 56; height: 56; y: 8; anchors.horizontalCenter: parent.horizontalCenter
        Icon { anchors.fill: parent; visible: pic.status !== Image.Ready; name: Desk.icon(tile.it); fallback: "text-x-generic" }
        ClippingRectangle {
            visible: pic.status === Image.Ready; anchors.centerIn: parent; radius: 6; color: "transparent"
            readonly property real k: Math.min(56 / Math.max(1, pic.implicitWidth), 56 / Math.max(1, pic.implicitHeight))
            width: Math.max(14, Math.round(pic.implicitWidth * k)); height: Math.max(14, Math.round(pic.implicitHeight * k)); border { width: 1; color: Qt.alpha("#ffffff", .5) }
            Image { id: pic; anchors.fill: parent; source: tile.preview; sourceSize: Qt.size(160, 160); fillMode: Image.PreserveAspectCrop; asynchronous: true; cache: false; mipmap: true; autoTransform: true }
        }
        Rectangle {
            visible: tile.count > 1; anchors { right: parent.right; rightMargin: -10; top: parent.top; topMargin: -4 } width: Math.max(22, many.implicitWidth + 12); height: 22; radius: 11; color: Theme.solid
            Text { id: many; anchors.centerIn: parent; text: tile.count; color: Theme.dark; font.pixelSize: 12; font.weight: Font.DemiBold }
        }
    }
    Rectangle {      // the name is readable on light pictures too
        anchors.horizontalCenter: name.horizontalCenter; y: name.y - 2; width: Math.min(tile.width, name.contentWidth + 14); height: name.contentHeight + 4; radius: 8; color: Qt.alpha(tile.under, .5)
    }
    Text {
        id: name; anchors { left: parent.left; right: parent.right; leftMargin: 6; rightMargin: 6 } y: 69
        text: Desk.label(tile.it); textFormat: Text.PlainText; color: tile.ink; font.pixelSize: 12; font.weight: Font.Medium; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.Wrap; maximumLineCount: 2; elide: Text.ElideRight
        layer.enabled: true; layer.effect: MultiEffect { shadowEnabled: true; shadowColor: "#000000"; shadowOpacity: .8; shadowBlur: .2; shadowVerticalOffset: 1; autoPaddingEnabled: true }
    }
}
