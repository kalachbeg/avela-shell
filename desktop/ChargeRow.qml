import QtQuick
import QtQuick.Layouts

// Mouse, keyboard, headset ... and how full they are. Not there when there is nothing to tell.
GridLayout {
    visible: Charge.all.length > 0
    columns: Math.max(1, Math.min(3, Charge.all.length)); columnSpacing: 10; rowSpacing: 10; uniformCellWidths: true
    Repeater {
        model: Charge.all
        Rectangle {
            id: one
            required property var modelData
            readonly property bool empty: modelData.charge <= 15 && !modelData.charging
            Layout.fillWidth: true; Layout.preferredHeight: 50; radius: 16; color: Qt.alpha(Theme.ink, .12)
            Accessible.role: Accessible.StaticText; Accessible.name: modelData.title + " " + modelData.charge + "%"
            Icon { id: ic; x: 12; anchors.verticalCenter: parent.verticalCenter; implicitSize: 22; name: one.modelData.icon }
            Column {
                anchors { left: ic.right; leftMargin: 9; right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                Row {
                    spacing: 3
                    Text { text: one.modelData.charge + "%"; color: one.empty ? Theme.bad : Theme.ink; font.pixelSize: 13; font.weight: Font.DemiBold; font.features: { "tnum": 1 } }
                    Icon { visible: one.modelData.charging; anchors.verticalCenter: parent.verticalCenter; implicitSize: 14; name: "battery-full-charging-symbolic" }
                }
                Text { width: parent.width; text: one.modelData.title; color: Theme.dim; font.pixelSize: 11; elide: Text.ElideRight; textFormat: Text.PlainText }
            }
        }
    }
}
