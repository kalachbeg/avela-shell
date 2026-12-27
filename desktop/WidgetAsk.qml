import QtQuick
// Nothing chosen yet: a sign and what a click does.
Column {
    required property var of      // the widget
    property string icon
    property string text
    readonly property bool low: of.height < 150
    anchors.centerIn: parent; width: parent.width - 28; spacing: low ? 5 : 10
    Icon { anchors.horizontalCenter: parent.horizontalCenter; implicitSize: parent.low ? 36 : 52; name: parent.icon }
    Text { width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.Wrap; maximumLineCount: 2; elide: Text.ElideRight; text: parent.text; color: parent.of.ink; font.pixelSize: 13; font.weight: Font.DemiBold }
}
