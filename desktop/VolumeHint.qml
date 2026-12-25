import QtQuick
import Quickshell
import Quickshell.Wayland

// Shows the volume or the brightness for a moment when a key or the wheel changes it.
PanelWindow {
    id: win
    property bool ready: false
    property bool light: false      // the brightness, not the volume
    readonly property real part: light ? Screens.level : Sound.volume
    visible: false
    WlrLayershell.namespace: "avela-hint"
    WlrLayershell.layer: WlrLayer.Overlay
    exclusionMode: ExclusionMode.Ignore
    anchors.bottom: true
    margins.bottom: 84
    implicitWidth: 260; implicitHeight: 48
    color: "transparent"
    mask: Region {}
    function show(what) { if (ready && Ui.popup !== "control") { light = what; visible = true; hide.restart() } }
    Connections { target: Sound; function onVolumeChanged() { win.show(false) } function onMutedChanged() { win.show(false) } }
    Connections { target: Screens; function onStepped() { win.show(true) } }
    Timer { id: hide; interval: 1400; onTriggered: win.visible = false }
    Timer { interval: 3000; running: true; onTriggered: win.ready = true }      // not for the first reading
    Surface {
        anchors.fill: parent
        Icon { id: ic; x: 16; anchors.verticalCenter: parent.verticalCenter; implicitSize: 20; name: win.light ? "video-display-brightness" : Sound.icon }
        Rectangle { anchors { left: ic.right; leftMargin: 14; right: num.left; rightMargin: 12; verticalCenter: parent.verticalCenter } height: 6; radius: 3; color: Qt.alpha(Theme.ink, .15)
            Rectangle { height: 6; radius: 3; width: parent.width * Math.min(1, win.part); color: !win.light && Sound.muted ? "#5c5148" : Theme.fill; Behavior on width { NumberAnimation { duration: 90 } } } }
        Text { id: num; anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter } width: 34; horizontalAlignment: Text.AlignRight; text: Math.round(win.part * 100) + "%"; color: Theme.ink; font.pixelSize: 12; font.features: { "tnum": 1 } }
    }
}
