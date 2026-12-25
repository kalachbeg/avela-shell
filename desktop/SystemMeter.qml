import QtQuick

// A name, an amount and a bar that shows how full it is.
Item {
    id: meter
    property string title
    property string text
    property real value: 0      // 0 to 1
    readonly property bool full: value > .9
    implicitHeight: 32
    Accessible.role: Accessible.ProgressBar; Accessible.name: title + ", " + text
    Text { anchors { left: parent.left; right: amount.left; rightMargin: 10 } text: meter.title; color: Theme.ink; font.pixelSize: 12; elide: Text.ElideRight; textFormat: Text.PlainText }
    Text { id: amount; anchors.right: parent.right; text: meter.text; color: meter.full ? "#ff8a7a" : Theme.dim; font.pixelSize: 12; font.features: { "tnum": 1 } }
    Rectangle {
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom } height: 8; radius: 4; color: Qt.alpha(Theme.ink, .1)
        Rectangle { height: parent.height; radius: 4; width: meter.value > 0 ? Math.max(8, parent.width * Math.min(1, meter.value)) : 0; color: meter.full ? "#ff8a7a" : Theme.fill; Behavior on width { NumberAnimation { duration: 500; easing.type: Easing.OutCubic } } }
    }
}
