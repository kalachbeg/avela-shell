import QtQuick
Rectangle {
    id: sw
    property bool on
    property string name
    property bool usable: true
    signal hit()
    implicitWidth: 46; implicitHeight: 26; radius: 13; opacity: usable ? 1 : .4; color: on ? Theme.fill : Qt.alpha(Theme.ink, .2); border { width: activeFocus ? 2 : 0; color: Theme.ink }
    Behavior on color { ColorAnimation { duration: 130 } }
    activeFocusOnTab: usable; Accessible.role: Accessible.CheckBox; Accessible.name: name; Accessible.checkable: true; Accessible.checked: on; Accessible.focusable: usable
    Accessible.onPressAction: if (usable) hit()
    Accessible.onToggleAction: if (usable) hit()
    Keys.onSpacePressed: if (usable) hit()
    Rectangle { x: sw.on ? 23 : 3; anchors.verticalCenter: parent.verticalCenter; width: 20; height: 20; radius: 10; color: sw.on ? Theme.dark : Theme.ink; Behavior on x { NumberAnimation { duration: 130; easing.type: Easing.OutCubic } } }
    MouseArea { anchors.fill: parent; enabled: sw.usable; cursorShape: Qt.PointingHandCursor; onClicked: sw.hit() }
}
