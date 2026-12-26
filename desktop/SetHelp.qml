pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The small helpers in session/ that read and change what belongs to other programs. They answer in JSON.
// It outlives the pages, so a change is finished when you go to another one.
Singleton {
    id: root
    readonly property bool working: programs.working || printers.working || account.working || doctor.working || software.working || admin.working || exe.working || backup.working || updates.working || look.working || vpn.working && vpn.now?.[0][0] !== "up"      // NetworkManager goes on connecting without us
    property Helper programs: Helper { name: "programs" }
    property Helper printers: Helper { name: "printers" }
    property Helper search: Helper { name: "printers" }      // takes long, the others need not wait for it
    property Helper backup: Helper { name: "backup" }
    property Helper measure: Helper { name: "backup"; onSaid: (args, d) => { if (d.parts) root.sizes = d } }
    property var sizes: null      // what the personal folder holds; counting takes a while, so once is enough
    property Helper vpn: Helper { name: "vpn" }
    property Helper account: Helper { name: "account" }
    property Helper software: Helper { name: "software" }
    property Helper ready: Helper { name: "ready" }
    property Helper exe: Helper { name: "exe" }
    property Helper look: Helper { name: "look" }
    property Helper doctor: Helper { name: "doctor" }
    property Helper updates: Helper { name: "updates" }
    property Helper admin: Helper { name: "admin" }

    component Helper: Scope {
        id: h
        required property string name
        property var queue: []      // [what to do, what to give it unseen]
        property var now: null
        property int ends: 0
        property var step: []      // how far it is, where the helper says so: asking (for the password), or working and how many of how many
        readonly property bool working: [now, ...queue].some(q => q && !["list", "info", "found", "plan", "look", "browse", "versions", "sizes", "parts", ...(name === "updates" ? ["check", "refresh", "state"] : [])].includes(q[0][0]))      // a change, not only a look
        signal said(var args, var answer)
        function run(args, secret) { if (!secret && queue.some(q => q[0].join("\n") === args.join("\n"))) return; queue = [...queue, [args, secret ?? ""]]; go() }
        function go() { if (now || !queue.length) return; now = queue[0]; queue = queue.slice(1); ends = 0; step = []; job.stdinEnabled = now[1] !== ""; job.exec(["python3", "-I", `${Prefs.folder}/session/${name}.py`, ...now[0]]) }
        // both the words and the end must have come
        function end() {
            if (++ends < 2) return
            const args = now[0]; now = null; let d; try { d = JSON.parse(out.text) } catch (e) { d = { error: "That did not work." } }
            said(args, d); go()
        }
        Process {
            id: job; stdout: StdioCollector { id: out; onStreamFinished: h.end() } onExited: h.end()
            stderr: SplitParser { onRead: line => { if (line.startsWith("step: ")) h.step = line.slice(6).split(" ") } }
            onStarted: if (stdinEnabled) { write(h.now[1]); h.now = [h.now[0], ""]; stdinEnabled = false }
        }
    }
}
