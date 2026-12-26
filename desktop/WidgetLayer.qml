import QtQuick
import Quickshell

// The widgets of one screen, on the wallpaper and its icons, below the windows. They keep clear of each other, and the icons keep clear of them (Desk.taken).
Item {
    id: view
    required property var screen
    required property Item picture        // the wallpaper, for the glass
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
    // to the next one in this direction
    function walk(f, dx, dy) {
        let best = null, far = 1e9
        for (let i = 0; i < all.count; i++) { const o = all.itemAt(i); if (!o || o === f) continue; const x = o.x + o.width / 2 - f.x - f.width / 2, y = o.y + o.height / 2 - f.y - f.height / 2, along = x * dx + y * dy, d = along + 2 * Math.abs(x * dy + y * dx); if (along > 4 && d < far) { far = d; best = o } }
        if (best) best.forceActiveFocus()
    }

    onHeldChanged: if (!held) Widgets.over = null
    WidgetPlace { on: Widgets.over?.screen === view.screen; place: Widgets.over?.place ?? Qt.rect(0, 0, 0, 0) }
    Repeater {
        id: all; model: ScriptModel { values: view.mine; objectProp: "id" }
        WidgetFrame { required property var modelData; it: modelData; board: view; place: view.places[modelData.id] ?? Qt.rect(0, 0, 10, 10) }
    }
}
