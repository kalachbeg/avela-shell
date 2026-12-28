pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The figure of the terminal and how it greets. terminal/greeting.py keeps the choice; it is asked only when something here is on show.
Singleton {
    id: root
    property var st: ({})      // its answer: figures, facts, fonts, colours of the terminal
    property var drawn: ({})      // name -> { small, large } with every pose and its colours
    property var asked: ({})      // what was clicked, until the helper has it
    readonly property var kept: Object.assign({}, st.st ?? {}, asked)
    readonly property var list: st.figures ?? []
    readonly property string figure: kept.figure ?? "cat"
    readonly property string greeting: st.chosen || asked.greeting ? kept.greeting ?? "none" : "before"      // before: nothing was chosen, the sign of Avela greets
    signal added(string file)
    function cmd(...a) { return ["python3", "-I", Prefs.folder + "/terminal/greeting.py", ...a] }
    function set(key, value) {
        if (key === "greeting" && value === "before") { asked = {}; queue.push(["before"]) }
        else { asked = Object.assign({}, asked, { [key]: value }); const last = queue[queue.length - 1]; if (last?.[0] === "set") last[1] = JSON.stringify(Object.assign(JSON.parse(last[1]), { [key]: value })); else queue.push(["set", JSON.stringify({ [key]: value })]) }
        next()
    }
    function run(what) { queue.push([what]); next() }
    function look() { if (!queue.some(q => q[0] === "state")) queue.push(["state"], ["figures"]); next() }
    property var queue: []
    property var now: null
    function next() { if (now || !queue.length) return; now = queue.shift(); work.exec(cmd(...now)) }
    function take(text) {
        let d; try { d = JSON.parse(text) } catch (e) { return console.warn("terminal:", e) }
        if (now[0] === "figures") drawn = d
        else if (now[0] === "add") { set("figure", d.name); look(); added(st.folder + "/" + d.name + ".txt") }
        else { st = d; if (!queue.length) asked = {}; if (now[0] === "set" && /"(drawing|colours)"/.test(now[1])) queue.push(["figures"]) }
    }
    Process { id: work; environment: Prefs.voice; stdout: StdioCollector { onStreamFinished: { root.take(text); root.now = null; root.next() } } }
    Connections { target: Theme; function onPainted() { later.restart() } }
    Timer { id: later; interval: 700; onTriggered: root.look() }      // the engine tells the terminal last
    Connections { target: Prefs; function onTongueChanged() { Qt.callLater(root.look) } }
    Component.onCompleted: look()
}
