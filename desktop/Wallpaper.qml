import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: win
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "avela-wallpaper"
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    color: "#1b1a19"
    // the desktop takes the keyboard only when it is clicked
    WlrLayershell.keyboardFocus: icons.on ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    Image {
        id: pic
        anchors.fill: parent; fillMode: Image.PreserveAspectCrop; asynchronous: true; retainWhileLoading: true
        sourceSize: Qt.size(width, height); source: Picture.source
        onStatusChanged: if (status === Image.Error && source !== Picture.own) source = Picture.own
    }
    DeskIcons { id: icons; anchors.fill: parent; screen: win.screen }
}
