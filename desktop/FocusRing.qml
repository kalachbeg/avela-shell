import QtQuick
import "I18n.js" as T
// The time left, in the bar. A click opens the control panel, where it can be ended.
MouseArea {
    id: ring
    visible: Focus.on; implicitWidth: row.width + 14; implicitHeight: 36; hoverEnabled: true
    readonly property string text: Focus.minutesLeft + " " + T.tr("min")
    Accessible.role: Accessible.Button; Accessible.name: T.tr(Focus.quiet ? "Focus" : "Break") + ", " + text; Accessible.onPressAction: clicked(null)
    Rectangle { anchors { fill: parent; topMargin: 7; bottomMargin: 7 } radius: height / 2; color: Theme.ink; opacity: ring.containsMouse ? .09 : 0; Behavior on opacity { NumberAnimation { duration: 120 } } }
    Row {
        id: row; anchors.centerIn: parent; spacing: 7
        FocusDial { anchors.verticalCenter: parent.verticalCenter; width: 24; thick: 2.5 }
        Text { anchors.verticalCenter: parent.verticalCenter; text: ring.text; color: Focus.quiet ? Theme.ink : Theme.soft; font.pixelSize: 12; font.weight: Font.DemiBold; font.features: { "tnum": 1 } }
    }
}
