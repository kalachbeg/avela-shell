import QtQuick
import QtQuick.Layouts
// A sentence about how something went.
Text {
    property bool bad: true
    visible: text !== ""; Layout.fillWidth: true; wrapMode: Text.Wrap; textFormat: Text.PlainText; color: bad ? "#ff8a7a" : Theme.dim; font.pixelSize: 13; Accessible.role: Accessible.AlertMessage; Accessible.name: text
}
