import QtQuick
import Quickshell.Io

// What one of our small readers says, for a widget. It is asked when somebody sees the widget and the last answer is older than "every" minutes, or when one of the files in "watch" changed; never while nobody sees it.
QtObject {
    id: r
    property bool seen: false
    property var command: []         // without the folder of Avela; empty: nothing is asked
    property var watch: []
    property int every: 240
    property var got: null
    readonly property string key: JSON.stringify(command)
    property bool old: false         // a file changed since
    readonly property date now: Widgets.now
    onKeyChanged: { const k = Kept.said[key]; got = k?.got ?? null; old = false; look() }
    onSeenChanged: look()
    onNowChanged: look()
    Component.onCompleted: { if (!got) got = Kept.said[key]?.got ?? null; look() }
    function again() { old = true; look() }
    function look() {
        if (!seen || !command.length || run.running) return
        const t = Date.now(), k = Kept.said[key]; if (k && !old && t - k.t < every * 60000 && t >= k.t) { if (got !== k.got) got = k.got; return }
        old = false; Kept.said[key] = { t: t, got: k?.got ?? got }; run.asked = key; run.exec(["python3", "-I", Prefs.folder + "/session/" + command[0], ...command.slice(1)])
    }
    property Process process: Process {
        id: run; property string asked
        stdout: StdioCollector { onStreamFinished: { try { const g = JSON.parse(text); if (Kept.said[run.asked]) Kept.said[run.asked].got = g; if (run.asked === r.key) r.got = g } catch (e) { console.warn("reads:", r.command[0], e) } } }
        onExited: Qt.callLater(r.look)
    }
    // a file is only watched, not read; what git writes comes in a burst
    property Instantiator files: Instantiator { model: r.seen ? r.watch : []; FileView { required property string modelData; path: modelData; preload: false; watchChanges: true; printErrors: false; onFileChanged: soon.restart() } }
    property Timer soon: Timer { id: soon; interval: 1500; onTriggered: r.again() }
}
