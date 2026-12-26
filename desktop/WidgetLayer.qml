import QtQuick
import Quickshell

// The widgets of one screen, on the wallpaper and its icons, below the windows. They keep clear of each other, and the icons keep clear of them (Desk.taken).
Item {
    id: view
    required property var screen
    required property Item picture        // the wallpaper, for the glass
    readonly property bool editing: Widgets.editing
    readonly property bool main: screen === Quickshell.screens[0]
    readonly property bool seen: !Ui.locked && !Windows.filled(screen)
    readonly property var mine: Widgets.on ? Widgets.those(screen) : []
    readonly property var places: Widgets.layout(mine, width, height)
    property bool keyed: true             // show where the keys are, unless the pointer brought them
    property var held: null               // the one in the hand
    signal leave()                        // the keys go back to the icons
    Binding { target: Widgets; property: "keeper"; value: true }
    Binding { target: Ground; property: "wanted"; value: true; when: view.mine.length > 0; restoreMode: Binding.RestoreNone }

    // the places of icons that lie below a widget
    Binding {
        target: Desk; property: "taken"; when: view.main; value: {
            const t = {}; for (const id in view.places) { const p = view.places[id]
                for (let n = 0; n < Desk.room; n++) { const x = Desk.px(n), y = Desk.py(n); if (p.x < x + Desk.cw - 12 && p.x + p.width > x + 12 && p.y < y + Desk.ch - 12 && p.y + p.height > y + 12) t[n] = true } }
            return t
        }
    }
    function drop(id) { if (held && held.it?.id === id) held = null }
    function others(id) { return Object.keys(places).filter(k => k !== id).map(k => places[k]) }

    // it may go to another screen: "over" says where it would stand, on which
    function aim(f, p) {
        const gx = screen.x + p.x, gy = screen.y + p.y, to = Quickshell.screens.find(s => gx >= s.x && gy >= s.y && gx < s.x + s.width && gy < s.y + s.height) ?? screen
        const all = to === screen ? others(f.it.id) : Object.values(Widgets.layout(Widgets.those(to), to.width, to.height))
        Widgets.over = { screen: to, place: Widgets.snap(Qt.rect(f.at.x + screen.x - to.x, f.at.y + screen.y - to.y, f.width, f.height), all, to.width, to.height) }
    }
    function land(f, p) {
        aim(f, p); const to = Widgets.over.screen, at = Widgets.written(Widgets.over.place, to.width, to.height); held = null
        Widgets.change(f.it.id, { screen: to === Quickshell.screens[0] ? "" : to.name, x: at[0], y: at[1] })
    }
    function settle(f, r) { const at = Widgets.written(r, width, height); Widgets.change(f.it.id, { x: at[0], y: at[1] }) }
    function push(f, dx, dy) { settle(f, Widgets.clear(Qt.rect(f.place.x + dx * Desk.cw / 2, f.place.y + dy * Desk.ch / 2, f.width, f.height), others(f.it.id), width, height)) }
    // another size, with one corner where it was
    function resize(f, size, x, y, right) { const b = Widgets.box(Object.assign({}, f.it, { size: size })), at = Widgets.written(Widgets.clear(Qt.rect(right ? x - b.width : x, y, b.width, b.height), others(f.it.id), width, height), width, height); Widgets.change(f.it.id, { size: size, x: at[0], y: at[1] }) }
    function toPanel() { panel.item?.take() }
    function frameOf(id) { for (let i = 0; i < all.count; i++) if (all.itemAt(i)?.it.id === id) return all.itemAt(i); return null }
    // to the next one in this direction
    function walk(f, dx, dy) {
        let best = null, far = 1e9
        for (let i = 0; i < all.count; i++) { const o = all.itemAt(i); if (!o || o === f) continue; const x = o.x + o.width / 2 - f.x - f.width / 2, y = o.y + o.height / 2 - f.y - f.height / 2, along = x * dx + y * dy, d = along + 2 * Math.abs(x * dy + y * dx); if (along > 4 && d < far) { far = d; best = o } }
        if (best) best.forceActiveFocus()
    }

    // ---- while they are arranged the desktop steps back; a click on it ends that
    onEditingChanged: if (editing) { keyed = false; const f = frameOf(Widgets.chosen) ?? all.itemAt(0); if (f) f.forceActiveFocus(); else ended.forceActiveFocus() }
    Rectangle { id: ended; anchors.fill: parent; color: Qt.alpha(Ground.deep, .34); visible: opacity > 0; opacity: view.editing ? 1 : 0; Behavior on opacity { Glide {} }
        Keys.onPressed: e => { if (e.key === Qt.Key_Escape) Widgets.done(); else if (e.key === Qt.Key_Z && e.modifiers & Qt.ControlModifier) Widgets.undo(); else if (e.key === Qt.Key_Tab && all.count) all.itemAt(0).forceActiveFocus(); else return; e.accepted = true }
        // the one with the keys was removed: they do not get lost
        Connections { target: view; function onMineChanged() { if (view.editing) Qt.callLater(() => { if (view.editing && !Widgets.chosen && !all.count || !view.Window.activeFocusItem || view.Window.activeFocusItem === view.Window.contentItem) (all.itemAt(0) ?? ended).forceActiveFocus() }) } }
        MouseArea { anchors.fill: parent; enabled: view.editing; acceptedButtons: Qt.LeftButton | Qt.RightButton; onClicked: if (Widgets.chosen) Widgets.chosen = ""; else Widgets.done() } }

    onHeldChanged: if (!held) Widgets.over = null
    WidgetPlace { on: Widgets.over?.screen === view.screen; place: Widgets.over?.place ?? Qt.rect(0, 0, 0, 0) }
    Repeater {
        id: all; model: ScriptModel { values: view.mine; objectProp: "id" }
        WidgetFrame { required property var modelData; it: modelData; board: view; place: view.places[modelData.id] ?? Qt.rect(0, 0, 10, 10) }
    }
    Loader { z: 4; anchors.fill: parent; active: view.editing; sourceComponent: WidgetTools { board: view } }
    Loader { id: panel; z: 5; anchors.fill: parent; active: view.editing && !view.held && view.mine.some(e => e.id === Widgets.chosen); sourceComponent: WidgetPanel { board: view } }
}
