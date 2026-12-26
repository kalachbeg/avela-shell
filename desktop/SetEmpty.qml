import QtQuick
import QtQuick.Layouts
// Shown where there is nothing to set, with a word on why.
Column {
    id: none
    property string icon
    property string title
    property string text
    default property alias content: more.data
    Layout.fillWidth: true; spacing: 5; topPadding: 14; bottomPadding: 14
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter; width: 92; height: 92; radius: 46; color: Qt.alpha(Theme.accent, .1); border { width: 1; color: Qt.alpha(Theme.accent, .25) }
        Icon { anchors.centerIn: parent; implicitSize: 48; name: none.icon; opacity: .9 }
    }
    Text { topPadding: 8; width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.Wrap; text: none.title; textFormat: Text.PlainText; color: Theme.ink; font.pixelSize: 16; font.weight: Font.DemiBold }
    Text { visible: text !== ""; anchors.horizontalCenter: parent.horizontalCenter; width: Math.min(parent.width, 420); horizontalAlignment: Text.AlignHCenter; wrapMode: Text.Wrap; text: none.text; textFormat: Text.PlainText; color: Theme.dim; font.pixelSize: 13; lineHeight: 1.2 }
    Row { id: more; visible: children.length > 0; anchors.horizontalCenter: parent.horizontalCenter; topPadding: 8; spacing: 8 }
}
