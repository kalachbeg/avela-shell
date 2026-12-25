import QtQuick
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Services.Pipewire

// Network, Bluetooth and sound at a glance. The wheel changes the volume, the middle button mutes.
MouseArea {
    id: root
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var audio: sink?.ready ? sink.audio : null
    readonly property real volume: audio?.volume ?? 0
    readonly property var link: Networking.devices.values.find(d => d.connected) ?? null
    readonly property bool bt: Bluetooth.defaultAdapter?.enabled ?? false
    property int sum: 0
    implicitWidth: icons.implicitWidth; implicitHeight: 26; acceptedButtons: Qt.MiddleButton
    PwObjectTracker { objects: [root.sink] }
    onClicked: if (audio) audio.muted = !audio.muted
    onWheel: e => { sum += e.angleDelta.y; while (Math.abs(sum) >= 120) { const s = sum > 0 ? 1 : -1; sum -= 120 * s; if (audio) { audio.volume = Math.max(0, Math.min(1, volume + .05 * s)); if (s > 0) audio.muted = false } } }
    Row {
        id: icons; anchors.verticalCenter: parent.verticalCenter; spacing: 9
        Repeater {
            model: [!root.link ? "network-wired-disconnected" : root.link.type === DeviceType.Wifi ? "network-wireless-connected-100" : "network-wired-activated",
                    root.bt ? "network-bluetooth" : "bluetooth-disabled",
                    !root.audio || root.audio.muted || root.volume < .005 ? "audio-volume-muted" : root.volume < .34 ? "audio-volume-low" : root.volume < .67 ? "audio-volume-medium" : "audio-volume-high"]
            Icon { required property string modelData; implicitSize: 18; name: modelData }
        }
    }
}
