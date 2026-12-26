pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Your name, your picture if there is one, and the name of the computer.
Singleton {
    id: root
    property string name: Quickshell.env("USER")
    property string face: ""      // as a link; another one after every change
    property string host: ""
    Connections { target: Prefs; function onMeChanged() { ask.running = true } }
    Process {
        id: ask; running: true
        command: ["sh", "-c", "getent passwd \"$USER\" | cut -d: -f5 | cut -d, -f1; cat /proc/sys/kernel/hostname; for f in ~/.face ~/.face.icon /var/lib/AccountsService/icons/$USER; do [ -r \"$f\" ] && echo \"$f\" && break; done; true"]
        stdout: StdioCollector { onStreamFinished: { const l = text.split("\n"); if (l[0]) root.name = l[0]; root.host = l[1] ?? ""; root.face = l[2] ? Picture.link(l[2]) + "?" + Prefs.me : "" } }
    }
}
