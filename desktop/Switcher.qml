import QtQuick
import Quickshell
import Quickshell.Wayland
import "I18n.js" as T

// Alt+Tab: every window, the one used last comes first. Letting go of Alt switches.
PanelWindow {
    id: win
    visible: Ui.popup === "switcher"
    screen: Ui.screen ?? Quickshell.screens[0]
    WlrLayershell.namespace: "avela-switcher"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    onVisibleChanged: if (visible) { if (!order.length) start(); keys.forceActiveFocus() } else order = []

    property bool moved: false      // the pointer lights a window only after it has moved
    property var from: null
    function pointer(p) { if (!from) from = p; else if (p.x !== from.x || p.y !== from.y) moved = true }
    property var order: []      // addresses, as they were when it opened
    readonly property var shown: order.filter(a => Windows.list.some(w => w.window.address === a))
    onShownChanged: if (visible && order.length && !shown.length) Ui.close()
    function start() {
        const all = Windows.recent; moved = false; from = null; Windows.wanted = null
        order = all.map(w => w.window.address)
        grid.currentIndex = all.length > 1 && (all[0].window.workspace?.id ?? 1) > 0 ? 1 : 0      // 0: the last one was put away
    }
    function move(d) { if (shown.length) grid.currentIndex = (grid.currentIndex + d + shown.length) % shown.length }
    function step(d) {
        if (Ui.locked) return
        if (Ui.popup === "switcher") { move(d); return }
        if (!Windows.list.length) return
        start(); if (d < 0) grid.currentIndex = shown.length - 1
        Ui.close(); Ui.toggle("switcher", Windows.screen)
    }
    function pick(address) {
        if (Ui.popup !== "switcher") return
        const w = Windows.list.find(w => w.window.address === address)
        Ui.close(); if (w) Windows.show(w)
    }
    Connections { target: Windows; function onSwitching(step) { win.step(step) } function onSwitched() { win.pick(win.shown[grid.currentIndex]) } }

    MouseArea { anchors.fill: parent; onClicked: Ui.close() }
    Item {
        id: keys; focus: true
        Keys.onPressed: e => {
            let ok = true
            if (e.key === Qt.Key_Escape) Ui.close()
            else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) win.pick(win.shown[grid.currentIndex])
            else if (e.key === Qt.Key_Backtab || e.key === Qt.Key_Left || (e.key === Qt.Key_Tab && e.modifiers & Qt.ShiftModifier)) win.move(-1)
            else if (e.key === Qt.Key_Tab || e.key === Qt.Key_Right) win.move(1)
            else if (e.key === Qt.Key_Down) { if (grid.currentIndex + grid.columns < grid.count) grid.currentIndex += grid.columns }
            else if (e.key === Qt.Key_Up) { if (grid.currentIndex >= grid.columns) grid.currentIndex -= grid.columns }
            else ok = false
            e.accepted = ok
        }
    }
    Surface {
        anchors.centerIn: parent; width: grid.width + 44; height: grid.height + 44
        Accessible.role: Accessible.List; Accessible.name: T.tr("Windows")
        MouseArea { anchors.fill: parent }
        GridView {
            id: grid
            readonly property int columns: Math.max(1, Math.min(count, 7, Math.floor((win.width - 60) / cellWidth)))
            anchors.centerIn: parent; width: columns * cellWidth; height: Math.min(Math.ceil(count / columns), Math.max(1, Math.floor((win.height - 180) / cellHeight))) * cellHeight
            cellWidth: 132; cellHeight: 108; clip: true; boundsBehavior: Flickable.StopAtBounds; highlightMoveDuration: 0
            model: ScriptModel { values: win.shown }
            delegate: MouseArea {
                id: tile
                required property string modelData
                required property int index
                readonly property var it: Windows.list.find(w => w.window.address === modelData) ?? null
                readonly property var entry: it ? DesktopEntries.heuristicLookup(it.appId) : null
                readonly property string title: it?.window.title || entry?.name || it?.appId || ""
                width: grid.cellWidth; height: grid.cellHeight; hoverEnabled: true; onPositionChanged: e => win.pointer(mapToItem(null, e.x, e.y))
                onClicked: win.pick(modelData)
                Accessible.role: Accessible.ListItem; Accessible.name: title; Accessible.selected: GridView.isCurrentItem; Accessible.onPressAction: win.pick(modelData)
                Rectangle { anchors.fill: parent; anchors.margins: 3; radius: 14; color: Theme.ink; opacity: tile.GridView.isCurrentItem ? .16 : tile.containsMouse && win.moved ? .09 : 0; Behavior on opacity { NumberAnimation { duration: 120 } } }
                Icon { id: ic; anchors.horizontalCenter: parent.horizontalCenter; y: 13; implicitSize: 42; name: tile.entry?.icon || tile.it?.appId || ""; scale: tile.pressed ? .92 : 1; Behavior on scale { NumberAnimation { duration: 90 } } }
                Text { anchors { top: ic.bottom; topMargin: 7; left: parent.left; right: parent.right; leftMargin: 10; rightMargin: 10 } text: tile.title; color: Theme.ink; font.pixelSize: 12; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.Wrap; maximumLineCount: 2; elide: Text.ElideRight; textFormat: Text.PlainText }
            }
        }
    }
}
