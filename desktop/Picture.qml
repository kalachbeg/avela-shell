pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The wallpaper, for the desktop and the lock screen: the chosen file, else the one you had before, else Avela's own.
Singleton {
    id: root
    property string found: ""
    readonly property string own: "file://" + Quickshell.env("HOME") + "/.local/share/wallpapers/avela-dark.png"
    readonly property url source: Prefs.wallpaper ? "file://" + Prefs.wallpaper : found ? "file://" + found : own
    Process { running: true; command: [Colours.engine, "wallpaper"]; stdout: StdioCollector { onStreamFinished: root.found = text.trim() } }
}
