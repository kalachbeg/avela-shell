pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// What is open right now. One popup at a time.
Singleton {
    id: root
    property string popup: ""
    property var screen: null
    property real fromX: -1    // the middle of the button that was pressed, on its screen; -1: a key opened it
    property real padX: 0      // the middle of the start icon in the dock: the launchpad grows from there
    property bool locked: false      // KDE tells, see Lock.qml
    property bool drawn: false      // a bar has been on the screen; without a screen there is nothing to wait for
    signal lockAsked()
    function lock() { popup = ""; lockAsked() }
    function toggle(name, on, x) { if (locked) return; if (popup === name) popup = ""; else { screen = on; fromX = x ?? -1; popup = name } }
    property var tray: null      // the tray item whose menu is open, and the middle of its icon on the screen
    property real trayX: 0
    function menu(item, x, on) { popup = ""; tray = item; trayX = x; screen = on; popup = "tray" }
    function close() { popup = "" }
    // for shortcuts: quickshell ipc -p <folder> call ui toggle launchpad
    IpcHandler { target: "ui"; function toggle(name: string): void { root.toggle(name, null) } function current(): string { return root.locked ? "locked" : root.popup } function shown(): bool { return root.drawn || !Quickshell.screens.length } function lock(): void { root.lock() } function raise(app: string): void { const w = Windows.list.find(w => w.appId === app); if (w && !w.active) Windows.show(w) } function wallpaper(file: string): void { Prefs.set("wallpaper", file) } }
}
