pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import Quickshell.Wayland

// Moving wallpapers: the wishes in ~/.config/avela/live.json, and when everything has to stand still.
// A video leaves its first picture as the ordinary wallpaper ("still"), so colours, lock screen and login need to know nothing about it. Another wallpaper ends it.
Singleton {
    id: root
    property alias moving: store.moving      // our own pictures come alive
    property alias video: store.video        // a file, played while "still" is the wallpaper
    property alias still: store.still
    function set(key, value) { store[key] = value; file.writeAdapter() }
    function play(video, still) { store.video = video; store.still = still; file.writeAdapter() }
    readonly property string helper: Prefs.folder + "/session/live.py"
    readonly property bool film: video !== "" && still !== "" && still === Picture.file
    // assets/scenes has one for each of our pictures; for a picture of your own it may lie in ~/.config/avela/scenes, under the picture's name
    readonly property string scene: { const m = moving && !film ? Picture.file.match(/\/([^\/]+)\.[a-z]+$/i) : null; return !m ? "" : (/^avela-[a-z-]+$/.test(m[1]) ? Prefs.folder + "/assets/scenes/" : Quickshell.env("HOME") + "/.config/avela/scenes/") + m[1] + ".json" }

    property bool paused: false      // for whoever needs the computer
    readonly property bool resting: paused || Mascot.still || Ui.locked || UPower.onBattery || away.isIdle
    IdleMonitor { id: away; enabled: root.film || root.scene !== "" || Prefs.weather !== "off"; timeout: Number(Quickshell.env("AVELA_AWAY")) || 300 }

    FileView {
        id: file; path: Quickshell.env("HOME") + "/.config/avela/live.json"; watchChanges: true; printErrors: false; onFileChanged: reload()
        JsonAdapter { id: store; property bool moving: false; property string video: ""; property string still: "" }
    }
}
