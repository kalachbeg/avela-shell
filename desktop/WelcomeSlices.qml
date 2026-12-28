import QtQuick
import Quickshell.Io
import "I18n.js" as T

// Avela's wallpapers as slices side by side; the one on the desktop is open. Choosing one is the first thing you do here, because the colours of everything come from it.
FocusScope {
    id: f
    readonly property string current: Prefs.wallpaper || Picture.file
    readonly property string folder: Theme.home + "/.local/share/wallpapers"
    property var files: []
    readonly property int chosen: files.findIndex(p => Picture.same(current, p))
    property int spot: 0      // where the keyboard is
    property int near: -1     // under the pointer
    readonly property real open: Math.min(width * .46, height * 16 / 9)
    readonly property real slim: files.length ? (width - (chosen >= 0 ? open : 0) - (files.length - 1) * 3) / Math.max(1, files.length - (chosen >= 0 ? 1 : 0)) : 0
    function pick(i) { if (files[i] === undefined) return; spot = i; if (i !== chosen) Prefs.set("wallpaper", files[i]) }      // the colours follow by themselves
    clip: true; activeFocusOnTab: true; Accessible.role: Accessible.List; Accessible.name: T.tr("Wallpaper image")
    onActiveFocusChanged: if (activeFocus && chosen >= 0) spot = chosen
    Keys.onLeftPressed: e => { if (e.modifiers) e.accepted = false; else pick(Math.max(0, spot - 1)) }
    Keys.onRightPressed: e => { if (e.modifiers) e.accepted = false; else pick(Math.min(files.length - 1, spot + 1)) }
    Process {
        running: true; command: ["find", f.folder, "-maxdepth", "1", "-type", "f", "-name", "avela-*.jpg", "-printf", "%f\\n"]
        stdout: StdioCollector { onStreamFinished: {
            const order = ["ridges", "stripes", "dunes", "folds", "waves", "letters", "glass-dark", "plain", "outline"], rank = n => order.indexOf(n.replace(/^avela-|\.jpg$/g, ""))
            f.files = text.split("\n").filter(n => rank(n) >= 0).sort((a, b) => rank(a) - rank(b)).map(n => f.folder + "/" + n)
        } }
    }
    Row {
        height: parent.height; spacing: 3
        Repeater {
            model: f.files
            Item {
                id: one
                required property string modelData; required property int index
                readonly property bool on: f.chosen === index
                width: on ? f.open : f.slim; height: f.height; clip: true
                Behavior on width { enabled: f.files.length > 0; Glide { duration: Theme.slow } }
                Accessible.role: Accessible.RadioButton; Accessible.name: Picture.title(modelData); Accessible.checkable: true; Accessible.checked: on; Accessible.onPressAction: f.pick(index)
                Image {      // keeps its size while the slice opens: the picture is uncovered, not stretched
                    anchors.centerIn: parent; height: parent.height; width: Math.max(f.open, height * 16 / 9); source: Picture.link(one.modelData); sourceSize: Qt.size(960, 540); fillMode: Image.PreserveAspectCrop; asynchronous: true; mipmap: true
                    opacity: status !== Image.Ready ? 0 : one.on || f.near === one.index || f.activeFocus && f.spot === one.index ? 1 : .62; Behavior on opacity { Glide { duration: Theme.quick } }
                }
                Rectangle { visible: f.activeFocus && f.spot === one.index; anchors { left: parent.left; right: parent.right; bottom: parent.bottom } height: 3; color: "white" }
                MouseArea { anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onContainsMouseChanged: f.near = containsMouse ? one.index : f.near === one.index ? -1 : f.near; onClicked: f.pick(one.index) }
            }
        }
    }
}
