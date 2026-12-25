pragma Singleton
import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import Quickshell.Services.UPower
import Quickshell.Wayland
import "I18n.js" as T

// How the mascot feels. Whoever draws her counts in "eyes"; without anybody looking nothing is watched.
// A picture of a mood only has to be put in assets/mascot: asleep.png, happy.png, rain.png, snow.png, low.png. Until then she is the calm one with something drawn around her.
Singleton {
    id: root
    property int eyes: 0
    readonly property bool watched: eyes > 0
    property alias lively: store.lively      // reacts to more than work and heat
    property alias dock: store.dock          // the small avocado on the dock
    function set(key, value) { store[key] = value; file.writeAdapter() }

    // ---- what she notices
    property int hour: Moment.date().getHours()
    SystemClock { enabled: root.watched; precision: SystemClock.Minutes; onDateChanged: root.look() }
    onWatchedChanged: look()
    Connections { target: Moment; function onMoved() { root.look() } }
    property real time: 0
    function look() { time = Moment.now(); hour = Moment.date().getHours() }
    readonly property bool night: hour >= 22 || hour < 6
    readonly property bool music: watched && Mpris.players.values.some(p => p.isPlaying)
    readonly property var battery: UPower.displayDevice?.isLaptopBattery ? UPower.displayDevice : null
    readonly property bool low: !!battery && battery.state === UPowerDeviceState.Discharging && battery.percentage <= .15
    readonly property bool idle: rest.isIdle
    IdleMonitor { id: rest; enabled: root.watched && root.lively; timeout: Number(Quickshell.env("AVELA_IDLE")) || 180 }
    // the town's weather while it is fresh, else what falls on the desktop
    readonly property int sky: Forecast.town && Forecast.st.now && Math.abs(time / 1000 - Forecast.st.read) < 7200 ? Forecast.st.now.code : -1
    readonly property bool snow: sky < 0 ? Prefs.weather === "snow" : sky >= 71 && sky <= 77 || sky === 85 || sky === 86
    readonly property bool rain: sky < 0 ? Prefs.weather === "rain" : sky >= 51 && !snow

    readonly property string mood: !lively ? "calm" : low ? "low" : idle ? "asleep" : music ? "happy" : rain ? "rain" : snow ? "snow" : hour >= 23 || hour < 6 ? "asleep" : "calm"
    // work and heat come from the system panel and go first
    function under(load) { return load === "hot" || load === "busy" ? load : mood }
    function words(m) { return T.tr({ hot: "It is getting hot", busy: "Working hard", low: "The battery is nearly empty", asleep: night ? "It is late, sleep well soon" : "A little nap", happy: "What a nice song", rain: "It is raining", snow: "It is snowing" }[m] ?? "All is calm") }

    // ---- the pictures there are
    FolderListModel { id: folder; folder: "file://" + Prefs.folder + "/assets/mascot"; nameFilters: ["*.png"]; showDirs: false }
    readonly property var files: { const l = []; for (let i = 0; i < folder.count; i++) l.push(folder.get(i, "fileName")); return l }
    function has(name) { return files.includes(name + ".png") }
    function picture(m) { return m === "calm" || has(m) ? m : "calm" }
    function link(name) { return "file://" + Prefs.folder + "/assets/mascot/" + name }

    // ---- no movement: animations are off, or a game needs the computer
    readonly property bool still: Game.on || reduced
    readonly property bool reduced: /\[KDE\][^\[]*?\nAnimationDurationFactor=0(\.0*)?\s*(\n|$)/.test(globals.text())
    FileView { id: globals; path: Quickshell.env("HOME") + "/.config/kdeglobals"; watchChanges: true; printErrors: false; onFileChanged: reload() }
    FileView {
        id: file; path: Quickshell.env("HOME") + "/.config/avela/mascot.json"; watchChanges: true; printErrors: false; onFileChanged: reload()
        JsonAdapter { id: store; property bool lively: true; property bool dock: false }
    }
}
