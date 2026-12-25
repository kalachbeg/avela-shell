import QtQuick

MouseArea {
    id: b
    property string icon
    property bool open: false
    property bool active: false
    signal hit()
    signal middle()
    width: 60; height: 52; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.MiddleButton
    onClicked: e => { if (e.button === Qt.MiddleButton) middle(); else hit() }
    Rectangle {
        anchors { fill: parent; leftMargin: 1; rightMargin: 1 }
        visible: b.open || b.containsMouse
        color: b.active ? Qt.alpha(Theme.accent, .42) : Qt.alpha(Theme.ink, b.containsMouse ? .2 : .15)
        Rectangle { visible: b.open; width: parent.width; height: 3; color: b.active ? Theme.accent : Qt.alpha(Theme.ink, .3) }
    }
    Icon { anchors.centerIn: parent; implicitSize: 30; name: b.icon; opacity: b.pressed ? .7 : 1 }
}
