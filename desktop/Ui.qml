pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// What is open right now. One popup at a time.
Singleton {
    id: root
    property string popup: ""
    property var screen: null
    property var from: [0, 0]      // both ends of the button in the bar that the panel hangs from
    property bool bare: false      // no bar to be seen: it hangs from the edge of the screen
    property var hung: null        // the panel that hangs there, see Pop.qml
    property var bars: ({})        // the bar of each screen
    function hang(name, item) {
        const s = screen ?? Quickshell.screens[0], bar = bars[s?.name]
        bare = !bar || !item && bar.away || Windows.list.some(w => w.full && !w.minimized && w.here && Windows.on(w.area) === s)
        from = bar?.span(item ?? bar.spot(name)) ?? [(s?.width ?? 0) / 2 - 60, (s?.width ?? 0) / 2 + 60]
    }
    property real padX: 0      // the middle of the start icon in the dock: the launchpad grows from there
    property bool locked: false      // KDE tells, see Lock.qml
    property bool drawn: false      // a bar has been on the screen; without a screen there is nothing to wait for
    signal lockAsked()
    function lock() { popup = ""; lockAsked() }
    // panels that are built when they are opened for the first time, and stay from then on: most of them are not opened in every session
    property var used: []
    function need(name) { if (!used.includes(name)) used = [...used, name] }
    function toggle(name, on, item) { if (locked) return; if (popup === name) popup = ""; else { need(name); screen = on; hang(name, item); popup = name } }
    property var tray: null      // the tray item whose menu is open, and the middle of its icon on the screen
    property real trayX: 0
    function menu(item, x, on) { popup = ""; tray = item; trayX = x; screen = on; bare = false; from = [x - 16, x + 16]; popup = "tray" }
    property var dockMenu: []    // what a right click in the dock offers, and the middle of the icon
    property real dockX: 0
    function dock(entries, x, on) { popup = ""; dockMenu = entries; dockX = x; screen = on; popup = "dock" }
    function close() { popup = "" }
    // for shortcuts: quickshell ipc -p <folder> call ui toggle launchpad
    IpcHandler { target: "ui"; function toggle(name: string): void { root.toggle(name, null) } function current(): string { return root.locked ? "locked" : root.popup } function shown(): bool { return root.drawn || !Quickshell.screens.length } function lock(): void { root.lock() } function arrange(): void { if (!root.locked) { root.close(); Widgets.arrange() } } function raise(app: string): void { const w = Windows.list.find(w => w.appId === app); if (w && !w.active) Windows.show(w) } function wallpaper(file: string): void { Prefs.set("wallpaper", file) } }
}
