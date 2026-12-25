import QtQuick

MouseArea {
    id: b
    property string icon
    property bool open: false
    property bool active: false
    signal hit()
    signal middle()
    width: 46; height: 46; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.MiddleButton
    onClicked: e => { if (e.button === Qt.MiddleButton) middle(); else hit() }
    Rectangle { anchors.fill: parent; radius: 13; color: Theme.hover(b.containsMouse || b.active) }
    Icon { anchors.centerIn: parent; implicitSize: 32; name: b.icon; opacity: b.pressed ? .7 : 1 }
    Rectangle { visible: b.open; anchors { bottom: parent.bottom; bottomMargin: 1; horizontalCenter: parent.horizontalCenter } width: b.active ? 14 : 5; height: 3; radius: 2; color: b.active ? Theme.accent : Theme.soft }
}
