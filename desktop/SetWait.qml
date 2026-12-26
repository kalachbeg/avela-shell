import QtQuick
import QtQuick.Layouts
import "I18n.js" as T
// How far one of the helpers is, while it works.
RowLayout {
    id: wait
    property var step: []
    property string word       // what is being done
    readonly property bool asking: step[0] === "asking"
    readonly property real part: step.length > 2 ? step[1] / step[2] : 0
    Layout.fillWidth: true; spacing: 12
    Text { Layout.fillWidth: true; wrapMode: Text.Wrap; textFormat: Text.PlainText; color: Theme.ink; font.pixelSize: 13; Accessible.role: Accessible.AlertMessage; Accessible.name: text; text: wait.asking ? T.tr("Waiting for your password") : wait.word + (wait.part ? " " + wait.step[1] + "/" + wait.step[2] : "") }
    Rectangle { visible: wait.part > 0; implicitWidth: 160; implicitHeight: 6; radius: 3; color: Qt.alpha(Theme.ink, .12); Rectangle { width: Math.max(6, parent.width * wait.part); height: 6; radius: 3; color: Theme.fill; Behavior on width { Glide {} } } }
}
