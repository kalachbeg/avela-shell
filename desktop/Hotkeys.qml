pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The way to KDE's global shortcuts and to the calls KDE's services make to the shell; session/bridge.py does the talking. Use Hotkey {} for a key.
Singleton {
    id: root
    signal key(string owner, string name, bool down)
    signal osd(string what, var args)       // a sign to show: org.kde.osdService
    signal asked(string what, var args)     // something for Plasma's shell: org.kde.PlasmaShell
    property var layouts: []                // the keyboards when there are several: [letters, name], and the one in use
    property int layout: 0
    property var badges: ({})               // desktop file: how much waits in this program, as it tells docks
    // only the shell answers keys. The settings are a program of their own and may outlive a restart of the shell: they would keep the keys
    property bool on: false
    property var all: []
    function add(h) { all.push(h); if (bridge.running) send(h) }
    function remove(h) { all = all.filter(x => x !== h) }
    function send(h) { bridge.write(JSON.stringify({ component: h.owner, action: h.name, keys: h.keys, title: h.text, group: h.owner === "avela" ? "Avela" : h.owner, from: h.from || undefined }) + "\n") }
    Process {
        id: bridge; running: root.on; stdinEnabled: true
        command: ["python3", "-I", Prefs.folder + "/session/bridge.py"]
        onStarted: { for (const h of root.all) root.send(h) }
        stdout: SplitParser { onRead: line => {
            let d; try { d = JSON.parse(line) } catch (e) { return }
            if (d.key !== undefined) { if (d.screen) Windows.output = d.screen; root.key(d.component, d.key, d.down) } else if (d.osd) root.osd(d.osd, d.args); else if (d.call) root.asked(d.call, d.args)
            else if (d.layouts) { root.layouts = d.layouts; root.layout = d.at }
            else if (d.badge) { const b = Object.assign({}, root.badges); if (d.count === null) delete b[d.badge]; else b[d.badge] = d.count; root.badges = b }
        } }
        stderr: SplitParser { onRead: line => console.warn("keys:", line) }
        onExited: { root.badges = {}; root.layouts = []; again.start() }      // nobody listens now, so an old number could be wrong
    }
    Timer { id: again; interval: 5000; onTriggered: bridge.running = Qt.binding(() => root.on) }
}
