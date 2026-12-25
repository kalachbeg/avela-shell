import QtQuick
import QtQuick.Dialogs
import Quickshell.Io
import Quickshell.Widgets
import "I18n.js" as T

Item {
    id: pg
    property var list: []
    readonly property string current: Prefs.wallpaper || Picture.found || Picture.own.replace("file://", "")
    function url(f) { return "file://" + f.split("/").map(encodeURIComponent).join("/") }
    function title(f) { const p = f.split("/"), i = p.indexOf("contents"); return i > 0 ? p[i - 1] : p[p.length - 1].replace(/\.\w+$/, "") }
    Process { running: true; command: ["python3", "-I", SetHypr.helper, "pictures"]; stdout: StdioCollector { onStreamFinished: { try { pg.list = JSON.parse(text) } catch (e) { console.warn("pictures:", e) } } } }
    FileDialog {
        id: ask; title: T.tr("Choose a picture"); nameFilters: [T.tr("Pictures") + " (*.png *.jpg *.jpeg *.webp *.jxl *.avif)"]
        currentFolder: pg.url(pg.current.replace(/\/[^\/]*$/, "")); onAccepted: Prefs.set("wallpaper", decodeURIComponent(selectedFile.toString().replace("file://", "")))
    }
    SetCard {
        id: top; x: 24; y: 4; width: Math.min(parent.width - 48, 680)
        SetLine { text: pg.title(pg.current); sub: pg.current; SetPill { text: T.tr("Choose a file"); onHit: ask.open() } }
    }
    GridView {
        id: grid
        anchors { top: top.bottom; topMargin: 10; bottom: parent.bottom; left: parent.left; leftMargin: 20 } width: top.width + 8
        cellWidth: Math.floor(width / 3); cellHeight: Math.round((cellWidth - 8) * 9 / 16) + 8; bottomMargin: 20; cacheBuffer: 400
        model: pg.list; clip: true; boundsBehavior: Flickable.StopAtBounds; activeFocusOnTab: true; keyNavigationEnabled: true; highlightMoveDuration: 0
        Accessible.role: Accessible.List; Accessible.name: T.tr("Wallpaper image")
        Keys.onSpacePressed: if (currentItem) currentItem.pick()
        Keys.onReturnPressed: if (currentItem) currentItem.pick()
        delegate: MouseArea {
            id: cell
            required property var modelData
            readonly property bool on: pg.current === modelData[0]
            width: grid.cellWidth; height: grid.cellHeight; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { GridView.view.currentIndex = index; pick() }
            required property int index
            function pick() { if (!on) Prefs.set("wallpaper", modelData[0]) }
            Accessible.role: Accessible.RadioButton; Accessible.name: pg.title(modelData[0]); Accessible.checkable: true; Accessible.checked: on
            Accessible.onPressAction: pick()
            ClippingRectangle {
                anchors { fill: parent; margins: 4 } radius: 12; color: Qt.alpha(Theme.ink, .06)
                Image { anchors.fill: parent; source: pg.url(cell.modelData[1]); sourceSize: Qt.size(432, 244); fillMode: Image.PreserveAspectCrop; asynchronous: true; opacity: status === Image.Ready ? 1 : 0; Behavior on opacity { NumberAnimation { duration: 160 } } }
            }
            Rectangle {
                readonly property bool here: grid.activeFocus && cell.GridView.isCurrentItem
                anchors { fill: parent; margins: cell.on || here ? 1 : 4 } radius: cell.on || here ? 15 : 12; color: "transparent"; border { width: cell.on || here ? 3 : cell.containsMouse ? 1 : 0; color: here ? Theme.ink : cell.on ? Theme.fill : Qt.alpha(Theme.ink, .5) }
            }
        }
    }
}
