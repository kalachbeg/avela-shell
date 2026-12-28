import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "I18n.js" as T

// The window is as wide as the screen and never changes its size: everything that moves does so inside it, and only the dock itself takes the pointer.
PanelWindow {
    id: dock
    WlrLayershell.namespace: "dock"
    // told where the dock is, not which item: a region does not notice that the item's parent slides, and the frosted glass would stay behind
    BackgroundEffect.blurRegion: Region { x: face.x; y: body.y; width: Theme.sheer && body.visible ? face.width : 0; height: width ? Math.max(0, Math.min(face.height, dock.height - body.y)) : 0; radius: Theme.radius }
    anchors { bottom: true; left: true; right: true }
    // away: it slides below the edge and leaves two pixels there; the pointer on them brings it back
    readonly property bool full: Windows.filled(screen)
    readonly property bool free: Prefs.dock === "hidden" || (Prefs.dock === "away" && full)
    readonly property bool away: free && !held && !carrying && !peek.visible && Ui.popup !== "dock"
    readonly property rect ledge: away ? Qt.rect(0, 0, 0, 0) : Qt.rect(start - 10, screen.height - 60, end - start + 20, 52)      // on the screen, for the rain
    property bool held: false
    HoverHandler { id: over; onHoveredChanged: { late.stop(); soon.stop(); if (!hovered) late.restart(); else if (dock.away) soon.restart(); else dock.held = true } }
    Timer { id: soon; interval: 110; onTriggered: dock.held = true }      // as in the top bar: a pointer that only passes by does not call it
    Timer { id: late; interval: 1000; onTriggered: dock.held = false }      // it stays a second: a pointer that slips off for a moment does not make it and the window below jump
    // the same when a window begins to fill the screen: that one comes to rest first
    onFreeChanged: if (free && !over.hovered) { held = true; late.restart() }
    exclusiveZone: free && (away || !full) ? 0 : 60      // a window that fills the screen moves up for it, as it does for the bar
    readonly property int above: 44      // room over the dock for icons that jump or grow
    mask: Region { x: face.x; width: face.width; y: dock.above + (dock.away ? 58 : dock.swell > 0 ? -14 : 0); height: dock.away ? 2 : dock.swell > 0 ? 74 : 60 }
    implicitHeight: above + 60
    color: "transparent"

    LazyLoader { active: Mood.dock && !Game.on; DockLogo { below: dock } }
    LazyLoader { active: Animals.dock.length > 0 && !Game.on && dock.screen === Quickshell.screens[0]; PetDock { below: dock } }
    Binding { target: Ui; property: "padX"; value: dock.start + 30 }

    DockPreview { id: peek; screen: dock.screen; apps: dock.apps; left: 0 }

    // pinned programs in their own order, then the others that are open
    readonly property var apps: {
        const open = {}, name = w => Windows.entry(w.appId)?.id ?? w.appId
        const starts = new Set(Windows.starting.map(id => Windows.entry(id)?.id ?? id))
        for (const w of Windows.list) { const n = name(w); if (!open[n]) open[n] = []; open[n].push(w) }
        for (const id of starts) if (!open[id] && DesktopEntries.applications.values.some(a => a.id === id)) open[id] = []
        return Pins.sorted([...Pins.ids.filter(id => open[id] || DesktopEntries.applications.values.some(a => a.id === id)), ...Object.keys(open).filter(id => !Pins.ids.includes(id))])
            .map(id => ({ id: id, windows: open[id] ?? [], starting: starts.has(id), gone: false }))
    }
    // the same with those that just left: they shrink away while the others move together
    property var shown: []
    property bool settled: false      // the first icons are simply there
    onAppsChanged: {
        const l = apps.slice(), ids = new Set(l.map(a => a.id))
        if (settled && Theme.pace) shown.forEach((a, i) => { if (!ids.has(a.id)) l.splice(Math.min(i, l.length), 0, { id: a.id, windows: [], starting: false, gone: true }) })
        shown = l; if (l.some(a => a.gone)) sweep.restart()
    }
    Timer { id: sweep; interval: Theme.ms(240); onTriggered: dock.shown = dock.apps }
    Timer { running: true; interval: 1500; onTriggered: dock.settled = true }

    // ---- places: start, the programs, the trash, 60 pixels each; "start" is where the first one begins
    readonly property int count: apps.length + 2
    property real start: (screen.width - count * 60) / 2
    property real end: (screen.width + count * 60) / 2
    Behavior on start { enabled: dock.settled; Glide {} }
    Behavior on end { enabled: dock.settled; Glide {} }
    component Glide: NumberAnimation { duration: Theme.ms(260); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.glide }

    // ---- a program that is held goes along with the pointer, the others make room for it; where it is let go it stays
    property string carrying: ""
    property var order: []      // the ids from the left, as long as one is carried
    property real hand: 0       // the left edge of the carried one
    function lift(it) { peek.hush(it); if (Ui.popup === "dock") Ui.popup = ""; hand = it.x; order = apps.map(a => a.id); carrying = it.modelData.id }
    function carry(x) {
        hand = Math.max(start + 60, Math.min(start + (count - 2) * 60, x))
        const l = order.filter(id => id !== carrying), to = Math.round((hand - start) / 60) - 1
        if (order.indexOf(carrying) !== to) { l.splice(to, 0, carrying); order = l }
    }
    function drop(here) { if (here && String(order) !== String(apps.map(a => a.id))) Pins.arrange(order); carrying = ""; order = [] }
    onCountChanged: if (carrying) drop(false)      // another one came or left meanwhile

    // ---- icons under the pointer grow, if wanted. The spot under the pointer stays where it is, everything else makes room to both sides
    property real swell: Prefs.magnify && over.hovered && !away && !carrying && Theme.pace ? 1 : 0
    Behavior on swell { Glide { duration: Theme.ms(180) } }
    property real spot: 0
    Binding { target: dock; property: "spot"; value: over.point.position.x; when: Prefs.magnify && over.hovered; restoreMode: Binding.RestoreNone }
    readonly property real reach: 150      // how far the pointer is felt
    function near(x) { if (!swell) return 0; const u = Math.min(1, Math.abs(x - spot) / reach); return swell * (1 + Math.cos(Math.PI * u)) / 2 }
    function warp(x) { if (!swell) return x; const u = Math.max(-reach, Math.min(reach, x - spot)); return x + swell * .55 * (u + reach / Math.PI * Math.sin(Math.PI * u / reach)) / 2 }
    // every window shrinks to its icon: to the place it will have, also while the dock is away
    function homes() { for (let i = 0; i < icons.count; i++) { const b = icons.itemAt(i); if (b) for (const w of b.modelData.windows) Windows.home(w, b.nest) } }
    Item { id: nests; y: dock.above; x: (dock.width - dock.count * 60) / 2 }
    function entry(id) { return DesktopEntries.applications.values.find(a => a.id === id) ?? null }
    // the menu of a right click
    function menu(it) {
        const app = it.modelData, a = it.entry, w = app.windows, l = [], pinned = Pins.ids.includes(app.id)
        if (a) for (const x of a.actions.slice(0, 6)) l.push({ text: x.name, icon: "go-next-symbolic", run: () => Start.app(a, x) })
        if (l.length) l.push(null)
        if (a && !w.length) l.push({ text: T.tr("Start"), icon: "media-playback-start-symbolic", run: () => Start.app(a) })
        else if (a && app.id !== "avela-settings" && !a.actions.some(x => /new.?window/i.test(x.id))) l.push({ text: T.tr("New window"), icon: "window-new-symbolic", run: () => Start.app(a) })
        if (a || pinned) l.push({ text: pinned ? T.tr("Remove from dock") : T.tr("Keep in dock"), icon: pinned ? "window-unpin-symbolic" : "window-pin-symbolic", run: () => Pins.toggle(app.id) })
        if (w.length) l.push(null, { text: w.length > 1 ? T.tr("Close all windows") + " (" + w.length + ")" : T.tr("Close"), icon: "window-close-symbolic", run: () => w.forEach(x => Windows.close(x)) })
        below(it, l)
    }
    function below(it, l) { peek.hush(it); if (l.length) Ui.dock(l, it.mapToItem(null, it.width / 2, 0).x, screen) }
    function settings(page) { return () => Start.go([Prefs.folder + "/bin/avela", "settings", page]) }
    // one window: show or put away; more: the next one
    function hit(app) {
        const w = app.windows
        if (!w.length) { if (!app.starting) Start.app(entry(app.id)) }
        else { const i = w.findIndex(x => x.active); Windows.click(i < 0 ? w[0] : w[(i + 1) % w.length]) }
    }

    // Meta+1 to Meta+9, as in Plasma: the programs from the left
    Variants { model: dock.screen === Quickshell.screens[0] ? [1, 2, 3, 4, 5, 6, 7, 8, 9] : []
        Hotkey { required property int modelData; owner: "plasmashell"; name: "activate task manager entry " + modelData; text: name; keys: ["Meta+" + modelData]; onHit: if (dock.apps[modelData - 1]) dock.hit(dock.apps[modelData - 1]) } }

    Item {
        id: body; width: parent.width; height: 52
        y: dock.above + (dock.away ? 62 : 0)
        visible: y < dock.above + 61
        Behavior on y { NumberAnimation { duration: Theme.ms(dock.away ? 320 : 240); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.glide } }
        Surface {
            id: face; x: dock.warp(dock.start - 10); width: dock.warp(dock.end + 10) - x; height: 52; rim.room: 8
            behind: Behind.at(dock.screen, dock.start - 10, dock.screen.height - 60, dock.end - dock.start + 20, 52)
            Behavior on color { Tint {} }
        }
        component Spot: DockButton {
            property int place      // counted from the left
            property real rest: place * 60
            Behavior on rest { enabled: dock.settled; Glide {} }
            x: dock.warp(dock.start + rest); width: dock.warp(dock.start + rest + 60) - x
            big: Prefs.magnify; near: dock.near(dock.start + rest + 30)
        }
        Spot {
            icon: "avela-start-dock"; name: T.tr("Start menu"); onHit: Ui.toggle("launchpad", dock.screen)
            onMenu: dock.below(this, [{ text: T.tr("Settings"), icon: "configure-symbolic", run: dock.settings("look") }, { text: T.tr("Programs"), icon: "view-grid-symbolic", run: dock.settings("software") }, { text: T.tr("What is wrong?"), icon: "help-about-symbolic", run: dock.settings("doctor") },
                null, { text: T.tr("Lock"), icon: "system-lock-screen-symbolic", run: () => Ui.lock() }])
        }
        Repeater {
            id: icons; model: ScriptModel { values: dock.shown; objectProp: "id" }
            Spot {
                id: it; required property var modelData
                required property int index
                readonly property var entry: dock.entry(modelData.id)
                name: entry?.name || modelData.windows[0]?.title || modelData.id; tip: modelData.windows.length && Prefs.previews ? "" : name
                place: 1 + (dock.carrying ? Math.max(0, dock.order.indexOf(modelData.id)) : dock.shown.slice(0, index).filter(a => !a.gone).length)
                movable: !modelData.gone; carried: dock.carrying === modelData.id; z: carried || back.running ? 1 : 0
                property real slip: 0      // let go: from the hand to its place
                NumberAnimation { id: back; target: it; property: "slip"; to: 0; duration: Theme.ms(200); easing.type: Easing.OutCubic }
                x: (carried ? dock.hand : dock.warp(dock.start + rest)) + slip
                onLift: { back.stop(); slip = 0; dock.lift(this) }
                onCarry: x => dock.carry(mapToItem(body, x, 0).x - from)
                onDrop: here => { const at = x; dock.drop(here); slip = at - dock.warp(dock.start + rest); back.restart() }
                gone: modelData.gone; fresh: dock.settled; starting: modelData.starting && !modelData.windows.length
                icon: entry?.icon || Windows.icon(modelData.id); open: modelData.windows.length > 0; count: modelData.windows.length; active: modelData.windows.some(w => w.active); waits: Unread.inApp(modelData.id)
                readonly property string where: place + " " + dock.count + " " + dock.width + modelData.windows.map(w => w.id)
                readonly property Item nest: Item { parent: nests; x: it.place * 60; width: 60; height: 52 }
                onWhereChanged: Qt.callLater(dock.homes)
                onContainsMouseChanged: peek.over(this, modelData.id, containsMouse)
                onPressed: peek.hush(this)
                onHit: dock.hit(modelData)
                onMiddle: if (!modelData.starting) Start.app(entry)
                onMenu: dock.menu(this)
            }
        }
        Spot {
            place: dock.count - 1
            icon: trash.full ? "avela-trash-full" : "avela-trash"; name: T.tr("Trash"); onHit: Start.go(["dolphin", "--new-window", "trash:/"])
            onMenu: dock.below(this, [{ text: T.tr("Open the trash"), icon: "document-open-symbolic", run: hit }, ...(trash.full ? [{ text: T.tr("Empty the trash"), icon: "edit-delete-symbolic", sure: true, run: () => { Quickshell.execDetached(["ktrash6", "--empty"]) } }] : [])])
            // the folder tells by itself when something comes or goes; it has to be there for that, also after somebody took all of it away
            FolderListModel { id: trash; property bool right: false; property int had: 0; readonly property bool full: right && count > 0; folder: Picture.link(Prefs.folder + "/bin"); showDirs: true; showHidden: true; showOnlyReadable: false; sortField: FolderListModel.Unsorted; onCountChanged: { const gone = right && had > 0 && !count; had = count; if (gone) there.running = true } }      // an empty folder says so each time it is read, that alone is no reason to look      // "right": of a folder that is missing it would show another one
            Timer { interval: 60000; running: true; repeat: true; onTriggered: if (!trash.full) there.running = true }      // an empty one that was taken away says nothing
            Process { id: there; readonly property string at: (Quickshell.env("XDG_DATA_HOME") || Theme.home + "/.local/share") + "/Trash"; running: true; command: ["mkdir", "-p", "-m", "700", at, at + "/files", at + "/info"]; onExited: code => { if (code || trash.right && trash.count) return; trash.folder = Picture.link(at + "/files") + (String(trash.folder).endsWith("/") ? "" : "/"); trash.right = true } }      // the same folder in other words, or it would not look again
        }
    }
}
