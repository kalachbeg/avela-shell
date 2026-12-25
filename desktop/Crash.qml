pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "I18n.js" as T

// Says it calmly when a program closed by itself. The journal of the system tells of it, session/crash.py finds out which program it was.
// Parts of the background are left out, and a program that goes on closing is mentioned twice at most.
Singleton {
    id: root
    property var list: []           // on the screen now: { id, name, icon, why, details, again }
    property bool sees: false       // this account may read the journal; if not, KDE's own message stays
    property var past: ({})         // id: [how often, when last]
    readonly property bool on: !Prefs.inWindow

    // KDE says the same with a message of its own. Its sign in the tray, for telling the makers of a KDE program, stays.
    function same(n) { return sees && ear.running && /^drkonqi/.test(n.hints?.["x-kde-appname"] ?? "") && /^applicationcrash$/i.test(n.hints?.["x-kde-eventId"] ?? "") }
    function close(id) { list = list.filter(c => c.id !== id) }
    function open(id) { close(id); DesktopEntries.byId(id)?.execute() }
    function take(c) {
        if (!c.app || !c.gone) return
        const now = Date.now(), was = past[c.id], n = was && now - was[1] < 600000 ? was[0] + 1 : 1
        past[c.id] = [n, now]; if (n > 2) return
        const app = DesktopEntries.byId(c.id), it = { id: c.id, name: app?.name || c.name, icon: app?.icon || c.icon, why: c.why, details: c.details, again: n > 1 }
        HistoryLog.note(it.name, it.icon, title(it), T.tr(it.why))
        if (!(Prefs.quiet || Focus.quiet || Game.on)) list = [it, ...list.filter(x => x.id !== c.id)].slice(0, 3)
    }
    function title(c) { return T.tr(c.again ? "%1 closes again and again" : "%1 closed by itself").replace("%1", () => c.name) }

    Process { running: root.on; command: ["journalctl", "-q", "--system", "-n", "1", "-o", "cat"]; stdout: StdioCollector { onStreamFinished: root.sees = text.trim() !== "" } }
    Process {
        id: ear; running: root.on      // it ends with the shell, also when the shell crashes
        command: ["setpriv", "--pdeathsig", "TERM", "journalctl", "-q", "-f", "-n", "0", "-o", "json", "--output-fields=MESSAGE_ID", "MESSAGE_ID=fc2e22bc6ee647b6b90729ab34a250b1", "+", "MESSAGE_ID=fe6faa94e7774663a0da52717891d8ef", "+", "MESSAGE_ID=d989611b15e44c9dbf31e3c81256e4ed"]
        stdout: SplitParser { onRead: line => { try { if (one.next.length < 8) one.next.push(JSON.parse(line).__CURSOR) } catch (e) { return } if (!one.running) wait.start() } }
        onExited: later.start()
    }
    Timer { id: later; interval: 30000; onTriggered: ear.running = true }
    Timer { id: wait; interval: 500; onTriggered: one.go() }      // what is left of the program has time to end
    Process {
        id: one; property var next: []
        function go() { if (next.length && !running) exec(["python3", "-I", Prefs.folder + "/session/crash.py", "one", next.shift()]) }
        stdout: StdioCollector { onStreamFinished: { try { root.take(JSON.parse(text)) } catch (e) {} } }
        onExited: if (next.length) wait.start()
    }
}
