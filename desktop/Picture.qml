pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "I18n.js" as T

// The wallpaper, for the desktop and the lock screen: the chosen file, else the one you had before, else Avela's own.
Singleton {
    id: root
    property string found: ""
    readonly property string own: link(Prefs.folder + "/assets/wallpapers/avela-night-forest.jpg")
    function link(file) { return "file://" + file.split("/").map(encodeURIComponent).join("/") }      // names may hold # or %
    readonly property url source: Prefs.wallpaper ? link(Prefs.wallpaper) : found ? link(found) : own
    readonly property string file: decodeURIComponent(source.toString().replace("file://", ""))
    function title(f) { const p = f.split("/"), i = p.indexOf("contents"), n = i > 0 ? p[i - 1] : p[p.length - 1].replace(/\.\w+$/, ""); return /^avela-/.test(n) ? named(n) : n }
    function named(n) { return T.tr(({ "avela-dark": "Dark picture", "avela-light": "Light picture" })[n] ?? n.charAt(6).toUpperCase() + n.slice(7).replace(/-/g, " ")) }      // one of ours
    Process { running: true; command: [Colours.engine, "wallpaper"]; stdout: StdioCollector { onStreamFinished: root.found = text.trim() } }
}
