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
    property alias previews: store.previews
    property alias magnify: store.magnify
    property alias middle: store.middle
    property alias middleNot: store.middleNot
    property alias weather: store.weather
    property alias charge: store.charge
    property alias fall: store.fall
    readonly property bool night: Night.on
    readonly property string warmth: Night.warmth
    property alias quiet: store.quiet
    property alias icons: store.icons
    property alias wallpaper: store.wallpaper
    property alias me: store.me
    property alias welcomed: store.welcomed
    property alias language: store.language
    property alias mixer: store.mixer
    property alias surface: store.surface
    property alias pane: store.pane
    property alias clear: store.clear
    property alias grain: store.grain
    property alias updates: store.updates
    property alias tiles: store.tiles
    property alias commands: store.commands
    property alias face: store.face
    property alias gap: store.gap
    property bool ready: false      // the file was read, or there is none yet
    function set(key, value) { if (key === "night" || key === "warmth") Night.set(key, value); else { store[key] = value; file.writeAdapter() } }
    function setAll(values) { for (const k in values) store[k] = values[k]; file.writeAdapter() }      // several at once are one write: between two of them the file is read again
    // The language of the shell, at once and for everything that is on show. It counts as long as the system speaks the same as on the day it was chosen:
    // after a login in another language, or a choice in the settings of the account, that one leads again.
    readonly property string tongue: said(language)
    onTongueChanged: Qt.uiLanguage = tongue
    readonly property var voice: tongue ? { LANGUAGE: tongue } : ({})      // for our helpers that have words of their own
    function said(choice) { const [l, over] = choice.split(" "); return over === Qt.locale().name ? l : "" }
    function speak(l) { set("language", l === Qt.locale().name.slice(0, 2) ? "" : l + " " + Qt.locale().name) }
    FileView { id: early; path: file.path; blockLoading: true; printErrors: false }      // nothing starts in one language and goes on in another
    Component.onCompleted: { try { Qt.uiLanguage = said(JSON.parse(early.text()).language ?? "") } catch (e) {} early.path = "" }
    FileView {
        id: file
        path: Quickshell.env("HOME") + "/.config/avela-shell.json"
        watchChanges: true; printErrors: false
        onFileChanged: reload()
        onLoaded: ready = true
        onLoadFailed: ready = true
        JsonAdapter {
            id: store
            property string bar: "full"          // full, away, hidden
            property string dock: "away"         // always, away (while a window fills the screen), hidden
            property bool previews: true         // pictures of the windows above the dock
            property bool middle: false          // the held middle button scrolls
            property var middleNot: []           // programs that do it themselves, by the id of their window
            property bool magnify: false         // icons in the dock grow under the pointer
            property string face: ""         // letters of the clock in the bar, see ClockFace
            property string weather: "off"       // off, snow, rain
            property bool charge: true           // battery of mouse, keyboard ... in the bar
            property string fall: "normal"       // light, normal, heavy: how much of it
            property bool quiet: false           // do not disturb
            property bool icons: true            // files on the desktop
            property bool welcomed: false        // the welcome was shown
            property string language: ""         // "tr da_DK": Turkish, chosen while the system spoke Danish; empty: as the system
            property string updates: ""          // on: look for them by itself, off; empty: not asked yet
            property string me: ""               // when your name or picture last changed: time to look again
            property string wallpaper: ""        // a picture file; empty: the one from before
            property string surface: "glass"     // glass, clear, noisy, plain
            property string pane: "glass"        // the kind of glass there was before it was switched off
            property real clear: 1               // how much shows through, 0 to 1: a share of what text allows
            property real grain: .5              // of noisy glass, 0 to 1
            property int blur: 0                 // how soft it is behind glass, 1 to 15; 0: as it suits the kind of glass
            property string tiles: "off"         // off, halves, main: windows arrange themselves
            property bool commands: false        // the settings show how the same is done with a command
            property int gap: 10                 // between them, 0 to 40
            property bool mixer: false           // the sound of each program is unfolded in the control panel
        }
    }
}
