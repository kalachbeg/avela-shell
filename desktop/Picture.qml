pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The wallpaper, for the desktop and the lock screen: the chosen file, else the one you had before, else Avela's own.
Singleton {
    id: root
    property string found: ""
    readonly property string own: "file://" + Quickshell.env("HOME") + "/.local/share/wallpapers/avela-night-forest.jpg"
    function link(file) { return "file://" + file.split("/").map(encodeURIComponent).join("/") }      // names may hold # or %
    readonly property url source: Prefs.wallpaper ? link(Prefs.wallpaper) : found ? link(found) : own
    Process { running: true; command: [Colours.engine, "wallpaper"]; stdout: StdioCollector { onStreamFinished: root.found = text.trim() } }
}
