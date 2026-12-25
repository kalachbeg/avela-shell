import QtQuick
import QtQuick.Layouts
import "I18n.js" as T

// Your phone in the control panel. Only there once a phone is paired.
Rectangle {
    id: tile
    readonly property var d: Phone.phone
    readonly property bool near: d?.near ?? false
    signal hit()
    visible: !!d
    Layout.fillWidth: true; Layout.preferredHeight: 58; radius: 16; color: Qt.alpha(Theme.ink, .12); border { width: activeFocus ? 2 : 0; color: Theme.ink }
    activeFocusOnTab: true; Accessible.role: Accessible.Button; Accessible.name: (d?.name ?? "") + ", " + sub.text + (near && d.charge >= 0 ? ", " + d.charge + "%" : ""); Accessible.focusable: true; Accessible.onPressAction: hit()
    Keys.onSpacePressed: hit(); Keys.onReturnPressed: hit(); Keys.onEnterPressed: hit()
    Rectangle { anchors.fill: parent; radius: 16; color: "#ffffff"; opacity: area.containsMouse ? .06 : 0 }
    Icon { id: ic; x: 14; anchors.verticalCenter: parent.verticalCenter; implicitSize: 22; name: "smartphone-symbolic"; opacity: tile.near ? 1 : .5 }
    Column {
        anchors { left: ic.right; leftMargin: 11; right: end.left; rightMargin: 10; verticalCenter: parent.verticalCenter }
        Text { width: parent.width; text: tile.d?.name ?? ""; color: Theme.ink; font.pixelSize: 13; font.weight: Font.DemiBold; elide: Text.ElideRight; textFormat: Text.PlainText }
        Text { id: sub; width: parent.width; text: !tile.near ? T.tr("Out of reach") : tile.d.notes.length ? T.tr("Notifications") + ": " + tile.d.notes.length : T.tr("Connected"); color: Theme.dim; font.pixelSize: 11; elide: Text.ElideRight; textFormat: Text.PlainText }
    }
    PhoneCharge { id: end; anchors { right: go.left; rightMargin: 10; verticalCenter: parent.verticalCenter } d: tile.d }
    Icon { id: go; anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter } implicitSize: 14; name: "go-next-symbolic"; opacity: .6 }
    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; onClicked: tile.hit() }
}
