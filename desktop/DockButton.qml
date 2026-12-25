import QtQuick

// One icon of the dock. A small sign below it tells that the program is open: a dot for each window, three at most, and the
// first one becomes a line in your colour while the program is in front. The rounded field behind it is only for the pointer.
MouseArea {
    id: b
    property string icon
    property bool open: false
    property bool active: false
    property int count: 1      // open windows
    signal hit()
    signal middle()
    width: 60; height: 52; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.MiddleButton
    onClicked: e => { if (e.button === Qt.MiddleButton) middle(); else hit() }
    Rectangle {
        anchors { fill: parent; leftMargin: 6; rightMargin: 6; topMargin: 3; bottomMargin: 3 } radius: 12
        color: Theme.ink; opacity: b.pressed ? .16 : b.containsMouse ? .1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.ms(140) } }
    }
    Icon {
        anchors { centerIn: parent; verticalCenterOffset: -2 } implicitSize: 30; name: b.icon
        scale: b.pressed ? .92 : 1
        Behavior on scale { NumberAnimation { duration: Theme.ms(140); easing.type: Easing.OutCubic } }
    }
    Row {
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 5 } spacing: 3
        Repeater {
            model: b.open ? Math.max(1, Math.min(3, b.count)) : 0
            Rectangle {
                required property int index
                readonly property bool line: b.active && index === 0
                width: line ? 16 : 4; height: 4; radius: 2
                color: line ? Theme.accent : Qt.alpha(Theme.ink, .5)
                Behavior on width { NumberAnimation { duration: Theme.ms(200); easing.type: Easing.OutCubic } }
                Behavior on color { ColorAnimation { duration: Theme.ms(200) } }
            }
        }
    }
}
