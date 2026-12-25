import QtQuick
import QtQuick.Layouts
Rectangle {
    default property alias content: inside.data
    property string title
    Layout.fillWidth: true; implicitHeight: inside.implicitHeight + 32 + (title ? 26 : 0); radius: 18; color: Qt.alpha(Theme.ink, .06)
    Text { visible: parent.title !== ""; x: 18; y: 14; text: parent.title; textFormat: Text.PlainText; color: Theme.dim; font.pixelSize: 12; font.weight: Font.DemiBold }
    ColumnLayout { id: inside; x: 18; y: parent.title ? 40 : 16; width: parent.width - 36; spacing: 14 }
}
