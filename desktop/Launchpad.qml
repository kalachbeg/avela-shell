import QtQuick
import Quickshell
import Quickshell.Wayland
import "I18n.js" as T

// Every program, full screen, a page at a time: search, folders, your own order, and the ways to leave.
PanelWindow {
    id: win
    readonly property bool open: Ui.popup === "launchpad"
    property real shown: 0
    property real rest: 0      // the icons settle a moment after the rest
    visible: open || shown > 0 || swell.active
    WlrLayershell.namespace: "utility"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    mask: Region { width: win.open ? win.width : 0; height: win.open ? win.height : 0 }      // while it fades away, clicks go to what is below
    onOpenChanged: {
        if (open) {
            const to = Ui.screen ?? Windows.screen ?? Quickshell.screens[0]; if (screen !== to) screen = to
            field.text = ""; chosen = -1; power.sure = ""; folder.key = ""; menu.shut(); page = 0; glide.stop(); view = 0; swell.stop(); moving = false; field.forceActiveFocus()
        } else { menu.shut(); release() }
    }
    readonly property bool up: open && (backingWindowVisible || Theme.pace === 0)      // on the screen: now it can move
    onUpChanged: { if (up && shown === 0) { arrive.stop(); rest = 0 } shown = up ? 1 : 0; if (up) arrive.restart() }
    Appear on shown {}
    Glide { id: arrive; target: win; property: "rest"; to: 1; duration: Theme.ms(480) }

    // sizes, those of the screen: a window that is put away has none, and every icon would be read again for it
    readonly property int wideness: screen?.width ?? 1920
    readonly property int tallness: screen?.height ?? 1080
    readonly property int columns: Math.max(3, Math.min(7, Math.floor((wideness - 80) / 150)))
    readonly property int rows: Math.max(2, Math.min(5, Math.floor((tallness - 290) / 132)))
    readonly property int per: columns * rows
    readonly property int cw: Math.min(200, Math.floor((wideness - 80) / columns))
    readonly property int ch: Math.floor((tallness - 290) / rows)
    readonly property int left: Math.round((wideness - cw * columns) / 2)
    readonly property int top: 138
    readonly property int ic: Math.max(48, Math.min(96, ch - 64))

    // pages
    readonly property bool searching: field.text.trim() !== ""
    readonly property int pages: Math.max(1, Math.ceil((live ?? PadStore.keys).length / per))
    property int page: 0
    property real view: 0       // where we are, in pages
    property int chosen: -1     // the tile the keys are on
    onPagesChanged: if (page >= pages) turn(pages - 1)
    Glide { id: glide; target: win; property: "view"; duration: Theme.ms(440) }
    function turn(to) { grip0 = NaN; page = Math.max(0, Math.min(pages - 1, to)); glide.stop(); glide.from = view; glide.to = page; glide.start() }
    property real grip0: NaN      // where the page was when a hand took it, also in the middle of a glide
    function swipe(d) { glide.stop(); if (isNaN(grip0)) grip0 = view; const v = grip0 - d / width; view = v < 0 ? v / 3 : v > pages - 1 ? pages - 1 + (v - pages + 1) / 3 : v }
    function swiped(d, speed) { turn(page + (Math.abs(d) > width * .18 || Math.abs(speed) > .5 && Math.abs(d) > 20 ? (d < 0 ? 1 : -1) : 0)) }

    // what is in the hand
    property string held: ""
    property string from: ""        // the folder it was carried out of
    property var live: null         // the order while something is in the hand
    property string onto: ""        // what it would be dropped on
    property int want: -1           // the place it would move to
    property point hand
    property point grip
    property bool moving: false
    readonly property var slots: { const m = {}; (live ?? PadStore.keys).forEach((k, i) => m[k] = i); return m }
    function soft() { moving = true; still.restart() }
    Timer { id: still; interval: 500; onTriggered: win.moving = false }
    function lift(key, p, g) { power.sure = ""; chosen = -1; live = from ? [...PadStore.keys, key] : PadStore.keys.slice(); hand = p; grip = g; held = key }
    function carry(p) {
        hand = p
        const side = p.x < 64 ? -1 : p.x > width - 64 ? 1 : 0
        if (side && page + side >= 0 && page + side < pages) { flip.side = side; if (!flip.running) flip.start(); aim(-1); onto = ""; return }
        flip.stop()
        const c = Math.max(0, Math.min(columns - 1, Math.floor((p.x - left) / cw))), r = Math.max(0, Math.min(rows - 1, Math.floor((p.y - top) / ch)))
        const i = page * per + r * columns + c, d = live.indexOf(held)
        if (i >= live.length) { onto = ""; aim(live.length - 1 === d ? -1 : live.length - 1); return }
        if (i === d) { onto = ""; aim(-1); return }
        const dx = p.x - (left + c * cw + cw / 2), dy = p.y - (top + r * ch + (ch - 30) / 2)
        if (!held.startsWith("folder/") && Math.abs(dx) < ic * .42 && Math.abs(dy) < ic * .5) { onto = live[i]; aim(-1); return }
        onto = ""; const to = d < i ? (dx > 0 ? i : i - 1) : (dx > 0 ? i + 1 : i); aim(to === d ? -1 : to)
    }
    function aim(to) { if (to === want) return; want = to; if (to < 0) nudge.stop(); else nudge.restart() }
    Timer { id: nudge; interval: 110; onTriggered: { const l = win.live.filter(k => k !== win.held); l.splice(win.want, 0, win.held); win.soft(); win.live = l; win.want = -1 } }
    Timer { id: flip; property int side; interval: 520; repeat: true; onTriggered: { win.turn(win.page + side); if (win.page + side < 0 || win.page + side >= win.pages) stop() } }
    function release() { nudge.stop(); flip.stop(); want = -1; onto = ""; held = ""; from = ""; live = null }
    function drop() {
        const key = held, to = onto, order = live, was = from; if (!key) return
        if (nudge.running) { nudge.stop(); order.splice(order.indexOf(key), 1); order.splice(want, 0, key) }
        soft(); held = ""
        if (to && was) PadStore.takeOut(was, key)
        const made = to ? PadStore.join(to, key) : ""
        if (!to) { if (was) PadStore.takeOut(was, key, order); else PadStore.arrange(order) }
        release()
        if (made) { show(made); folder.name() }
    }
    function show(key) {
        const i = slots[key] ?? 0; folder.origin = Qt.point(left + (i % columns + .5) * cw, top + (Math.floor(i % per / columns) + .5) * ch - 15); power.sure = ""; folder.key = key
    }
    function hit(key, art) { if (PadStore.folders[key]) show(key); else run(key, art) }
    function run(id, art) { const a = PadStore.byId[id]; if (!a) return; if (art && Theme.pace > 0) swell.from(id, art); Ui.close(); Start.app(a) }

    function menuFor(id, p, inside, byKey) {
        power.sure = ""
        const f = PadStore.folders[id], a = PadStore.byId[id]
        if (f) { menu.show(p, [{ text: T.tr("Open folder"), icon: "document-open-symbolic", run: () => show(id) }, { text: T.tr("Rename"), icon: "document-edit-symbolic", run: () => { show(id); folder.name() } }, null, { text: T.tr("Undo folder"), icon: "edit-undo-symbolic", run: () => { soft(); PadStore.undo(id) } }], byKey); return }
        if (!a) return
        const pinned = Pins.ids.includes(id), hidden = PadStore.hidden.includes(id), l = [{ text: T.tr("Start"), icon: "media-playback-start-symbolic", run: () => run(id) }]
        for (const x of a.actions.slice(0, 5)) l.push({ text: x.name, icon: "go-next-symbolic", run: () => { Ui.close(); Start.app(a, x) } })
        l.push(null, { text: pinned ? T.tr("Remove from dock") : T.tr("Keep in dock"), icon: pinned ? "window-unpin-symbolic" : "window-pin-symbolic", run: () => Pins.toggle(id) })
        if (inside) l.push({ text: T.tr("Remove from folder"), icon: "edit-undo-symbolic", run: () => { soft(); PadStore.takeOut(inside, id); if (!PadStore.folders[inside]) folder.key = "" } })
        l.push({ text: hidden ? T.tr("Show again") : T.tr("Hide"), icon: hidden ? "view-visible-symbolic" : "view-hidden-symbolic", run: () => { soft(); PadStore.hide(id, !hidden) } })
        l.push({ text: T.tr("Remove program"), icon: "edit-delete-symbolic", run: () => { Ui.close(); Quickshell.execDetached([Prefs.folder + "/bin/avela", "settings", "software/" + id]) } })
        menu.show(p, l, byKey)
    }
    function menuHere(p) {
        const l = [{ text: T.tr("Sort by name"), icon: "view-sort-ascending-symbolic", run: () => { soft(); PadStore.sort() } }]
        if (PadStore.away) l.push({ text: PadStore.all ? T.tr("Hide them again") : T.tr("Show hidden programs") + " (" + PadStore.away + ")", icon: PadStore.all ? "view-hidden-symbolic" : "view-visible-symbolic", run: () => { soft(); PadStore.all = !PadStore.all } })
        menu.show(p, l)
    }

    // keys: the search field has the keyboard, so typing always searches
    function choose(i) { const n = PadStore.keys.length; if (!n) return; chosen = Math.max(0, Math.min(n - 1, i)); if (Math.floor(chosen / per) !== page) turn(Math.floor(chosen / per)) }
    function arrow(dx, dy, carry) {
        if (searching) { results.move(dx, dy); return }
        if (folder.open) { folder.move(dx + dy * folder.columns); return }
        if (chosen < 0) { if (dx && !carry) turn(page + dx); else if (dy > 0) choose(page * per); return }
        let to = chosen + dx + dy * columns
        if (carry) { to = Math.max(0, Math.min(PadStore.keys.length - 1, to)); if (to === chosen) return; const l = PadStore.keys.slice(), k = l.splice(chosen, 1)[0]; l.splice(to, 0, k); soft(); PadStore.arrange(l); choose(to); return }
        if (dy < 0 && chosen % per < columns) { chosen = -1; return }
        if (dy > 0 && chosen % per >= per - columns) return
        choose(to)
    }
    function key(e) {
        const enter = e.key === Qt.Key_Return || e.key === Qt.Key_Enter, ctrl = e.modifiers & Qt.ControlModifier
        if (menu.open) { menu.key(e); return true }
        if (e.key === Qt.Key_Escape) { if (held) release(); else if (power.sure) power.sure = ""; else if (field.text) field.text = ""; else if (folder.open) folder.key = ""; else Ui.close(); return true }
        if (held) return true
        if (enter) {
            if (searching) results.go(results.at)
            else if (folder.open) { if (folder.chosen >= 0) run(folder.apps[folder.chosen]) }
            else if (chosen >= 0) { hit(PadStore.keys[chosen]); if (folder.open) folder.chosen = 0 }
            return true
        }
        if (e.modifiers & Qt.ShiftModifier && !(e.key === Qt.Key_F10)) return false
        if (e.key === Qt.Key_Right) arrow(1, 0, ctrl)
        else if (e.key === Qt.Key_Left) arrow(-1, 0, ctrl)
        else if (e.key === Qt.Key_Down) arrow(0, 1, ctrl)
        else if (e.key === Qt.Key_Up) arrow(0, -1, ctrl)
        else if (e.key === Qt.Key_PageDown && !searching && !folder.open) { chosen = -1; turn(page + 1) }
        else if (e.key === Qt.Key_PageUp && !searching && !folder.open) { chosen = -1; turn(page - 1) }
        else if (e.key === Qt.Key_Menu || e.key === Qt.Key_F10) {
            if (searching) { const a = results.find.programs[results.at]; if (a) menuFor(a.id, Qt.point(width / 2, height / 3), "", true) }
            else if (folder.open) { if (folder.chosen >= 0) menuFor(folder.apps[folder.chosen], Qt.point(width / 2, height / 2), folder.key, true) }
            else if (chosen >= 0) menuFor(PadStore.keys[chosen], Qt.point(left + (chosen % columns + .5) * cw, top + (Math.floor(chosen % per / columns) + .5) * ch), "", true)
        }
        else if (e.key === Qt.Key_F2 && !searching) { if (folder.open) folder.name(); else { const k = PadStore.keys[chosen]; if (PadStore.folders[k]) { show(k); folder.name() } } }
        else return false
        return true
    }

    PadBack { id: back; anchors.fill: parent; opacity: win.shown }
    Item {
        id: scene; anchors.fill: parent; opacity: Math.min(1, win.shown * 1.4); Accessible.role: Accessible.Pane; Accessible.name: T.tr("Applications")
        transform: Scale { origin { x: Ui.padX || win.width / 2; y: win.height - 30 } xScale: .86 + .14 * win.shown; yScale: xScale }

        Item {
            id: stage; anchors.fill: parent
            // steps back while a folder is open
            opacity: 1 - .8 * folder.shown; scale: 1 - .04 * folder.shown
            MouseArea {     // the space between: click closes, drag turns the page
                id: ground; anchors.fill: parent; acceptedButtons: Qt.LeftButton | Qt.RightButton
                property real x0
                property real t0
                property bool moved
                onPressed: e => { x0 = e.x; t0 = Date.now(); moved = false }
                onPositionChanged: e => { if (!(pressedButtons & Qt.LeftButton) || win.searching) return; if (!moved && Math.abs(e.x - x0) > 9) moved = true; if (moved) win.swipe(e.x - x0) }
                onReleased: e => { if (moved) win.swiped(e.x - x0, (e.x - x0) / Math.max(1, Date.now() - t0)) }
                onCanceled: if (moved) win.turn(win.page)
                onClicked: e => { if (moved) return; if (e.button === Qt.RightButton) { if (!win.searching) win.menuHere(Qt.point(e.x, e.y)) } else if (power.sure) power.sure = ""; else Ui.close() }
                property int sum: 0
                // a touchpad sends many small steps: one page for each movement of the fingers
                Timer { id: quiet; interval: 120; onTriggered: ground.rest() }
                property real way: 0          // the page follows the fingers and glides to rest behind them
                function rest() { quiet.stop(); const s = sum, w = way; sum = 0; way = 0; if (s) win.turn(win.page + (Math.abs(s) >= 60 || Math.abs(w) > win.width * .18 ? (s < 0 ? 1 : -1) : 0)) }
                onWheel: e => {
                    const d = Math.abs(e.angleDelta.x) > Math.abs(e.angleDelta.y) ? e.angleDelta.x : e.angleDelta.y
                    if (e.phase === Qt.ScrollEnd && sum) { rest(); return }
                    if (win.searching || !d || win.held) return
                    win.chosen = -1
                    if (d % 120 === 0 && !sum) { win.turn(win.page - Math.sign(d)); return }
                    quiet.restart(); sum += d; way = Math.max(-win.width, Math.min(win.width, sum * win.width / 900)); win.swipe(way)
                }
            }
            Item {
                id: track; x: -win.view * win.width; width: win.width; height: win.height
                transform: Scale { origin { x: win.view * win.width + win.width / 2; y: win.height * .45 } xScale: .93 + .07 * win.rest; yScale: xScale }
                opacity: win.searching ? 0 : 1; visible: opacity > 0; Behavior on opacity { Glide { duration: Theme.quick } }
                readonly property int first: Math.floor(win.view)
                readonly property int last: Math.ceil(win.view)
                Repeater {
                    // the order here never matters, each one knows its place
                    model: ScriptModel { values: (win.from && win.held ? [...PadStore.keys, win.held] : PadStore.keys).slice().sort() }
                    PadTile {
                        id: tile
                        required property string modelData
                        readonly property int slot: win.slots[modelData] ?? 0
                        readonly property int sheet: Math.floor(slot / win.per)
                        readonly property point pos: held ? Qt.point(win.hand.x - win.grip.x - track.x, win.hand.y - win.grip.y) : Qt.point(sheet * win.width + win.left + slot % win.columns * win.cw, win.top + Math.floor(slot % win.per / win.columns) * win.ch)
                        key: modelData; ic: win.ic; width: win.cw; height: win.ch; x: pos.x; y: pos.y; z: held ? 2 : 0
                        visible: held || sheet >= track.first && sheet <= track.last || win.moving
                        held: win.held === modelData; target: win.onto === modelData; lit: win.chosen >= 0 && slot === win.chosen
                        Behavior on x { enabled: win.moving && !tile.held; Glide {} }
                        Behavior on y { enabled: win.moving && !tile.held; Glide {} }
                        onHit: win.hit(modelData, art); onMenu: p => win.menuFor(modelData, p, "")
                        onLifted: (p, grip) => win.lift(modelData, p, grip); onCarried: p => { if (win.held) win.carry(p) } onDropped: win.drop(); onLost: win.release()
                        onSwiping: d => win.swipe(d); onSwiped: d => win.swiped(d, 0)
                    }
                }
            }
            PadResults {
                id: results; anchors { left: parent.left; right: parent.right; leftMargin: 40; rightMargin: 40 } y: win.top; height: win.height - 290; ic: Math.min(80, win.ic)
                opacity: win.searching ? 1 : 0; visible: opacity > 0; Behavior on opacity { Glide { duration: Theme.quick } }
                find: PadFind { text: field.text } onMenu: (id, p) => win.menuFor(id, p, "")
            }
            Text { anchors.centerIn: parent; visible: PadStore.keys.length === 0 && !win.searching; text: T.tr("No results"); color: Theme.soft; font.pixelSize: 16 }
            Glass {
                id: box; anchors.horizontalCenter: parent.horizontalCenter; y: 60; width: 400; height: 46; radius: 23; shadow: false; backdrop: back; tint: Qt.alpha(Theme.base, .42)
                Rectangle { anchors.fill: parent; radius: 23; color: "transparent"; border { width: 1; color: Qt.alpha(Theme.accent, win.searching ? .8 : .4) } Behavior on border.color { Tint {} } }
                MouseArea { anchors.fill: parent; cursorShape: Qt.IBeamCursor; onClicked: field.forceActiveFocus() }
                Icon { x: 17; anchors.verticalCenter: parent.verticalCenter; implicitSize: 18; name: "search-symbolic" }
                TextInput {
                    id: field; anchors { left: parent.left; right: parent.right; leftMargin: 46; rightMargin: 44; verticalCenter: parent.verticalCenter }
                    color: Theme.ink; font.pixelSize: 15; clip: true; focus: true; selectByMouse: true; selectionColor: Theme.fill; selectedTextColor: Theme.dark; maximumLength: 200
                    Accessible.role: Accessible.EditableText; Accessible.name: T.tr("Search applications, files and settings")
                    onTextChanged: { results.at = 0; win.chosen = -1; if (text) { folder.key = ""; menu.shut(); power.sure = "" } }
                    Text { visible: !field.text; width: parent.width; elide: Text.ElideRight; text: T.tr("Search applications, files and settings"); color: Theme.soft; font: field.font }
                    Keys.onPressed: e => e.accepted = win.key(e)
                }
                MouseArea {
                    visible: field.text !== ""; anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter } width: 30; height: 30; hoverEnabled: true; onClicked: { field.text = ""; field.forceActiveFocus() }
                    Accessible.role: Accessible.Button; Accessible.name: T.tr("Clear"); Accessible.onPressAction: field.text = ""
                    Rectangle { anchors.fill: parent; radius: 15; color: Theme.ink; opacity: parent.containsMouse ? .14 : 0 }
                    Icon { anchors.centerIn: parent; implicitSize: 14; name: "window-close-symbolic"; opacity: .8 }
                }
            }
            Row {
                anchors { horizontalCenter: parent.horizontalCenter; bottom: power.top; bottomMargin: 24 } spacing: 4; visible: win.pages > 1 && !win.searching
                Repeater {
                    model: win.pages
                    MouseArea {
                        id: dot
                        required property int index
                        readonly property real near: Math.max(0, 1 - Math.abs(win.view - index))      // the lit one stretches from dot to dot
                        width: 16 + 14 * near; height: 20; hoverEnabled: true; onClicked: { win.chosen = -1; win.turn(index) }
                        Accessible.role: Accessible.PageTab; Accessible.name: T.tr("Page") + " " + (index + 1); Accessible.selected: win.page === index; Accessible.onPressAction: win.turn(index)
                        Rectangle { anchors.centerIn: parent; width: parent.width - 8; height: 8; radius: 4; color: Qt.alpha(Theme.ink, dot.containsMouse ? .5 : .3); Rectangle { anchors.fill: parent; radius: 4; color: Theme.accent; opacity: dot.near } }
                    }
                }
            }
            PadPower { id: power; backdrop: back; anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 34 } onDone: field.forceActiveFocus() }
        }
        PadFolder {
            id: folder; anchors.fill: parent; backdrop: back; ic: Math.min(80, win.ic)
            onRun: (id, art) => win.run(id, art); onMenu: (id, p) => win.menuFor(id, p, key); onDone: field.forceActiveFocus()
            onOut: (id, p) => { win.from = last; win.lift(id, p, Qt.point(win.cw / 2, win.ch / 2 - 15)); win.carry(p) }
            onCarriedOut: p => { if (win.held) win.carry(p) }
            onDroppedOut: { key = ""; win.drop() }
            onLost: { key = ""; win.release() }
        }
        PadMenu { id: menu }
    }
    // the icon of the program that starts comes towards you and is gone; made only for that moment
    LazyLoader {
        id: swell
        property string key
        property rect at
        function stop() { active = false }
        function from(id, art) { stop(); at = art.mapToItem(null, 0, 0, art.width, art.height); key = id; active = true }
        Icon {
            id: big; parent: win.contentItem; name: PadStore.byId[swell.key]?.icon ?? ""; x: swell.at.x; y: swell.at.y; implicitSize: swell.at.width
            ParallelAnimation {
                running: true; onFinished: swell.active = false
                Glide { target: big; property: "scale"; from: 1; to: 1.7; duration: Theme.come }
                NumberAnimation { target: big; property: "opacity"; from: 1; to: 0; duration: Theme.come; easing.type: Easing.InOutQuad }
            }
        }
    }
}
