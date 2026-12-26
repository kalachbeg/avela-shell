import QtQuick
import Quickshell
import "I18n.js" as T

// The desktop itself, on top of the wallpaper: files and programs in a grid on the first screen, and the menu of a right click on every one.
MouseArea {
    id: view
    required property var screen
    readonly property bool main: screen === Quickshell.screens[0]
    readonly property bool on: main && Desk.on
    readonly property int cw: Desk.cw
    readonly property int ch: Desk.ch
    acceptedButtons: Qt.LeftButton | Qt.RightButton; focus: true
    Accessible.ignored: !on; Accessible.role: Accessible.List; Accessible.name: T.tr("Desktop")
    Binding { target: Desk; property: "columns"; value: Math.max(1, Math.floor((view.width - 24) / view.cw)); when: view.main && view.width > 0 }
    Binding { target: Desk; property: "rows"; value: Math.max(1, Math.floor((view.height - Desk.top - 70) / view.ch)); when: view.main && view.height > 0 }

    function cell(x, y) { return Math.max(0, Math.min(Desk.columns - 1, Math.floor((x - Desk.left) / cw))) * Desk.rows + Math.max(0, Math.min(Desk.rows - 1, Math.floor((y - Desk.top) / ch))) }
    function under(x, y) { const n = cell(x, y); return x >= Desk.left && y >= Desk.top && x < Desk.left + Desk.columns * cw && y < Desk.top + Desk.rows * ch ? Object.keys(Desk.cells).find(id => Desk.cells[id] === n) ?? "" : "" }

    // ---- the empty desktop: a click lets go of everything, a drag draws a band
    property var before: []
    property point from
    property rect band
    onPressed: e => { forceActiveFocus(); from = Qt.point(e.x, e.y); before = e.modifiers & (Qt.ControlModifier | Qt.ShiftModifier) ? Desk.picked : []; if (on) Desk.choose(before) }
    onPositionChanged: e => {
        if (!(pressedButtons & Qt.LeftButton) || !on) return
        band = Qt.rect(Math.min(from.x, e.x), Math.min(from.y, e.y), Math.abs(e.x - from.x), Math.abs(e.y - from.y))
        const l = Object.keys(Desk.cells).filter(id => { const x = Desk.px(Desk.cells[id]) + 12, y = Desk.py(Desk.cells[id]) + 8; return band.right > x && band.left < x + cw - 24 && band.bottom > y && band.top < y + ch - 24 })
        const all = [...before, ...l.filter(id => !before.includes(id))]; if (all.join() !== Desk.chosen.join()) Desk.choose(all)
    }
    onReleased: band = Qt.rect(0, 0, 0, 0)
    onCanceled: band = Qt.rect(0, 0, 0, 0)
    onClicked: e => { if (e.button === Qt.RightButton) Desk.menuHere(Qt.point(e.x, e.y), cell(e.x, e.y), screen, main) }

    // ---- keys, once the desktop was clicked
    property bool keyed: false      // show where the keys are
    function step(dx, dy, add) {
        const here = Desk.cells[Desk.current], ids = Object.keys(Desk.cells); if (!ids.length) return
        if (here === undefined) { Desk.choose([ids.reduce((a, b) => Desk.cells[a] < Desk.cells[b] ? a : b)]); return }
        const [c, r] = Desk.at(here); let best = "", far = 1e9
        for (const id of ids) { const [x, y] = Desk.at(Desk.cells[id]), along = (x - c) * dx + (y - r) * dy, aside = Math.abs((x - c) * dy) + Math.abs((y - r) * dx), d = along + aside * 3; if (along > 0 && d < far) { far = d; best = id } }
        if (best) Desk.choose(add ? [...Desk.picked.filter(x => x !== best), best] : [best], best)
    }
    Keys.onPressed: e => {
        if (!on) return
        const ctrl = e.modifiers & Qt.ControlModifier, add = e.modifiers & Qt.ShiftModifier; keyed = true; e.accepted = true
        if (e.key === Qt.Key_Left) step(-1, 0, add); else if (e.key === Qt.Key_Right) step(1, 0, add); else if (e.key === Qt.Key_Up) step(0, -1, add); else if (e.key === Qt.Key_Down) step(0, 1, add)
        else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) Desk.open(Desk.picked)
        else if (e.key === Qt.Key_F2) { if (Desk.picked.length === 1) Desk.rename(Desk.picked[0]) }
        else if (e.key === Qt.Key_Delete && !add) Desk.trash(Desk.picked)
        else if (e.key === Qt.Key_A && ctrl) Desk.choose(Object.keys(Desk.cells), Desk.current)
        else if (e.key === Qt.Key_C && ctrl) { if (Desk.canPaste) Desk.clip(Desk.picked) }
        else if (e.key === Qt.Key_X && ctrl) { if (Desk.canPaste) Desk.take(Desk.picked) }
        else if (e.key === Qt.Key_Z && ctrl && !add) Desk.undo()
        else if (e.key === Qt.Key_V && ctrl) { if (Desk.canPaste) Desk.paste(-1) }
        else if (e.key === Qt.Key_Escape) { Desk.choose([]); Desk.letGo() }
        else if (e.key === Qt.Key_Menu || e.key === Qt.Key_F10 && add) {
            const n = Desk.cells[Desk.current]
            if (Desk.picked.length && n !== undefined) Desk.menuFor(Qt.point(Desk.px(n) + cw / 2, Desk.py(n) + 60), screen, true); else Desk.menuHere(Qt.point(width / 2, height / 3), 0, screen, main)
        } else e.accepted = false
    }

    // ---- dragging. It is a real drag of files, so windows can take them as well; dropped here they get a new place
    property string held: ""
    property int aim: -1             // the place below the pointer
    property string into: ""         // the folder below the pointer
    readonly property bool inside: drop.containsDrag && held !== ""
    function lift(tile, x, y) {
        held = tile.it.id; tile.count = Desk.picked.length
        tile.grabToImage(r => { tile.count = 0; if (!tile.pressed || held !== tile.it.id) { held = ""; return }
            hand.Drag.imageSource = r.url; hand.Drag.hotSpot = Qt.point(x, y); hand.uris = Desk.uris(Desk.picked).join("\r\n") + "\r\n"; hand.Drag.active = true })
    }
    Item {
        id: hand; property string uris
        Drag.dragType: Drag.Automatic; Drag.supportedActions: Qt.CopyAction | Qt.MoveAction | Qt.LinkAction; Drag.proposedAction: Qt.MoveAction; Drag.mimeData: ({ "text/uri-list": uris })
        Drag.onDragFinished: { Drag.active = false; view.held = ""; view.aim = -1; view.into = "" }
    }
    DropArea {
        id: drop; anchors.fill: parent; enabled: view.on
        onEntered: e => { if (!e.hasUrls && !view.held) e.accepted = false }
        onPositionChanged: e => { const id = view.under(e.x, e.y); view.into = Desk.byId[id]?.what === "folder" && !(view.held && Desk.chosen.includes(id)) ? id : ""; view.aim = view.cell(e.x, e.y) }
        onExited: { view.aim = -1; view.into = "" }
        onDropped: e => {
            const p = Qt.point(e.x, e.y), n = view.cell(e.x, e.y), to = view.into ? Desk.byId[view.into].uri : "", l = view.held ? Desk.uris(Desk.picked) : e.urls.map(u => u.toString()).filter(u => u.startsWith("file://"))
            if (view.held && !to) { const d = Desk.at(n), h = Desk.at(Desk.cells[view.held]), ids = Desk.picked.filter(id => Desk.cells[id] !== undefined)
                if (d[0] !== h[0] || d[1] !== h[1]) Desk.put(ids, ids.map(id => { const c = Desk.at(Desk.cells[id]); return Math.max(0, Math.min(Desk.columns - 1, c[0] + d[0] - h[0])) * Desk.rows + Math.max(0, Math.min(Desk.rows - 1, c[1] + d[1] - h[1])) })) }
            else if (l.length) Qt.callLater(() => Desk.menuDrop(p, l, to, to ? -1 : n, view.screen))
            e.accept(view.held ? Qt.MoveAction : Qt.CopyAction); view.aim = -1; view.into = ""      // the one it came from has nothing left to do
        }
    }
    Rectangle { visible: view.aim >= 0 && view.into === ""; x: Desk.px(Math.max(0, view.aim)) + 5; y: Desk.py(Math.max(0, view.aim)) + 4; width: view.cw - 10; height: view.ch - 8; radius: Theme.radius; color: Qt.alpha(Theme.accent, .16); border { width: 2; color: Qt.alpha(Theme.accent, .8) } }

    Repeater {
        model: ScriptModel { values: view.on ? Desk.items.filter(i => Desk.cells[i.id] !== undefined) : []; objectProp: "id" }
        DeskItem {
            id: tile
            required property var modelData
            readonly property int n: Desk.cells[modelData.id] ?? 0
            it: modelData; x: Desk.px(n) + 5; y: Desk.py(n) + 4; width: view.cw - 10; height: view.ch - 8
            chosen: Desk.chosen.includes(modelData.id); lit: view.keyed && Window.active && Desk.current === modelData.id; target: view.into === modelData.id; faint: view.held !== "" && hand.Drag.active && chosen || Desk.cut.includes(modelData.id)
            property point start
            property bool moved: false
            onPressed: e => {
                view.forceActiveFocus(); view.keyed = false; start = Qt.point(e.x, e.y); moved = false
                if (!(e.modifiers & (Qt.ControlModifier | Qt.ShiftModifier)) && !chosen) Desk.choose([modelData.id]); else if (e.button === Qt.RightButton && !chosen) Desk.flip(modelData.id)
            }
            onPositionChanged: e => { if (moved || !(pressedButtons & Qt.LeftButton) || Math.hypot(e.x - start.x, e.y - start.y) < 9) return; moved = true; if (!chosen) Desk.flip(modelData.id); view.lift(tile, start.x, start.y) }
            onReleased: if (!hand.Drag.active) view.held = ""
            onClicked: e => {
                if (moved) return
                if (e.button === Qt.RightButton) { const p = mapToItem(null, e.x, e.y); Desk.menuFor(p, view.screen) }
                else if (e.modifiers & (Qt.ControlModifier | Qt.ShiftModifier)) Desk.flip(modelData.id)
                else { Desk.choose([modelData.id]); if (Theme.oneClick) Desk.open([modelData.id]) }
            }
            onDoubleClicked: e => { if (e.button === Qt.LeftButton && !Theme.oneClick && !(e.modifiers & Qt.ControlModifier)) Desk.open([modelData.id]) }
        }
    }
    DeskItem {      // more files than places
        visible: view.on && Desk.more > 0; x: Desk.px(Desk.end) + 5; y: Desk.py(Desk.end) + 4; width: view.cw - 10; height: view.ch - 8
        it: ({ id: "", what: "folder", name: T.tr("%1 more").replace("%1", Desk.more) }); onClicked: Desk.work(["open", Desk.folder])
    }
    Rectangle { visible: view.band.width > 3 || view.band.height > 3; x: view.band.x; y: view.band.y; width: view.band.width; height: view.band.height; radius: 6; color: Qt.alpha(Theme.accent, .18); border { width: 1; color: Qt.alpha(Theme.accent, .8) } }
}
