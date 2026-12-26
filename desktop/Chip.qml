import QtQuick
Rectangle {
    id: chip
    property string text
    property bool on: false
    signal hit()
    implicitWidth: label.implicitWidth + 22; implicitHeight: 26; radius: 13
    color: on ? Theme.fill : area.containsMouse ? Qt.alpha(Theme.ink, .2) : Qt.alpha(Theme.ink, .12); border { width: on && Theme.glassy ? 1 : 0; color: Theme.shine }
    Behavior on color { Tint {} }
    Accessible.role: Accessible.RadioButton; Accessible.name: text; Accessible.checked: on
    Text { id: label; anchors.centerIn: parent; text: chip.text; textFormat: Text.PlainText; color: chip.on ? Theme.dark : Theme.ink; font.pixelSize: 11; font.weight: Font.DemiBold }
    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; onClicked: if (!chip.on) chip.hit() }
}
