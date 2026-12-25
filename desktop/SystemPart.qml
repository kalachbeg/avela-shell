import QtQuick

// One part of the system panel. A click on its head folds it away.
Rectangle {
    id: part
    property string icon
    property string title
    property string sub
    property string value      // the short answer, also there when folded
    property bool folded: false
    default property alias content: inside.data
    signal turned()
    implicitHeight: 46 + body.height; radius: 18; color: Qt.alpha(Theme.ink, .06)
    border { width: head.activeFocus ? 1 : 0; color: Qt.alpha(Theme.accent, .6) }
    MouseArea {
        id: head; width: parent.width; height: 46; hoverEnabled: true; activeFocusOnTab: true
        onClicked: part.turned()
        Keys.onSpacePressed: part.turned(); Keys.onReturnPressed: part.turned()
        Accessible.role: Accessible.Button; Accessible.name: [part.title, part.value].filter(t => t).join(", "); Accessible.checkable: true; Accessible.checked: !part.folded; Accessible.onPressAction: part.turned()
        Rectangle { anchors.fill: parent; radius: 18; color: Theme.ink; opacity: head.containsMouse ? .05 : 0; Behavior on opacity { NumberAnimation { duration: 120 } } }
        Icon { id: pic; x: 14; anchors.verticalCenter: parent.verticalCenter; implicitSize: 24; name: part.icon }
        Text { id: name; anchors { left: pic.right; leftMargin: 11; verticalCenter: parent.verticalCenter } text: part.title; color: Theme.ink; font.pixelSize: 13; font.weight: Font.DemiBold }
        Text { anchors { left: name.right; leftMargin: 8; right: short.left; rightMargin: 8; baseline: name.baseline } text: part.sub; color: Theme.dim; font.pixelSize: 11; elide: Text.ElideRight; textFormat: Text.PlainText }
        Text { id: short; anchors { right: arrow.left; rightMargin: 8; verticalCenter: parent.verticalCenter } text: part.value; color: Theme.ink; font.pixelSize: 12; font.weight: Font.DemiBold; font.features: { "tnum": 1 } }
        Icon { id: arrow; anchors { right: parent.right; rightMargin: 13; verticalCenter: parent.verticalCenter } implicitSize: 14; name: "go-down-symbolic"; opacity: head.containsMouse ? 1 : .6; rotation: part.folded ? -90 : 0; Behavior on rotation { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } } }
    }
    Item {
        id: body; y: 46; width: parent.width; clip: true; height: part.folded ? 0 : inside.implicitHeight + 16; visible: height > 0
        opacity: part.folded ? 0 : 1
        Behavior on opacity { NumberAnimation { duration: 180 } }
        Behavior on height { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
        Column { id: inside; x: 16; y: 2; width: parent.width - 32; spacing: 12 }
    }
}
