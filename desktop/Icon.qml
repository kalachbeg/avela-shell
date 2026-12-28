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
    property bool again: true      // waits for its turn: at the start and when the icons were painted anew
    function read() { again = true; again = false }
    Connections { target: Theme; function onPainted() { IconTurns.add(icon) } }
    Component.onCompleted: IconTurns.add(icon)
    Component.onDestruction: IconTurns.drop(icon)
    backer.cache: false
    // a path may come from any program: only ordinary files are opened, a pipe would block every picture after it
    readonly property bool path: /^(\/|file:)/.test(name)
    property bool ordinary: false
    property bool other: false      // another path: the question is asked again, also when the first one led nowhere
    onNameChanged: { ordinary = false; other = true; Qt.callLater(() => { if (icon) icon.other = false }) }
    LazyLoader { active: icon.path && !icon.ordinary && !icon.other; Process { running: true; command: ["test", "-f", decodeURIComponent(icon.name.replace(/^file:\/\//, ""))]; onExited: code => icon.ordinary = code === 0 } }
    // icons by name only in the main thread: KDE's icon loader is not made for two, a change of the colours broke it and the shell with it
    readonly property bool file: path && ordinary && !own
    readonly property real shown: Math.max(implicitSize, width)      // some fill a place instead of having a size
    readonly property string snap: /^\/snap\/([\w.-]+)\//.exec(name)?.[1] ?? ""      // Ubuntu's snaps name a picture inside themselves, also when the pack has a drawing for the program
    readonly property string own: path ? snap && IconFiles.path(snap, shown) : IconFiles.path(name, shown)      // one of the chosen pack
    asynchronous: file
    source: again || asynchronous !== file ? "" : own ? "file://" + own : name === "" || path && !file ? Quickshell.iconPath(fallback) : /^(\/|file:|image:)/.test(name) ? (name[0] === "/" ? "file://" + name : name) : Quickshell.iconPath(name, fallback)
    readonly property bool thin: Theme.turned && /-symbolic$/.test(name)      // drawn in the dark colour of text, but the login screen is never light
    layer.enabled: dark || thin
    layer.effect: MultiEffect { brightness: 1; colorization: 1; colorizationColor: icon.dark ? Theme.dark : Theme.ink }
}
