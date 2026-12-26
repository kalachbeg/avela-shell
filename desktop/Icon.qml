import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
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
    // a path may come from any program: only ordinary files are opened, a pipe would block every picture after it
    readonly property bool path: /^(\/|file:)/.test(name)
    property bool ordinary: false
    onNameChanged: ordinary = false
    LazyLoader { active: icon.path && !icon.ordinary; Process { running: true; command: ["test", "-f", decodeURIComponent(icon.name.replace(/^file:\/\//, ""))]; onExited: code => icon.ordinary = code === 0 } }
    source: again ? "" : name === "" || (path && !ordinary) ? Quickshell.iconPath(fallback) : /^(\/|file:|image:)/.test(name) ? (name[0] === "/" ? "file://" + name : name) : Quickshell.iconPath(name, fallback)
    asynchronous: true
    readonly property bool thin: Theme.turned && /-symbolic$/.test(name)      // drawn in the dark colour of text, but the login screen is never light
    layer.enabled: dark || thin
    layer.effect: MultiEffect { brightness: 1; colorization: 1; colorizationColor: icon.dark ? Theme.dark : Theme.ink }
}
