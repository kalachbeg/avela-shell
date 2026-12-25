import QtQuick
import QtQuick.Layouts
// One entry of a list of which one is chosen.
Rectangle {
    id: row
    property string text
    property bool on: false
    signal hit()
    Layout.fillWidth: true; implicitHeight: 42; radius: 12; color: on ? Qt.alpha(Theme.fill, .32) : area.containsMouse ? Qt.alpha(Theme.ink, .08) : Qt.alpha(Theme.ink, .04); border { width: activeFocus ? 2 : 0; color: Theme.ink }
    activeFocusOnTab: true; Accessible.role: Accessible.RadioButton; Accessible.name: text; Accessible.checkable: true; Accessible.checked: on; Accessible.focusable: true
    Accessible.onPressAction: press()
    function press() { if (!on) hit() }
    Keys.onSpacePressed: press(); Keys.onReturnPressed: press(); Keys.onEnterPressed: press()
    Text { x: 14; width: parent.width - 28; anchors.verticalCenter: parent.verticalCenter; text: row.text; textFormat: Text.PlainText; elide: Text.ElideRight; color: Theme.ink; font.pixelSize: 13; font.weight: row.on ? Font.DemiBold : Font.Normal }
    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: row.press() }
}
