import QtQuick
import QtQuick.Dialogs
import QtQuick.Layouts
import Quickshell.Io
import Quickshell.Widgets
import "I18n.js" as T

// The picture in use, then all others in rows: Avela's own, videos from Wallpaper Engine, yours, those of the system.
Item {
    id: pg
    property var head: null
    property var list: []
    property var engine: []      // [video, small picture, name]
    function on(p) { return p[2] ? Live.film && Live.video === p[0] : !Live.film && Picture.same(Picture.file, p[0]) }
    function named(p) { return p[2] || Picture.title(p[0]) }
    function take(p) { if (!p[2]) pick(p[0]); else if (!on(p)) view.headerItem.live.play(p[0]) }
    readonly property real wide: view.width - 2 * view.side
    readonly property int across: wide < 480 ? 2 : wide < 720 ? 3 : wide < 900 ? 4 : 5
    readonly property var groups: [[T.tr("From Avela"), list.filter(p => Picture.ours(p[0])).sort((a, b) => Picture.set.indexOf(a[0].replace(/^.*\/avela-|\.jpg$/g, "")) - Picture.set.indexOf(b[0].replace(/^.*\/avela-|\.jpg$/g, "")))], [T.tr("From Wallpaper Engine"), engine], [T.tr("Your pictures"), list.filter(p => p[0].startsWith(Theme.home + "/") && !Picture.ours(p[0]))], [T.tr("From the system"), list.filter(p => !p[0].startsWith(Theme.home + "/") && !Picture.ours(p[0]))]].filter(g => g[1].length)
    // [title, count] or a row of pictures; only the rows in sight are made
    readonly property var rows: { const r = []; for (const [name, all] of groups) { r.push({ title: name, count: all.length }); for (let i = 0; i < all.length; i += across) r.push({ items: all.slice(i, i + across) }) } return r }
    property int row: -1      // where the keyboard is
    property int col: 0
    function show() {}
    function pick(f) { if (f === Picture.file) return; Prefs.set("wallpaper", f) }      // the shell sees it and has the colours follow
    Component.onCompleted: Colours.refresh()
    function step(dx, dy) {
        if (row < 0) { row = 1; col = 0; view.positionViewAtIndex(1, ListView.Contain); return }
        let r = row, c = col + dx
        if (c < 0) { dy = -1; c = across - 1 } else if (c >= rows[r].items.length) { if (dx) { dy = 1; c = 0 } }
        if (dy) { do r += dy; while (rows[r] && !rows[r].items); if (!rows[r]) { if (dy < 0) view.positionViewAtBeginning(); return } }
        row = r; col = Math.min(c, rows[r].items.length - 1); view.positionViewAtIndex(r, ListView.Contain)
    }
    Process { running: true; command: ["python3", "-I", SetKde.helper, "pictures"]; stdout: StdioCollector { onStreamFinished: { try { pg.list = JSON.parse(text) } catch (e) { console.warn("pictures:", e) } } } }
    Process { running: true; command: ["python3", "-I", SetKde.helper, "engine"]; stdout: StdioCollector { onStreamFinished: { try { pg.engine = JSON.parse(text) } catch (e) { console.warn("wallpaper engine:", e) } } } }
    FileDialog {
        id: ask; title: T.tr("Choose a picture"); nameFilters: [T.tr("Pictures") + " (*.png *.jpg *.jpeg *.webp *.jxl *.avif)"]
        currentFolder: Picture.link(Picture.file.replace(/\/[^\/]*$/, "")); onAccepted: pg.pick(decodeURIComponent(selectedFile.toString().replace("file://", "")))
    }
    ListView {
        id: view
        readonly property real side: Math.max(24, (width - 780 - Math.max(0, width - 1100) * .4) / 2)
        anchors.fill: parent; clip: true; boundsBehavior: Flickable.StopAtBounds; cacheBuffer: 500; bottomMargin: 24; model: pg.rows
        activeFocusOnTab: true; keyNavigationEnabled: false; Accessible.role: Accessible.List; Accessible.name: T.tr("Wallpaper image")
        onActiveFocusChanged: if (activeFocus && pg.row < 0 && pg.rows.length) pg.step(0, 0)
        Keys.onRightPressed: pg.step(1, 0); Keys.onLeftPressed: pg.step(-1, 0); Keys.onDownPressed: pg.step(0, 1); Keys.onUpPressed: pg.step(0, -1)
        Keys.onSpacePressed: pg.press(); Keys.onReturnPressed: pg.press(); Keys.onEnterPressed: pg.press()
        header: Item {
            property alias live: live
            width: view.width; height: top.implicitHeight + 40
            ColumnLayout {
                id: top; x: view.side; y: 22; width: pg.wide; spacing: 14
                SetHead { page: pg.head }
                Rectangle {
                    Layout.fillWidth: true; radius: 18; implicitHeight: now.height + 24; color: Qt.alpha(Theme.ink, .055); border { width: 1; color: Qt.alpha(Theme.ink, .05) }
                    ClippingRectangle { id: now; x: 12; y: 12; width: Math.round((parent.width - 24) * (pg.wide < 560 ? .5 : .56)); height: Math.round(width * 9 / 16); radius: 12; color: Qt.alpha(Theme.ink, .05); Accessible.role: Accessible.Graphic; Accessible.name: Picture.title(Picture.file)
                        SetDesk { width: parent.width; fine: true } }
                    ColumnLayout {
                        anchors { left: now.right; leftMargin: 22; right: parent.right; rightMargin: 18; verticalCenter: parent.verticalCenter } spacing: 4
                        Text { text: T.tr("On the desktop now"); color: Theme.dim; font.pixelSize: 12; Layout.fillWidth: true; elide: Text.ElideRight }
                        Text { text: Picture.title(Picture.file); color: Theme.ink; font.pixelSize: 20; font.weight: Font.DemiBold; Layout.fillWidth: true; wrapMode: Text.Wrap; maximumLineCount: 2; elide: Text.ElideRight; textFormat: Text.PlainText }
                        Text { text: Picture.file.replace(/\/[^\/]*$/, "").replace(Theme.home, "~"); color: Theme.dim; font.pixelSize: 12; Layout.fillWidth: true; elide: Text.ElideMiddle; textFormat: Text.PlainText }
                        SetPill { Layout.topMargin: 10; text: T.tr("Choose a file"); onHit: ask.open() }
                    }
                }
                SetSame { Layout.leftMargin: 14; command: Picture.ours(Picture.file) && Picture.colour === "own" ? "avela wallpaper " + Picture.base(Picture.file).slice(6, -4) : "" }
                SetTint { visible: Picture.ours(Picture.file); onChosen: f => pg.pick(f) }
                SetCard { SetMatch {} }
                SetLive { id: live; onChosen: f => pg.pick(f); onTroubleChanged: if (trouble) view.positionViewAtBeginning() }
            }
        }
        delegate: Item {
            id: line
            required property var modelData
            required property int index
            readonly property real cell: (pg.wide + 10) / pg.across
            width: view.width; height: modelData.items ? Math.round((cell - 10) * 9 / 16) + 10 : 44
            Text { visible: !line.modelData.items; x: view.side + 2; anchors { bottom: parent.bottom; bottomMargin: 12 } text: line.modelData.title ?? ""; color: Theme.ink; font.pixelSize: 14; font.weight: Font.DemiBold
                Text { anchors { left: parent.right; leftMargin: 8; baseline: parent.baseline } text: line.modelData.count ?? ""; color: Theme.dim; font.pixelSize: 12 } }
            Row {
                x: view.side; spacing: 10
                Repeater {
                    model: line.modelData.items ?? []
                    MouseArea {
                        id: cell
                        required property var modelData
                        required property int index
                        readonly property bool on: pg.on(modelData)
                        readonly property bool here: view.activeFocus && pg.row === line.index && pg.col === index
                        width: line.cell - 10; height: line.height - 10; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: pick()
                        function pick() { pg.row = line.index; pg.col = index; pg.take(modelData) }
                        Accessible.role: Accessible.RadioButton; Accessible.name: pg.named(modelData); Accessible.checkable: true; Accessible.checked: on
                        Accessible.onPressAction: pick()
                        ClippingRectangle {
                            anchors.fill: parent; radius: 12; color: Qt.alpha(Theme.ink, .06)
                            Image { anchors.fill: parent; source: cell.modelData[1] ? Picture.link(cell.modelData[1]) : ""; sourceSize: Qt.size(432, 0); fillMode: Image.PreserveAspectCrop; asynchronous: true; opacity: status === Image.Ready ? 1 : 0; scale: cell.containsMouse ? 1.05 : 1; Behavior on opacity { Glide { duration: Theme.quick } } Behavior on scale { Glide {} } }
                            Rectangle {      // its name, while the pointer is on it
                                anchors.bottom: parent.bottom; width: parent.width; height: 40; opacity: cell.containsMouse || cell.here ? 1 : 0; Behavior on opacity { Glide { duration: Theme.quick } }
                                gradient: Gradient { GradientStop { position: 0; color: "#00000000" } GradientStop { position: 1; color: "#c0000000" } }
                                Text { x: 10; anchors { bottom: parent.bottom; bottomMargin: 7 } width: parent.width - (cell.on ? 44 : 20); elide: Text.ElideRight; text: pg.named(cell.modelData); color: "#f7f5f1"; font.pixelSize: 12; textFormat: Text.PlainText }
                            }
                        }
                        Rectangle { anchors { fill: parent; margins: cell.on || cell.here ? -3 : 0 } radius: cell.on || cell.here ? 15 : 12; color: "transparent"; border { width: cell.on || cell.here ? 2 : 1; color: cell.here ? Theme.ink : cell.on ? Theme.accent : Theme.line } }
                        Rectangle { visible: cell.on; anchors { right: parent.right; bottom: parent.bottom; margins: 8 } width: 22; height: 22; radius: 11; color: Theme.solid; Icon { anchors.centerIn: parent; implicitSize: 13; name: "checkmark-symbolic"; dark: true } }
                    }
                }
            }
        }
    }
    function press() { const p = rows[row]?.items?.[col]; if (p) take(p) }
    SetScroll { view: view }
}
