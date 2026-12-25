import QtQuick
import Quickshell
import Quickshell.Wayland

// Shows the volume for a moment when a key or the wheel changes it.
PanelWindow {
    id: win
    property bool ready: false
    visible: false
    WlrLayershell.namespace: "on-screen-display"
    BackgroundEffect.blurRegion: Region { item: face; radius: Theme.radius }
    WlrLayershell.layer: WlrLayer.Overlay
    exclusionMode: ExclusionMode.Ignore
    anchors.bottom: true
    margins.bottom: 84
    implicitWidth: 260; implicitHeight: 48
    color: "transparent"
    mask: Region {}
    function show() { if (ready && Ui.popup !== "control") { visible = true; hide.restart() } }
    Connections { target: Sound; function onVolumeChanged() { win.show() } function onMutedChanged() { win.show() } }
    Timer { id: hide; interval: 1400; onTriggered: win.visible = false }
    Timer { interval: 3000; running: true; onTriggered: win.ready = true }      // not for the first reading
    Surface {
        id: face; anchors.fill: parent
        Icon { id: ic; x: 16; anchors.verticalCenter: parent.verticalCenter; implicitSize: 20; name: Sound.icon }
        Rectangle { anchors { left: ic.right; leftMargin: 14; right: num.left; rightMargin: 12; verticalCenter: parent.verticalCenter } height: 6; radius: 3; color: Qt.alpha(Theme.ink, .15)
            Rectangle { height: 6; radius: 3; width: parent.width * Math.min(1, Sound.volume); color: Sound.muted ? "#5c5148" : Theme.fill; Behavior on width { NumberAnimation { duration: 90 } } } }
        Text { id: num; anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter } width: 34; horizontalAlignment: Text.AlignRight; text: Math.round(Sound.volume * 100) + "%"; color: Theme.ink; font.pixelSize: 12; font.features: { "tnum": 1 } }
    }
}
