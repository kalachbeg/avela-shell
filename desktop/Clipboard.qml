import QtQuick
import Quickshell
import Quickshell.Wayland
import "I18n.js" as T

// Super+V: what was copied before. A click or Enter puts it back on the clipboard.
PanelWindow {
    id: win
    Pop { id: pop; win: win; name: "clipboard"; place: Ui.screen ?? Windows.screen ?? Quickshell.screens[0]
        onOpened: { find.text = ""; win.rest(); win.fresh = true; Clip.look(); list.currentIndex = 0; list.positionViewAtBeginning(); find.input.forceActiveFocus() } }
    visible: pop.there; onVisibleChanged: if (!visible) Clip.leave()
    WlrLayershell.namespace: "utility"
    BackgroundEffect.blurRegion: Region { item: Theme.sheer && pop.still ? board : null; radius: Theme.radius }
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: pop.on ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    mask: pop.mask
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    Hotkey { owner: "plasmashell"; name: "show-on-mouse-pos"; text: T.tr("Clipboard"); keys: ["Meta+V"]; onHit: Ui.toggle("clipboard", Windows.screen) }
    readonly property bool known: Clip.known      // Clip starts with the session, not with the first look
    readonly property var shown: { const q = find.text.trim().toLocaleLowerCase(); return q ? Clip.list.filter(e => (e.kind === "picture" ? T.tr("Picture") : e.text).toLocaleLowerCase().includes(q)) : Clip.list }
    onShownChanged: Qt.callLater(settle)
    property bool fresh: true      // nothing chosen yet: the newest is, also when the list changes just after opening
    function settle() { if (fresh) { list.currentIndex = 0; list.positionViewAtBeginning() } else list.currentIndex = Math.max(0, Math.min(shown.length - 1, list.currentIndex)) }
    // a resting pointer chooses nothing, also when the rows move below it
    property var from: null
    property bool moved: false
    function rest() { from = null; moved = false }
    function pointer(p) { if (!from) from = p; else if (Math.abs(p.x - from.x) + Math.abs(p.y - from.y) > 3) moved = true }
    function pick(e) { if (!e) return; Ui.close(); Clip.pick(e) }
    function move(d) { rest(); fresh = false; if (shown.length) { list.currentIndex = Math.max(0, Math.min(shown.length - 1, list.currentIndex + d)); list.positionViewAtIndex(list.currentIndex, ListView.Contain) } }

    MouseArea { anchors.fill: parent; onClicked: Ui.close() }
    Surface {
        id: board; blurred: pop.still; behind: Behind.at(win.screen, x, y, width, height)
        Behavior on color { Tint {} }
        anchors.horizontalCenter: parent.horizontalCenter; y: Math.max(52, Math.round((parent.height - height) / 2)); width: 480; height: Math.min(560, parent.height - 140)
        opacity: pop.fade; transform: Scale { origin { x: board.width / 2; y: board.height / 2 } xScale: pop.size; yScale: pop.size }
        MouseArea { anchors.fill: parent }
        HoverHandler { onPointChanged: if (hovered) win.pointer(point.scenePosition) }
        Text { x: 22; y: 14; height: 32; verticalAlignment: Text.AlignVCenter; text: T.tr("Clipboard"); color: Theme.ink; font.pixelSize: 16; font.weight: Font.DemiBold }
        CalChip { anchors { right: parent.right; rightMargin: 16 } y: 17; visible: Clip.list.length > 0; text: T.tr("Clear all"); onHit: { Clip.clear(); find.input.forceActiveFocus() } }
        SetField {
            id: find; x: 16; y: 54; width: parent.width - 32; icon: "search-symbolic"; hint: T.tr("Search"); onAccepted: win.pick(win.shown[list.currentIndex])
            input.Keys.onEscapePressed: Ui.close(); input.Keys.onDownPressed: win.move(1); input.Keys.onUpPressed: win.move(-1)
            input.Keys.onDeletePressed: e => { if (find.text || !win.shown.length) e.accepted = false; else { win.rest(); win.fresh = false; Clip.remove(win.shown[list.currentIndex]) } }
        }
        Column {
            anchors { centerIn: parent; verticalCenterOffset: 30 } visible: win.known && win.shown.length === 0; spacing: 8; width: parent.width - 80
            Icon { anchors.horizontalCenter: parent.horizontalCenter; implicitSize: 30; name: "edit-paste-symbolic"; fallback: "edit-paste"; opacity: .3 }
            Text { width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.Wrap; text: find.text ? T.tr("No results") : T.tr("What you copy shows up here until you log out."); color: Theme.soft; font.pixelSize: 13 }
        }
        Text { anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 12 } visible: win.shown.length > 0; text: T.tr("Click one, then paste it with Ctrl+V"); color: Theme.dim; font.pixelSize: 12 }
        ListView {
            id: list; anchors { fill: parent; topMargin: 102; leftMargin: 16; rightMargin: 16; bottomMargin: 40 } clip: true; spacing: 6; boundsBehavior: Flickable.StopAtBounds
            model: ScriptModel { values: win.shown; objectProp: "id" }
            displaced: Transition { Glide { property: "y" } }
            delegate: Rectangle {
                id: card
                required property var modelData
                required property int index
                readonly property bool on: list.currentIndex === index
                readonly property bool picture: modelData.kind === "picture"
                width: list.width; height: picture ? 116 : Math.max(44, words.implicitHeight + (under.visible ? 40 : 24)); radius: 12; color: on ? Qt.alpha(Theme.fill, .32) : Qt.alpha(Theme.ink, over.containsMouse ? .1 : .06)
                Behavior on color { Tint {} }
                Accessible.role: Accessible.ListItem; Accessible.name: picture ? T.tr("Picture") : modelData.text.slice(0, 200); Accessible.selected: on; Accessible.onPressAction: win.pick(modelData)
                MouseArea { id: over; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: win.pick(card.modelData); onPositionChanged: if (win.moved) { win.fresh = false; list.currentIndex = card.index } }
                Image { visible: card.picture; x: 12; y: 10; width: parent.width - 60; height: 96; fillMode: Image.PreserveAspectFit; horizontalAlignment: Image.AlignLeft; asynchronous: true; mipmap: true; sourceSize: Qt.size(0, 192); source: card.picture ? "file://" + card.modelData.file : "" }
                Icon { id: pic; visible: card.modelData.kind === "files"; x: 12; y: 10; implicitSize: 24; name: "folder-documents"; fallback: "folder" }
                Text { id: words; visible: !card.picture; x: pic.visible ? 48 : 14; y: 12; width: parent.width - x - 44; text: card.modelData.text.split("\n").slice(0, 3).join("\n"); color: Theme.ink; font.pixelSize: 13; wrapMode: Text.Wrap; maximumLineCount: 3; elide: Text.ElideRight; textFormat: Text.PlainText }
                Text { id: under; visible: !card.picture && card.modelData.more > 3; anchors { left: words.left; top: words.bottom; topMargin: 2 } text: card.modelData.more + " " + T.tr(card.modelData.kind === "files" ? "files" : "lines"); color: Theme.dim; font.pixelSize: 11 }
                MouseArea {
                    id: x; anchors { right: parent.right; top: parent.top; margins: 8 } width: 26; height: 26; hoverEnabled: true; onClicked: Clip.remove(card.modelData)
                    Accessible.role: Accessible.Button; Accessible.name: T.tr("Remove"); Accessible.onPressAction: Clip.remove(card.modelData)
                    Rectangle { anchors.fill: parent; radius: 13; color: Theme.ink; opacity: x.containsMouse ? .12 : 0 }
                    Icon { anchors.centerIn: parent; implicitSize: 14; name: "window-close-symbolic"; opacity: x.containsMouse ? 1 : card.on || over.containsMouse ? .7 : 0 }
                }
            }
        }
    }
}
