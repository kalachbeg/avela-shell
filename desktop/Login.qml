pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Who you are, and what the login screen may know: it runs before you log in and cannot read your files.
Singleton {
    id: root
    property string fullName: ""
    property string avatar: ""
    readonly property string look: Picture.source + " " + Theme.accent + " " + Theme.base + " " + [Prefs.surface, Prefs.clear, Prefs.grain]
    onLookChanged: later.restart()
    Timer { id: later; interval: 1500; onTriggered: { if (send.running) restart(); else send.exec([Colours.engine, "login", decodeURIComponent(Picture.source.toString().replace("file://", ""))]) } }
    Process { id: send }
    Connections { target: Prefs; function onMeChanged() { ask.running = true } }
    Process {
        id: ask; running: true
        command: ["sh", "-c", "getent passwd \"$USER\" | cut -d: -f5 | cut -d, -f1; for f in ~/.face ~/.face.icon /var/lib/AccountsService/icons/$USER; do [ -r \"$f\" ] && echo \"$f\" && break; done; true"]
        stdout: StdioCollector { onStreamFinished: { const l = text.split("\n"); root.fullName = l[0] ?? ""; root.avatar = l[1] ? l[1] + "?" + Prefs.me : ""; if (Prefs.me) later.restart() } }
    }
}
