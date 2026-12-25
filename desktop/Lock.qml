import QtQuick
import Quickshell
import Quickshell.Io

// Locking belongs to KDE's window manager: it covers everything, also when this shell stops, checks the password and locks when nobody is here
// and before sleep. Its face is ours (lockscreen/). Here is only the wish to lock, and the word that it happened.
Scope {
    Connections { target: Ui; function onLockAsked() { Quickshell.execDetached(["gdbus", "call", "--session", "--timeout", "3", "--dest", "org.freedesktop.ScreenSaver", "--object-path", "/ScreenSaver", "--method", "org.freedesktop.ScreenSaver.Lock"]) } }
    Process {
        id: watch
        running: true
        command: ["gdbus", "monitor", "--session", "--dest", "org.freedesktop.ScreenSaver", "--object-path", "/ScreenSaver"]
        stdout: SplitParser { onRead: line => { const m = line.match(/org\.freedesktop\.ScreenSaver\.ActiveChanged \((true|false)/); if (m) { Ui.locked = m[1] === "true"; if (Ui.locked) Ui.popup = "" } } }
        onExited: again.start()
    }
    Timer { id: again; interval: 8000; onTriggered: watch.running = true }
}
