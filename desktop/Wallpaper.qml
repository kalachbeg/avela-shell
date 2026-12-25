import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "avela-wallpaper"
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    color: "#1b1a19"
    Image {
        anchors.fill: parent; fillMode: Image.PreserveAspectCrop; asynchronous: true
        sourceSize: Qt.size(width, height)
        source: "file://" + Quickshell.env("HOME") + "/.local/share/wallpapers/avela-dark.png"
    }
}
