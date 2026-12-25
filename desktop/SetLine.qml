import QtQuick
import QtQuick.Layouts
// One setting: its name, a word of help, and the control on the right.
RowLayout {
    id: line
    property string text
    property string sub
    Layout.fillWidth: true; spacing: 12
    ColumnLayout {
        spacing: 1; Layout.fillWidth: true
        Text { text: line.text; color: Theme.ink; font.pixelSize: 14; Layout.fillWidth: true; elide: Text.ElideRight; textFormat: Text.PlainText }
        Text { visible: line.sub !== ""; text: line.sub; color: Theme.dim; font.pixelSize: 12; Layout.fillWidth: true; wrapMode: Text.WordWrap; textFormat: Text.PlainText }
    }
}
