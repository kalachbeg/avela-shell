import QtQuick
import QtQuick.Layouts
// One setting: its name, a word of help, and the control on the right.
Item {
    id: line
    default property alias content: row.data
    property string icon
    property string text
    property string sub
    property bool lit: false      // the search led here
    Layout.fillWidth: true; implicitHeight: row.implicitHeight; implicitWidth: row.implicitWidth
    Rectangle { anchors { fill: parent; margins: -8 } radius: 12; color: Theme.accent; opacity: line.lit ? .24 : 0; Behavior on opacity { NumberAnimation { duration: 260 } } }
    RowLayout {
        id: row; width: parent.width; spacing: 12
        Icon { visible: line.icon !== ""; implicitSize: 24; name: line.icon }
        ColumnLayout {
            spacing: 1; Layout.fillWidth: true
            Text { text: line.text; color: Theme.ink; font.pixelSize: 14; Layout.fillWidth: true; elide: Text.ElideRight; textFormat: Text.PlainText }
            Text { visible: line.sub !== ""; text: line.sub; color: Theme.dim; font.pixelSize: 12; Layout.fillWidth: true; wrapMode: Text.Wrap; maximumLineCount: 3; elide: Text.ElideRight; textFormat: Text.PlainText }
        }
    }
}
