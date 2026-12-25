import QtQuick
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Services.UPower

// Network, Bluetooth and sound at a glance. A click opens the control panel, the wheel changes the volume, the middle button mutes.
MouseArea {
    id: root
    signal opened()
    readonly property var link: Networking.devices.values.find(d => d.connected) ?? null
    readonly property var battery: UPower.displayDevice?.isLaptopBattery ? UPower.displayDevice : null
    property int sum: 0
    implicitWidth: icons.implicitWidth + 16; implicitHeight: 36; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.MiddleButton
    onClicked: e => { if (e.button === Qt.MiddleButton) { if (Sound.out) Sound.out.muted = !Sound.muted } else opened() }
    onWheel: e => { sum += e.angleDelta.y; while (Math.abs(sum) >= 120) { const s = sum > 0 ? 1 : -1; sum -= 120 * s; Sound.set(Sound.out, Sound.volume + .05 * s) } }
    Rectangle { anchors { fill: parent; topMargin: 7; bottomMargin: 7 } radius: height / 2; color: Theme.ink; opacity: Ui.popup === "control" ? .16 : root.containsMouse ? .09 : 0; Behavior on opacity { NumberAnimation { duration: 120 } } }
    Rectangle { visible: Ui.popup === "control"; anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter } width: parent.width - 6; height: 3; color: Theme.accent }
    Row {
        id: icons; anchors.centerIn: parent; spacing: 9
        Repeater {
            model: [!root.link ? "network-wired-disconnected" : root.link.type === DeviceType.Wifi ? "network-wireless-connected-100" : "network-wired-activated",
                    Bluetooth.defaultAdapter?.enabled ? "network-bluetooth" : "bluetooth-disabled", Sound.icon, ...(root.battery ? [root.battery.iconName] : [])]
            Icon { required property string modelData; implicitSize: 18; name: modelData }
        }
    }
}
