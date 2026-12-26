import QtQuick
import Quickshell.Io
import Quickshell.Widgets
import "I18n.js" as T

// Avela's own wallpapers. A click shows it on the desktop at once.
GridView {
    id: grid
    readonly property string current: Prefs.wallpaper || Picture.source.toString().replace("file://", "")
    readonly property string folder: Theme.home + "/.local/share/wallpapers"
    function title(f) { return Picture.named(f.replace(/^.*\/|\.\w+$/g, "")) }
    function pick(f) { if (f === current) return; Prefs.set("wallpaper", f) }      // the colours follow by themselves
    Process {
        running: true; command: ["find", grid.folder, "-maxdepth", "1", "-type", "f", "-name", "avela-*.jpg", "-printf", "%f\\n"]
        stdout: StdioCollector { onStreamFinished: {
            const rank = f => Picture.set.indexOf(f.replace(/^avela-|\.jpg$/g, ""))
            grid.model = text.split("\n").filter(f => rank(f) >= 0).sort((a, b) => rank(a) - rank(b)).map(f => grid.folder + "/" + f)
            grid.currentIndex = Math.max(0, grid.model.indexOf(grid.current))
        } }
    }
    model: []; clip: true; boundsBehavior: Flickable.StopAtBounds; cellWidth: Math.floor(width / 2); cellHeight: Math.max(100, Math.min(Math.round((cellWidth - 10) * 9 / 16) + 10, Math.floor(height / Math.ceil(count / 2)))); cacheBuffer: 600; highlightMoveDuration: 120
    activeFocusOnTab: true; keyNavigationEnabled: true; Accessible.role: Accessible.List; Accessible.name: T.tr("Wallpaper image")
    Keys.onSpacePressed: pick(model[currentIndex]); Keys.onReturnPressed: pick(model[currentIndex]); Keys.onEnterPressed: pick(model[currentIndex])
    delegate: MouseArea {
        id: cell
        required property string modelData
        required property int index
        readonly property bool on: Picture.same(grid.current, modelData)
        readonly property bool here: grid.activeFocus && GridView.isCurrentItem
        width: grid.cellWidth; height: grid.cellHeight; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { grid.currentIndex = index; grid.pick(modelData) }
        Accessible.role: Accessible.RadioButton; Accessible.name: grid.title(modelData); Accessible.checkable: true; Accessible.checked: on; Accessible.onPressAction: grid.pick(modelData)
        ClippingRectangle {
            anchors { fill: parent; margins: 5 } radius: 14; color: Qt.alpha(Theme.ink, .06)
            Image { anchors.fill: parent; source: Picture.link(cell.modelData); sourceSize: Qt.size(560, 316); fillMode: Image.PreserveAspectCrop; asynchronous: true; opacity: status === Image.Ready ? 1 : 0; scale: cell.containsMouse ? 1.05 : 1; Behavior on opacity { Glide { duration: Theme.quick } } Behavior on scale { Glide {} } }
        }
        Rectangle { anchors { fill: parent; margins: cell.on || cell.here ? 2 : 5 } radius: cell.on || cell.here ? 17 : 14; color: "transparent"; border { width: cell.on || cell.here ? 2 : 1; color: cell.here ? Theme.ink : cell.on ? Theme.accent : Theme.line } }
        Rectangle { visible: cell.on; anchors { right: parent.right; bottom: parent.bottom; margins: 12 } width: 22; height: 22; radius: 11; color: Theme.solid; Icon { anchors.centerIn: parent; implicitSize: 13; name: "checkmark-symbolic"; dark: true } }
    }
}
