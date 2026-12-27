import QtQuick
import QtQuick.Controls as QQC
// A round button in a widget, in the widget's own colours. "full": the one that matters most.
Rectangle {
    id: b
    required property var of
    property string icon
    property string tip
    property bool full: false
    property bool can: true
    signal hit()
    width: 34; height: width; radius: width / 2; opacity: can ? 1 : .35
    color: full ? area.containsMouse ? Qt.alpha(of.ink, .86) : of.ink : Qt.alpha(of.ink, area.pressed ? .26 : area.containsMouse ? .18 : .1)
    scale: area.pressed ? .94 : 1; Behavior on scale { Glide { duration: Theme.quick } }
    Behavior on color { Tint {} }
    Accessible.role: Accessible.Button; Accessible.name: tip; Accessible.onPressAction: if (can) hit()
    WidgetSymbol { anchors.centerIn: parent; size: Math.round(b.width * .46); name: b.icon; color: b.full ? b.of.back : b.of.ink }
    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; enabled: b.can; cursorShape: Qt.PointingHandCursor; onClicked: b.hit() }
    QQC.ToolTip.text: tip; QQC.ToolTip.visible: area.containsMouse && tip !== ""; QQC.ToolTip.delay: 600
}
