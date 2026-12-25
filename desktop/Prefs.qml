pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// What the user chose. Kept in ~/.config/avela-shell.json.
Singleton {
    readonly property string folder: Quickshell.env("AVELA_DIR") || Quickshell.env("HOME") + "/.local/share/avela"
    readonly property bool inWindow: Quickshell.env("AVELA_WINDOW") === "1"      // tried out inside another desktop
    property alias bar: store.bar
    property alias weather: store.weather
    property alias night: store.night
    property alias quiet: store.quiet
    property alias wallpaper: store.wallpaper
    function set(key, value) { store[key] = value; file.writeAdapter() }
    onNightChanged: showNight()
    function showNight() { Windows.filter(night ? folder + "/desktop/night.frag" : "") }
    FileView {
        id: file
        path: Quickshell.env("HOME") + "/.config/avela-shell.json"
        watchChanges: true; printErrors: false
        onFileChanged: reload()
        onLoaded: if (store.night) showNight()
        JsonAdapter {
            id: store
            property string bar: "full"          // full, hidden
            property string weather: "off"       // off, snow, rain
            property bool night: false
            property bool quiet: false           // do not disturb
            property string wallpaper: ""        // a picture file; empty: the one from before
        }
    }
}
