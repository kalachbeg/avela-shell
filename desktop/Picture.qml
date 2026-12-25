pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The wallpaper, for the desktop and the lock screen: the chosen file, else the one you had before, else Avela's own.
Singleton {
    id: root
    property string found: ""
    readonly property string own: link(Prefs.folder + "/assets/wallpapers/avela-night-forest.jpg")
    function link(file) { return "file://" + file.split("/").map(encodeURIComponent).join("/") }      // names may hold # or %
    readonly property url source: Prefs.wallpaper ? link(Prefs.wallpaper) : found ? link(found) : own
    readonly property string file: decodeURIComponent(source.toString().replace("file://", ""))
    function title(f) { const p = f.split("/"), i = p.indexOf("contents"), n = i > 0 ? p[i - 1] : p[p.length - 1].replace(/\.\w+$/, ""); return /^avela-/.test(n) ? n.charAt(6).toUpperCase() + n.slice(7).replace(/-/g, " ") : n }
    Process { running: true; command: [Colours.engine, "wallpaper"]; stdout: StdioCollector { onStreamFinished: root.found = text.trim() } }
}
