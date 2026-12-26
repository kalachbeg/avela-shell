import QtQuick
import QtQuick.Layouts
// A group of settings that belong together, with a head of its own.
Rectangle {
    id: card
    default property alias content: inside.data
    property string icon
    property string title
    property string sub
    property alias corner: corner.data      // a control beside the title
    property bool lit: false      // the search led here
    readonly property real above: title ? 62 : 16
    Layout.fillWidth: true; implicitHeight: inside.implicitHeight ? inside.implicitHeight + above + 18 : 60; radius: 18; color: Qt.alpha(Theme.ink, .055); border { width: 1; color: Qt.alpha(Theme.ink, .05) }
    Rectangle { anchors.fill: parent; radius: 18; color: Theme.accent; opacity: card.lit ? .16 : 0; Behavior on opacity { Glide {} } }
    Icon { id: pic; visible: card.icon !== "" && card.title !== ""; x: 16; y: 16; implicitSize: 28; name: card.icon }
    Column {
        visible: card.title !== ""; x: card.icon ? 56 : 18; y: 30 - height / 2; width: parent.width - x - 18 - (corner.width ? corner.width + 12 : 0)
        Text { width: parent.width; text: card.title; textFormat: Text.PlainText; elide: Text.ElideRight; color: Theme.ink; font.pixelSize: 14; font.weight: Font.DemiBold; Accessible.role: Accessible.Heading; Accessible.name: text }
        Text { visible: card.sub !== ""; width: parent.width; text: card.sub; textFormat: Text.PlainText; elide: Text.ElideRight; color: Theme.dim; font.pixelSize: 12 }
    }
    Row { id: corner; anchors { right: parent.right; rightMargin: 18 } y: 30 - height / 2; spacing: 6 }
    ColumnLayout { id: inside; x: 18; y: card.above; width: parent.width - 36; spacing: 14 }
}
