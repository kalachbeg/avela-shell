import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Widgets

// An icon by name, by path, or a fallback when the theme does not know it. "dark" is for use on the accent colour.
IconImage {
    id: icon
    property string name
    property string fallback: "application-x-executable"
    property bool dark: false
    property bool again: false      // the icons were painted anew: read them again
    Connections { target: Theme; function onPainted() { icon.again = true; Qt.callLater(() => icon.again = false) } }
    backer.cache: false
    source: again ? "" : name === "" ? Quickshell.iconPath(fallback) : /^(\/|file:|image:)/.test(name) ? (name[0] === "/" ? "file://" + name : name) : Quickshell.iconPath(name, fallback)
    asynchronous: true
    layer.enabled: dark
    layer.effect: MultiEffect { brightness: -1; colorization: 1; colorizationColor: Theme.dark }
}
