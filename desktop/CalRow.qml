import QtQuick
import "I18n.js" as T

// One entry of the chosen day: a click opens it, the ring ticks a task, the cross removes it.
Rectangle {
    id: row
    required property var modelData
    readonly property var e: modelData
    property string day
    property bool asking: false      // it repeats: this day only, or all of them
    signal opened()
    readonly property color shade: Cal.shade(e.colour)
    height: 46; radius: 12; color: Qt.alpha(Theme.ink, over.hovered ? .12 : .07); border { width: activeFocus ? 2 : 0; color: Theme.ink }
    Behavior on color { ColorAnimation { duration: 110 } }
    activeFocusOnTab: true; onActiveFocusChanged: if (!activeFocus) asking = false
    Accessible.role: Accessible.ListItem; Accessible.focusable: true; Accessible.name: [e.title || T.tr("Untitled"), Cal.time(e, day), e.done ? T.tr("Done") : ""].filter(t => t).join(", "); Accessible.onPressAction: opened()
    function drop() { if (e.series) { forceActiveFocus(); asking = true } else Cal.remove(e, false) }
    Keys.onPressed: k => {
        if (k.key === Qt.Key_Delete || k.key === Qt.Key_Backspace) drop()
        else if (k.key === Qt.Key_Escape && asking) asking = false
        else if (k.key === Qt.Key_Space && e.todo) Cal.tick(e)
        else if ([Qt.Key_Space, Qt.Key_Return, Qt.Key_Enter].includes(k.key)) opened()
        else return
        k.accepted = true
    }
    HoverHandler { id: over }
    MouseArea { anchors.fill: parent; onClicked: row.opened() }
    Rectangle { visible: !row.e.todo; x: 10; anchors.verticalCenter: parent.verticalCenter; width: 4; height: 26; radius: 2; color: row.shade }
    MouseArea {
        id: ring; visible: row.e.todo; x: 2; width: 34; height: parent.height; onClicked: Cal.tick(row.e)
        Accessible.role: Accessible.CheckBox; Accessible.name: T.tr("Done") + ": " + row.e.title; Accessible.checkable: true; Accessible.checked: row.e.done; Accessible.onPressAction: Cal.tick(row.e)
        Rectangle { anchors.centerIn: parent; width: 18; height: 18; radius: 9; color: row.e.done ? row.shade : "transparent"; border { width: 2; color: row.shade } Behavior on color { ColorAnimation { duration: 140 } }
            Icon { anchors.centerIn: parent; implicitSize: 12; name: "checkmark"; dark: true; visible: row.e.done } }
    }
    Column {
        anchors { left: parent.left; leftMargin: row.e.todo ? 38 : 24; right: signs.left; rightMargin: 8; verticalCenter: parent.verticalCenter } visible: !row.asking
        Text { width: parent.width; text: row.e.title || T.tr("Untitled"); color: Theme.ink; opacity: row.e.done ? .55 : 1; font.pixelSize: 13; font.weight: Font.DemiBold; font.strikeout: row.e.done; elide: Text.ElideRight; textFormat: Text.PlainText }
        Text { width: parent.width; text: Cal.time(row.e, row.day) + (row.e.text ? "  ·  " + row.e.text.replace(/\s+/g, " ") : ""); color: Theme.dim; opacity: row.e.done ? .7 : 1; font.pixelSize: 11; elide: Text.ElideRight; textFormat: Text.PlainText; font.features: { "tnum": 1 } }
    }
    Row {
        id: signs; anchors { right: x.left; verticalCenter: parent.verticalCenter } spacing: 6; visible: !row.asking
        Icon { visible: row.e.series; implicitSize: 14; name: "media-playlist-repeat"; opacity: .6 }
        Icon { visible: row.e.remind !== null; implicitSize: 14; name: "notification-inactive-symbolic"; opacity: .6 }
    }
    MouseArea {
        id: x; anchors { right: parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter } width: 26; height: 26; hoverEnabled: true; onClicked: row.asking ? row.asking = false : row.drop()
        Accessible.role: Accessible.Button; Accessible.name: (row.asking ? T.tr("Cancel") : T.tr("Remove")) + ": " + row.e.title; Accessible.onPressAction: row.asking ? row.asking = false : row.drop()
        Rectangle { anchors.fill: parent; radius: 13; color: Theme.ink; opacity: x.containsMouse ? .12 : 0 }
        Icon { anchors.centerIn: parent; implicitSize: 14; name: "window-close-symbolic"; opacity: x.containsMouse ? 1 : over.hovered || row.asking ? .75 : .35 }
    }
    Row {
        visible: row.asking; anchors { left: parent.left; leftMargin: 24; verticalCenter: parent.verticalCenter } spacing: 6
        Text { anchors.verticalCenter: parent.verticalCenter; text: T.tr("Remove") + ":"; color: Theme.dim; font.pixelSize: 12 }
        Chip { text: T.tr("This day"); Accessible.role: Accessible.Button; onHit: Cal.remove(row.e, true) }
        Chip { text: T.tr("All days"); Accessible.role: Accessible.Button; onHit: Cal.remove(row.e, false) }
    }
}
