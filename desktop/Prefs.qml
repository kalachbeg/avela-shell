pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// What the user chose. Kept in ~/.config/avela-shell.json.
Singleton {
    readonly property string folder: Quickshell.env("AVELA_DIR") || Quickshell.env("HOME") + "/.local/share/avela"
    readonly property bool inWindow: Quickshell.env("AVELA_WINDOW") === "1"      // tried out inside another desktop
    property alias bar: store.bar
    property alias dock: store.dock
    property alias weather: store.weather
    property alias night: store.night
    property alias warmth: store.warmth
    property alias quiet: store.quiet
    property alias lockAfter: store.lockAfter
    property alias darkAfter: store.darkAfter
    property alias sleepAfter: store.sleepAfter
    property alias wallpaper: store.wallpaper
    property alias welcomed: store.welcomed
    property bool ready: false      // the file was read, or there is none yet
    function set(key, value) { store[key] = value; file.writeAdapter() }
    onNightChanged: showNight()
    onWarmthChanged: if (night) showNight()
    function showNight() { Windows.filter(night ? folder + "/desktop/" + ({ light: "night-light", strong: "night-strong" }[warmth] ?? "night") + ".frag" : "") }
    FileView {
        id: file
        path: Quickshell.env("HOME") + "/.config/avela-shell.json"
        watchChanges: true; printErrors: false
        onFileChanged: reload()
        onLoaded: { ready = true; if (store.night) showNight() }
        onLoadFailed: ready = true
        JsonAdapter {
            id: store
            property string bar: "full"          // full, hidden
            property string dock: "away"         // always, away (while a window fills the screen), hidden
            property string weather: "off"       // off, snow, rain
            property bool night: false
            property string warmth: "medium"     // of the night light: light, medium, strong
            property bool quiet: false           // do not disturb
            property int lockAfter: 10           // minutes without a key or the mouse; 0: never
            property int darkAfter: 15           // the screen goes off
            property int sleepAfter: 0           // the computer goes to sleep
            property bool welcomed: false        // the welcome was shown
            property string wallpaper: ""        // a picture file; empty: the one from before
        }
    }
}
