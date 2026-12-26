import QtQuick
import QtQuick.Layouts
// Focus and game mode in the control panel: the same tile as its others, and the keyboard reaches it.
Rectangle {
    id: tile
    property string icon; property string title; property string sub; property bool on: false
    signal toggled()
    Layout.fillWidth: true; Layout.preferredHeight: 58; radius: 16; color: on ? Theme.fill : Qt.alpha(Theme.ink, .12); border { width: activeFocus ? 2 : on && Theme.glassy ? 1 : 0; color: activeFocus ? Theme.ink : Theme.shine }
    Behavior on color { Tint {} }
    activeFocusOnTab: true; Keys.onSpacePressed: toggled(); Keys.onReturnPressed: toggled(); Keys.onEnterPressed: toggled()
    Accessible.role: Accessible.CheckBox; Accessible.name: title; Accessible.description: sub; Accessible.focusable: true; Accessible.checkable: true; Accessible.checked: on; Accessible.onPressAction: toggled()
    Rectangle { anchors.fill: parent; radius: 16; color: Theme.ink; opacity: area.containsMouse ? .06 : 0 }
    Icon { id: ic; x: 14; anchors.verticalCenter: parent.verticalCenter; implicitSize: 22; name: tile.icon; dark: tile.on }
    Column {
        anchors { left: ic.right; leftMargin: 11; right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
        Text { width: parent.width; text: tile.title; color: tile.on ? Theme.dark : Theme.ink; font.pixelSize: 13; font.weight: Font.DemiBold; elide: Text.ElideRight; textFormat: Text.PlainText }
        Text { width: parent.width; text: tile.sub; color: tile.on ? Qt.alpha(Theme.dark, .8) : Theme.dim; font.pixelSize: 11; elide: Text.ElideRight; textFormat: Text.PlainText }
    }
    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; onClicked: tile.toggled() }
}
