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

    // a video larger than the screens gets a copy in their size, which costs half as much; it is made once. Until it is there the video itself plays
    property bool player: false      // only the shell needs it, not the settings
    property string light: ""
    property bool known: false       // whether there is one
    readonly property string sizes: Quickshell.screens.map(s => Math.round(s.width * s.devicePixelRatio) + "x" + Math.round(s.height * s.devicePixelRatio)).sort().join(" ")
    readonly property bool asks: player && film && !/\.webp$/i.test(video) && sizes !== "" && !paused && !UPower.onBattery
    onVideoChanged: { light = ""; known = false; look() }
    onSizesChanged: look()
    onAsksChanged: look()
    function look() { maker.running = false; if (asks) Qt.callLater(() => { if (root.asks) maker.running = true }) }
    Process {
        id: maker; property string of
        command: ["python3", "-I", root.helper, "light", root.video, ...root.sizes.split(" ")]
        onStarted: of = root.video
        stdout: SplitParser { onRead: line => { let d; try { d = JSON.parse(line) } catch (e) { return } if (maker.of !== root.video) return; if (d.light || !d.later) root.light = d.light; root.known = true } }
        onExited: if (of === root.video) root.known = true
    }

    property bool paused: false      // for whoever needs the computer
    readonly property alias alone: away.isIdle
    readonly property bool resting: paused || Mascot.still || Ui.locked || UPower.onBattery || away.isIdle
    IdleMonitor { id: away; enabled: root.film || root.scene !== ""; timeout: Number(Quickshell.env("AVELA_AWAY")) || 300 }

    FileView {
        id: file; path: Quickshell.env("HOME") + "/.config/avela/live.json"; watchChanges: true; printErrors: false; onFileChanged: reload()
        JsonAdapter { id: store; property bool moving: false; property string video: ""; property string still: "" }
    }
}
