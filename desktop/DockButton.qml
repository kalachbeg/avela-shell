import QtQuick

// One icon of the dock. A small sign below it tells that the program is open: a dot for each window, three at most, and the
// first one becomes a line in your colour while the program is in front. The rounded field behind it is only for the pointer.
MouseArea {
    id: b
    property string icon
    property bool open: false
    property bool active: false
    property int count: 1      // open windows
    property bool starting: false      // jumps until its window is there
    property bool fresh: false         // came later than the dock: grows into its place
    property bool gone: false          // is leaving
    property bool big: false           // drawn finer, because it may grow
    property real near: 0              // 0 to 1: how much it grows now
    signal hit()
    signal middle()
    width: 60; height: 52; enabled: !gone; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.MiddleButton
    onClicked: e => { if (e.button === Qt.MiddleButton) middle(); else hit() }
    property real there: 1
    Behavior on there { id: soft; NumberAnimation { duration: Theme.ms(220); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.glide } }
    Component.onCompleted: if (fresh && Theme.pace) { soft.enabled = false; there = 0; soft.enabled = true; there = 1 }
    onGoneChanged: there = gone ? 0 : 1
    Rectangle {
        anchors { fill: parent; leftMargin: 6; rightMargin: 6; topMargin: 3; bottomMargin: 3 } radius: 12
        color: Theme.ink; opacity: b.pressed ? .16 : b.containsMouse ? .1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.ms(140) } }
    }
    Icon {
        id: pic
        property real jump: 0
        property real push: b.pressed ? .92 : 1
        readonly property real grown: 1 + .55 * b.near      // upwards, its foot stays where it is
        anchors { centerIn: parent; verticalCenterOffset: -2 - 15 * (grown - 1) - jump } implicitSize: b.big ? 48 : 30; name: b.icon
        scale: 30 / implicitSize * grown * push * (.4 + .6 * b.there); opacity: b.there
        Behavior on push { NumberAnimation { duration: Theme.ms(140); easing.type: Easing.OutCubic } }
        SequentialAnimation on jump {
            running: b.starting && Theme.pace > 0; loops: Animation.Infinite; alwaysRunToEnd: true
            NumberAnimation { to: 24; duration: Math.max(80, Theme.ms(300)); easing.type: Easing.OutQuad }
            NumberAnimation { to: 0; duration: Math.max(80, Theme.ms(300)); easing.type: Easing.InQuad }
        }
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
