pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// What was copied in this session. session/clip.py keeps it, passwords from a password manager never get there.
Singleton {
    id: root
    property var list: []       // { id, kind: text files picture, text, file, more }
    property bool known: false      // the list was read since the board opened
    property bool open: false
    function cmd(...a) { return ["python3", "-I", Prefs.folder + "/session/clip.py", ...a] }
    function look() { open = true; if (read.running) read.again = true; else read.running = true }
    function leave() { open = known = false; list = [] }      // a closed board holds no pictures, and none that are gone by the next time
    function pick(e) { act.exec(cmd("pick", e.id)) }
    function remove(e) { list = list.filter(x => x.id !== e.id); Quickshell.execDetached(cmd("remove", e.id)) }
    function clear() { list = []; Quickshell.execDetached(cmd("clear")) }
    Process { id: act }
    Process {
        id: read; property bool again: false; command: root.cmd("list")
        stdout: StdioCollector { onStreamFinished: { if (!root.open) return; try { root.list = JSON.parse(text) } catch (e) { root.list = [] } root.known = true } }
        onExited: if (again) { again = false; Qt.callLater(root.look) }
    }
    Process { id: watch; running: true; command: root.cmd("watch"); onExited: code => { if (code !== 3) rest.start() } }      // 3: Plasma keeps a history of its own
    Timer { id: rest; interval: 5000; onTriggered: watch.running = true }
}
