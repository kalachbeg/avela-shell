import QtQuick
// The icon at the head of a line, on a soft square.
Rectangle {
    property string icon
    property bool lively: false
    implicitWidth: 44; implicitHeight: 44; radius: 13; color: lively ? Qt.alpha(Theme.accent, .22) : Qt.alpha(Theme.ink, .07)
    Icon { anchors.centerIn: parent; implicitSize: 28; name: parent.icon }
}
