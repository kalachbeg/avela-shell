pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Pinned programs, shared by the dock and the start menu.
Singleton {
    readonly property var ids: store.pins
    function toggle(id) { store.pins = ids.includes(id) ? ids.filter(x => x !== id) : [...ids, id]; file.writeAdapter() }
    FileView {
        id: file
        path: Quickshell.env("HOME") + "/.config/avela-pins.json"
        watchChanges: true; printErrors: false
        onFileChanged: reload()
        JsonAdapter { id: store; property var pins: ["org.kde.dolphin", "org.kde.konsole", "firefox", "org.kde.discover", "avela-settings"] }
    }
}
