import QtQuick
import QtQuick.Layouts
// One entry of a list of which one is chosen, or a way to somewhere else.
Rectangle {
    id: row
    property string icon
    property string text
    property string sub
    property string note      // a dim word at the right
    property bool on: false
    property bool link: false      // leads somewhere, is never "chosen"
    signal hit()
    Layout.fillWidth: true; implicitHeight: sub ? 52 : 42; radius: 12; color: on ? Qt.alpha(Theme.fill, .32) : area.containsMouse ? Qt.alpha(Theme.ink, .08) : Qt.alpha(Theme.ink, .04); border { width: activeFocus ? 2 : 0; color: Theme.ink }
    Behavior on color { ColorAnimation { duration: 120 } }
    activeFocusOnTab: true; Accessible.role: link ? Accessible.Link : Accessible.RadioButton; Accessible.name: text; Accessible.description: sub; Accessible.checkable: !link; Accessible.checked: on; Accessible.focusable: true
    Accessible.onPressAction: press()
    function press() { if (!on || link) hit() }
    Keys.onSpacePressed: press(); Keys.onReturnPressed: press(); Keys.onEnterPressed: press()
    Icon { id: pic; visible: row.icon !== ""; x: 12; anchors.verticalCenter: parent.verticalCenter; implicitSize: 24; name: row.icon }
    Column {
        anchors { left: parent.left; leftMargin: row.icon ? 48 : 14; right: end.left; rightMargin: 10; verticalCenter: parent.verticalCenter }
        Text { width: parent.width; text: row.text; textFormat: Text.PlainText; elide: Text.ElideRight; color: Theme.ink; font.pixelSize: 13; font.weight: row.on ? Font.DemiBold : Font.Normal }
        Text { visible: row.sub !== ""; width: parent.width; text: row.sub; textFormat: Text.PlainText; elide: Text.ElideRight; color: Theme.dim; font.pixelSize: 11 }
    }
    Row {
        id: end; anchors { right: parent.right; rightMargin: 13; verticalCenter: parent.verticalCenter } spacing: 8
        Text { visible: row.note !== ""; anchors.verticalCenter: parent.verticalCenter; text: row.note; textFormat: Text.PlainText; color: Theme.dim; font.pixelSize: 12 }
        Icon { visible: row.link; anchors.verticalCenter: parent.verticalCenter; implicitSize: 14; name: "go-next-symbolic"; opacity: .6 }
        Rectangle { visible: row.on && !row.link; anchors.verticalCenter: parent.verticalCenter; width: 20; height: 20; radius: 10; color: Theme.fill; Icon { anchors.centerIn: parent; implicitSize: 12; name: "checkmark-symbolic"; dark: true } }
    }
    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: row.press() }
}
