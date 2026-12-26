import QtQuick
import QtQuick.Window
import org.kde.layershell as LS
import "fall"
// Quiet snow or rain between the wallpaper and the windows. Never takes input.
Window {
    id: win
    readonly property bool rain: Qt.application.arguments.indexOf("rain") >= 0
    width: Screen.width; height: Screen.height
    visible: true; color: "transparent"; title: "avela-weather"
    flags: Qt.FramelessWindowHint | Qt.WindowTransparentForInput | Qt.WindowDoesNotAcceptFocus
    LS.Window.anchors: LS.Window.AnchorTop | LS.Window.AnchorBottom | LS.Window.AnchorLeft | LS.Window.AnchorRight
    LS.Window.layer: LS.Window.LayerBottom
    LS.Window.scope: "avela-weather"
    LS.Window.exclusionZone: -1
    LS.Window.keyboardInteractivity: LS.Window.KeyboardInteractivityNone
    Fall { id: fall; anchors.fill: parent; rain: win.rain; amount: .55 }
    Timer { interval: 33; repeat: true; running: win.visible; property real last: Date.now(); onTriggered: { const n = Date.now(); fall.step(Math.max(0, (n - last) / 1000)); last = n } }
}
