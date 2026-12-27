import QtQuick
import QtQuick.Controls as QQC
import "I18n.js" as T
// A small round handle on the edge of a widget; it comes when "up", after a while when "delay" says so.
Rectangle {
    id: h
    property string icon
    property string tip
    property real size: 28
    property bool full: false
    property bool up: false
    property int delay: 0
    property real shown: 0
    signal hit()
    onUpChanged: { if (up && delay) late.restart(); else { late.stop(); shown = up ? 1 : 0 } }
    Component.onCompleted: if (up && !delay) shown = 1
    Timer { id: late; interval: h.delay; onTriggered: h.shown = h.up ? 1 : 0 }
    Behavior on shown { Glide { duration: Theme.quick } }
    width: size; height: size; radius: size / 2; visible: shown > 0; opacity: shown; scale: (.7 + .3 * shown) * (area.pressed ? .92 : 1)
    color: full ? Theme.solid : area.containsMouse ? Theme.ink : Theme.base; border { width: 1; color: full ? "transparent" : Theme.edge }
    Behavior on color { Tint {} }
    Accessible.role: Accessible.Button; Accessible.name: tip; Accessible.onPressAction: hit()
    readonly property color sign: full ? Theme.dark : area.containsMouse ? Theme.base : Theme.ink
    WidgetSymbol { visible: !h.icon.startsWith("avela-corner"); anchors.centerIn: parent; size: Math.round(h.size * .54); name: visible ? h.icon : ""; color: h.sign }
    // two short lines along the corner that is drawn
    Item {
        visible: h.icon.startsWith("avela-corner"); anchors.centerIn: parent; width: 10; height: 10; rotation: h.icon.endsWith("left") ? 90 : 0
        Rectangle { anchors { right: parent.right; bottom: parent.bottom } width: 10; height: 2.4; radius: 1.2; color: h.sign }
        Rectangle { anchors { right: parent.right; bottom: parent.bottom } width: 2.4; height: 10; radius: 1.2; color: h.sign }
    }
    MouseArea { id: area; anchors { fill: parent; margins: -4 } hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: h.hit() }
    QQC.ToolTip.text: tip; QQC.ToolTip.visible: area.containsMouse && tip !== ""; QQC.ToolTip.delay: 500
}
