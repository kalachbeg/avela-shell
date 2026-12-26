pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Pinned programs, shared by the dock and the start menu.
Singleton {
    readonly property var ids: store.pins
    readonly property var order: store.order      // of everything in the dock, as it was put with the pointer; open programs that are not pinned have their place too
    function sorted(l) { const at = id => { const i = order.indexOf(id); return i < 0 ? 9999 : i }; return order.length ? l.slice().sort((a, b) => at(a) - at(b)) : l }
    function arrange(l) { store.order = [...l, ...ids.filter(id => !l.includes(id))]; store.pins = sorted(ids); file.writeAdapter() }
    function toggle(id) { store.pins = ids.includes(id) ? ids.filter(x => x !== id) : [...ids, id]; file.writeAdapter() }
    FileView {
        id: file
        path: Quickshell.env("HOME") + "/.config/avela-pins.json"
        watchChanges: true; printErrors: false
        onFileChanged: reload()
        JsonAdapter { id: store; property var pins: ["org.kde.dolphin", "org.kde.konsole", "firefox", "org.kde.discover", "avela-settings"]; property var order: [] }
    }
}
