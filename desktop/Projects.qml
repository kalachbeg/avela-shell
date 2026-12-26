pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "I18n.js" as T

// The folders with git in the home folder, for the lists that widgets open. They are looked for only when such a list is opened.
Singleton {
    id: root
    property var all: []
    function pick(w, most, done) {
        if (!run.running) run.running = true
        Desk.show("pick", { title: T.tr("Choose folders"), most: most, chosen: w.it.folders ?? [], point: w.mapToItem(null, w.width / 2, w.height / 2), all: () => root.all, name: p => p.split("/").pop(), done: done }, w.screen)
    }
    Process { id: run; command: ["python3", "-I", Prefs.folder + "/session/projects.py", "find"]; stdout: StdioCollector { onStreamFinished: { try { root.all = JSON.parse(text).map(p => ({ id: p, text: p.split("/").pop(), sub: p.replace(Theme.home, "~"), icon: "folder" })) } catch (e) { console.warn("projects:", e) } } } }
}
