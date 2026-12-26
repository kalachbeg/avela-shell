import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
// A choice with a small picture of what it does.
Rectangle {
    id: tile
    default property alias content: pic.data
    property string group      // what is being chosen, for screen readers
    property string text
    property bool on: false
    property real tall: 92      // height of the picture
    property bool brief: false      // for little room: only the name below it
    signal hit()
    Layout.fillWidth: true; Layout.preferredWidth: 100; implicitHeight: tall + (brief ? 40 : 52); radius: 16
    color: on ? Qt.alpha(Theme.accent, .15) : Qt.alpha(Theme.ink, area.containsMouse ? .09 : .04); border { width: on || activeFocus ? 2 : 1; color: activeFocus ? Theme.ink : on ? Theme.accent : Theme.line }
    Behavior on color { Tint {} }
    activeFocusOnTab: true; Accessible.role: Accessible.RadioButton; Accessible.name: (group ? group + ", " : "") + text; Accessible.checkable: true; Accessible.checked: on; Accessible.focusable: true; Accessible.onPressAction: press()
    Keys.onSpacePressed: press(); Keys.onReturnPressed: press(); Keys.onEnterPressed: press()
    function press() { if (!on) hit() }
    ClippingRectangle { id: pic; x: 8; y: 8; width: parent.width - 16; height: tile.tall; radius: 10; color: Qt.alpha(Theme.ink, .05); scale: area.pressed ? .98 : 1; Behavior on scale { Glide { duration: Theme.quick } } }
    Text { x: tile.brief ? 6 : 14; anchors { bottom: parent.bottom; bottomMargin: tile.brief ? 9 : 13 } width: parent.width - (tile.brief ? 12 : 50); horizontalAlignment: tile.brief ? Text.AlignHCenter : Text.AlignLeft; text: tile.text; textFormat: Text.PlainText; elide: Text.ElideRight; color: Theme.ink; font.pixelSize: 13; font.weight: tile.on ? Font.DemiBold : Font.Normal }
    Rectangle { visible: tile.on && !tile.brief; anchors { right: parent.right; rightMargin: 12; bottom: parent.bottom; bottomMargin: 11 } width: 20; height: 20; radius: 10; color: Theme.solid; Icon { anchors.centerIn: parent; implicitSize: 12; name: "checkmark-symbolic"; dark: true } }
    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: tile.press() }
}
