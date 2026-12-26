pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "I18n.js" as T

// Time to work in peace. The end is kept as a time of day in ~/.config/avela/focus.json, so a new start of the shell or a sleeping computer changes nothing.
Singleton {
    id: root
    property bool keeper: false      // true in the shell, which ends the parts; the settings only look
    property alias length: store.length
    property alias own: store.own
    property alias rest: store.rest
    property alias sound: store.sound
    readonly property string part: store.part      // "", work, rest
    readonly property bool on: part !== ""
    readonly property bool quiet: part === "work"      // messages wait
    readonly property int pause: store.length >= 45 ? 10 : 5
    property real now: Moment.now()
    readonly property int left: on ? Math.max(0, Math.ceil((store.until - now) / 1000)) : 0
    readonly property real done: on ? Math.max(0, Math.min(1, (now - store.from) / Math.max(1, store.until - store.from))) : 0
    readonly property int minutesLeft: Math.ceil(left / 60)
    readonly property string clock: Math.floor(left / 60) + ":" + String(left % 60).padStart(2, "0")
    // today, kept on this computer only
    readonly property bool counted: { now; return store.day === Moment.day() }
    readonly property int minutes: counted ? store.minutes : 0
    readonly property int rounds: counted ? store.rounds : 0
    property bool asked: false      // the lengths are on show in the control panel
    property int near: 0            // so many show the seconds

    function set(key, value) { store[key] = value; file.writeAdapter() }
    function start(minutes) {
        if (quiet) credit(false)
        const t = Moment.now(); store.length = minutes; store.from = t; store.until = t + minutes * 60000; store.seen = t; store.away = 0; store.part = "work"; now = t; saved = t; asked = false; file.writeAdapter()
    }
    function stop() { if (!on) return; if (quiet) credit(false); store.part = ""; file.writeAdapter() }
    function clear() { store.minutes = 0; store.rounds = 0; store.day = ""; file.writeAdapter() }

    // only the time that was really spent, not the time asleep
    function credit(whole) {
        const spent = Math.round((Math.min(Moment.now(), store.until) - store.from - store.away) / 60000)
        if (store.day !== Moment.day()) { store.day = Moment.day(); store.minutes = 0; store.rounds = 0 }
        if (spent > 0) store.minutes += spent
        if (whole) store.rounds++
    }
    function look() {
        now = Moment.now(); if (!keeper || !file.ready || !on) return
        if (now < store.from) { store.until = now + store.until - store.from; store.from = now; store.seen = now }      // the clock was set back
        const gap = Math.min(now, store.until) - store.seen, over = now - store.until, late = over > 90000
        if (gap > 90000) store.away += gap
        store.seen = Math.max(store.seen, now)
        if (over < 0) { if (gap > 90000 || Math.abs(now - saved) > 45000) { saved = now; file.writeAdapter() } return }
        if (quiet) {
            credit(!late)
            if (store.rest && !late) { store.from = store.until; store.until += pause * 60000; store.away = 0; store.part = "rest"; say(T.tr("Time for a break"), T.tr("Look into the distance for a moment, stretch, drink some water."), false) }
            else { store.part = ""; say(T.tr("Your focus time is over"), late ? "" : T.tr("Well done. The avocado is ripe."), !late) }
        } else { store.part = ""; if (!late) say(T.tr("The break is over"), T.tr("Go on whenever you like."), true) }
        saved = now; file.writeAdapter()
    }
    property real saved: 0
    Timer { running: root.on && root.keeper; repeat: true; triggeredOnStart: true; interval: root.near > 0 ? 1000 : Math.max(500, Math.min(10000, root.left * 1000)); onTriggered: root.look() }
    onNearChanged: if (near) look()
    Connections { target: Moment; function onMoved() { root.look() } }

    function say(title, text, more) {
        note.running = false
        note.exec(["notify-send", "-a", T.tr("Focus"), "-i", Prefs.folder + "/assets/focus.svg", "-t", "12000", ...(more ? ["-A", "again=" + T.tr("Once more")] : []), "--", title, text])
        if (store.sound) Quickshell.execDetached(["sh", "-c", 'for f; do [ -f "$f" ] && exec pw-play --volume=0.6 "$f"; done', "sh", "/usr/share/sounds/ocean/stereo/completion-success.oga", "/usr/share/sounds/freedesktop/stereo/complete.oga"])
    }
    Process { id: note; stdout: StdioCollector { onStreamFinished: if (text.trim() === "again" && !root.on) root.start(store.length) } }

    FileView {
        id: file; property bool ready: false
        path: Quickshell.env("HOME") + "/.config/avela/focus.json"; watchChanges: true; printErrors: false
        onFileChanged: reload()
        onLoaded: { ready = true; root.look() }
        onLoadFailed: ready = true
        JsonAdapter {
            id: store
            property int length: 25
            property int own: 40
            property bool rest: true
            property bool sound: false
            property string part: ""
            property real from: 0
            property real until: 0
            property real seen: 0      // the last time the computer was awake
            property real away: 0      // asleep since the start
            property string day: ""
            property int minutes: 0
            property int rounds: 0
        }
    }
}
