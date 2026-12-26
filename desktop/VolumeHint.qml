import QtQuick
import Quickshell
import Quickshell.Wayland

// Shows the volume, the microphone or the brightness for a moment when a key or the wheel changes it.
PanelWindow {
    id: win
    property bool ready: false
    property string what: ""      // light, mic; empty: the volume
    readonly property bool off: what === "mic" ? Sound.mic?.muted ?? true : what === "" && Sound.muted
    readonly property real part: what === "light" ? Screens.level : what === "mic" ? Sound.mic?.volume ?? 0 : Sound.volume
    visible: false
    WlrLayershell.namespace: "on-screen-display"
    BackgroundEffect.blurRegion: Region { item: Theme.sheer ? face : null; radius: Theme.radius }
    WlrLayershell.layer: WlrLayer.Overlay
    exclusionMode: ExclusionMode.Ignore
    anchors.bottom: true
    margins.bottom: 84 - room
    readonly property int room: 34      // for the shadow
    implicitWidth: 260 + 2 * room; implicitHeight: 48 + 2 * room
    color: "transparent"
    mask: Region {}
    function show(which) { if (ready && Ui.popup !== "control") { what = which; visible = true; hide.restart() } }
    Connections { target: Sound; function onVolumeChanged() { win.show("") } function onMutedChanged() { win.show("") } }
    Connections { target: Screens; function onStepped() { win.show("light") } }
    Connections { target: Hotkeys; function onOsd(what) { if (what === "volumeChanged") win.show(""); else if (what === "microphoneVolumeChanged") win.show("mic") } }      // also when it is at its end already
    Timer { id: hide; interval: 1400; onTriggered: win.visible = false }
    Timer { interval: 3000; running: true; onTriggered: win.ready = true }      // not for the first reading
    Surface {
        id: face; anchors { fill: parent; margins: win.room }
        behind: Behind.at(win.screen, (win.screen.width - width) / 2, win.screen.height - 132, width, 48)
        Icon { id: ic; x: 16; anchors.verticalCenter: parent.verticalCenter; implicitSize: 20; name: win.what === "light" ? "video-display-brightness" : win.what === "mic" ? win.off ? "microphone-sensitivity-muted" : "microphone-sensitivity-high" : Sound.icon }
        Rectangle { anchors { left: ic.right; leftMargin: 14; right: num.left; rightMargin: 12; verticalCenter: parent.verticalCenter } height: 6; radius: 3; color: Qt.alpha(Theme.ink, .15)
            Rectangle { height: 6; radius: 3; width: parent.width * Math.min(1, win.part); color: win.off ? Qt.alpha(Theme.ink, .3) : Theme.fill; Behavior on width { Glide { duration: Theme.quick } } } }
        Text { id: num; anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter } width: 34; horizontalAlignment: Text.AlignRight; text: Math.round(win.part * 100) + "%"; color: Theme.ink; font.pixelSize: 12; font.features: { "tnum": 1 } }
    }
}
