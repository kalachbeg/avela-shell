pragma Singleton
import QtQuick
import Quickshell
import org.kde.taskmanager as Kde

// The only file that talks to the window manager: KWin, through the same library as Plasma's task bar.
// KWin 6.8 shows its windows to every normal program; older ones ask for a .desktop file with X-KDE-Wayland-Interfaces, without it the list stays empty.
Singleton {
    id: root
    // ---- virtual desktops: [{ id, name }]
    readonly property var desktops: vd.desktopIds.map((id, i) => ({ id: id, name: vd.desktopNames[i] ?? "" }))
    readonly property var desktop: desktops.find(d => d.id === vd.currentDesktop) ?? null
    Kde.VirtualDesktopInfo { id: vd }
    function goTo(d) { Quickshell.execDetached(["busctl", "--user", "set-property", "org.kde.KWin", "/VirtualDesktopManager", "org.kde.KWin.VirtualDesktopManager", "current", "s", d.id]) }
    function step(d) { const n = desktops.length, i = desktops.findIndex(x => x.id === vd.currentDesktop) + d; if (n > 1 && (vd.navigationWrappingAround || i >= 0 && i < n)) goTo(desktops[(i + n) % n]) }

    // ---- windows, in the order they were opened: [{ id, appId, title, active, minimized, filled (maximised or full screen), full (full screen only), pid, here (on the desktop you see), area (its screen), secret (wants to be in no picture) }]
    property var cells: []
    readonly property var list: cells.filter(c => c.real).map(c => c.it)
    readonly property var active: list.find(w => w.active) ?? null
    // the program of a window. Steam calls every game's window steam_app_NUMBER, its entry in the menu only has the icon steam_icon_NUMBER
    function entry(appId) { const n = /^steam_app_(\d+)$/.exec(appId)?.[1]; return n && DesktopEntries.applications.values.find(a => a.icon === "steam_icon_" + n) || DesktopEntries.heuristicLookup(appId) }
    function icon(id) { return id.replace(/^steam_app_(?=\d+$)/, "steam_icon_") }      // for one without an entry
    readonly property string activeName: active ? entry(active.appId)?.name || active.title : ""
    // the screen you work on: where the last key was pressed, else the one with the active window
    property string output: ""
    readonly property var screen: Quickshell.screens.find(s => s.name === output) ?? on(active?.area) ?? null
    function on(r) { return r ? Quickshell.screens.find(s => s.x === r.x && s.y === r.y) : undefined }
    // a window fills this screen, on the desktop you see; the frame for taking a picture of the screen is not one
    function filled(screen) { return list.some(w => w.filled && !/spectacle$/i.test(w.appId) && !w.minimized && w.here && on(w.area) === screen) }
    function covered(screen) { return list.some(w => w.full && !/spectacle$/i.test(w.appId) && !w.minimized && w.here && on(w.area) === screen) }

    // whether windows leave next to nothing of the wallpaper, one alone or several side by side; the strips of the bar and the dock and the gaps between windows do not count
    function hidden(screen) {
        if (filled(screen)) return true
        const l = screen.x, r = l + screen.width, t = screen.y + 60, b = screen.y + screen.height - 70, all = (r - l) * (b - t)
        const p = cells.map(c => c.place).filter(p => p.width > 0).map(p => [Math.max(l, p.x), Math.max(t, p.y), Math.min(r, p.x + p.width), Math.min(b, p.y + p.height)]).filter(p => p[2] > p[0] && p[3] > p[1])
        if (p.reduce((n, q) => n + (q[2] - q[0]) * (q[3] - q[1]), 0) < all * .92) return false
        const ys = [...new Set(p.map(q => q[1]).concat(p.map(q => q[3])))].sort((a, b) => a - b)
        let sum = 0
        for (let i = 1; i < ys.length; i++) {      // row by row; what lies on top of another one counts once
            let end = l, wide = 0
            for (const q of p.filter(q => q[1] < ys[i] && q[3] > ys[i - 1]).sort((a, b) => a[0] - b[0])) if (q[2] > end) { wide += q[2] - Math.max(end, q[0]); end = q[2] }
            sum += wide * (ys[i] - ys[i - 1])
        }
        return sum >= all * .92
    }

    // the windows you can see in this part of a screen
    function below(screen, x, y, w, h) { const l = screen.x + x, t = screen.y + y; return cells.filter(c => c.place.width > 0 && c.place.x < l + w && c.place.x + c.place.width > l && c.place.y < t + h && c.place.y + c.place.height > t) }

    Kde.ActivityInfo { id: act }
    Kde.TasksModel {
        id: tasks
        groupMode: Kde.TasksModel.GroupDisabled; sortMode: Kde.TasksModel.SortDisabled
        activity: act.currentActivity; filterByActivity: true
    }
    Instantiator {
        model: tasks
        delegate: QtObject {
            required property int index
            required property var model
            readonly property bool real: model.IsWindow === true && !model.SkipTaskbar
            readonly property string id: String(model.WinIdList?.[0] ?? "")
            readonly property bool here: model.IsOnAllVirtualDesktops === true || (model.VirtualDesktops ?? []).includes(vd.currentDesktop)
            readonly property rect place: model.IsWindow === true && here && model.IsMinimized !== true ? model.Geometry : Qt.rect(0, 0, 0, 0)      // a property of its own: it changes all the time while a window is moved
            readonly property bool calls: model.IsDemandingAttention === true
            // some programs only remember how large they were: one that opens over all the room there was gets the rest, too
            readonly property bool huge: real && here && Prefs.tiles === "off" && !it.filled && model.IsMaximizable === true && it.area?.width > 0 && place.width >= it.area.width - 4 && place.height >= it.area.height - 116
            property Timer fresh: Timer { running: true; interval: 700 }
            onHugeChanged: if (huge && fresh.running) Qt.callLater(root.fillUp, id)
            onCallsChanged: if (calls) Qt.callLater(root.answer, it)
            readonly property var it: ({ id: id, appId: String(model.AppId ?? "").replace(/\.desktop$/, ""), title: model.display ?? "", active: model.IsActive === true, minimized: model.IsMinimized === true,
                filled: model.IsMaximized === true || model.IsFullScreen === true, full: model.IsFullScreen === true, pid: Number(model.AppPid ?? 0), here: here, area: model.ScreenGeometry, secret: model.IsExcludedFromCapture === true })
        }
        onObjectAdded: (i, o) => { const c = root.cells.slice(); c.splice(i, 0, o); root.cells = c }
        onObjectRemoved: (i, o) => root.cells = root.cells.filter(c => c !== o)
    }
    function at(w) { const c = cells.find(c => c.id === w.id); return tasks.makeModelIndex(c ? c.index : -1) }

    // a click: show the window, or put it away when it is already in front
    function click(w) { if (w.active) tasks.requestToggleMinimized(at(w)); else show(w) }
    function show(w) { tasks.requestActivate(at(w)) }
    function fillUp(id) { const c = cells.find(c => c.id === id); if (c?.huge) tasks.requestToggleMaximized(at(c.it)) }
    function close(w) { tasks.requestClose(at(w)) }
    // where its icon is, so that it shrinks to there; "item" is any item in the window with the icon. KDE asks the item itself for its place
    function home(w, item) { const p = item.mapToItem(null, 0, 0); tasks.requestPublishDelegateGeometry(at(w), Qt.rect(p.x, p.y, item.width, item.height), item) }

    // ---- programs that were started and have no window yet, by their id; whoever starts one says so. At most eight seconds
    property var starting: []
    property var begun: ({})
    // a program that runs already gets no new window when it is started again: it asks for attention with the one it has, behind the others. You wanted to see it, so it comes to the front
    function answer(w) {
        const id = entry(w.appId)?.id ?? w.appId
        if (!(Date.now() - begun[id] < 15000)) return
        delete begun[id]; starting = starting.filter(x => x !== id); show(w)
    }
    function starts(id) { begun[id] = Date.now(); starting = [...starting.filter(x => x !== id), id] }
    onListChanged: if (starting.length) settle()
    function settle() {
        const ids = new Set(list.map(w => entry(w.appId)?.id ?? w.appId)), left = starting.filter(id => !ids.has(id) && Date.now() - begun[id] < 8000)
        if (left.length !== starting.length) starting = left
    }
    Timer { interval: 1000; repeat: true; running: root.starting.length > 0; onTriggered: root.settle() }

    // logging out the KDE way: programs may save first. how: logout, logoutAndReboot, logoutAndShutdown
    // tried out in a window: only the window closes, the computer goes on
    function leave(how) { if (Prefs.inWindow) { if (!how || how === "logout") Qt.quit(); return } Quickshell.execDetached(["busctl", "--user", "call", "org.kde.Shutdown", "/Shutdown", "org.kde.Shutdown", how || "logout"]) }
}
