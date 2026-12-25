pragma Singleton
import QtQuick
import Quickshell

// A look in a file: the one that is being looked at, and the way back to your own (session/look.py).
Singleton {
    id: root
    property string file: ""
    property var look: null         // what is in the file, once it was checked
    property bool back: false       // there is a look of your own to go back to
    property string error: ""
    property string good: ""
    readonly property var help: SetHelp.look
    readonly property bool busy: help.working || file !== "" && !look
    function run(args) { error = ""; good = ""; help.run(args) }
    function show(path) { look = null; file = path; run(["info", path]) }
    function save(path) { run(path.endsWith(".avela-look") ? ["save", path, "replace"] : ["save", path]) }      // the file window has asked before it takes the place of another
    function use() { run(["open", file, look.id]) }
    function drop() { file = ""; look = null; error = "" }
    Component.onCompleted: help.run(["list"])
    Connections {
        target: root.help
        function onSaid(args, d) {
            const what = args[0]
            if (what === "info" && args[1] !== root.file) return      // another one was opened meanwhile
            if (d.back !== undefined) root.back = d.back
            if (d.error) { root.error = d.error; if (what === "info") { root.file = ""; root.look = null } }
            else if (what === "info") root.look = d.look
            else if (what === "save") root.good = d.own ? "Saved. Your own start sign is not in it." : "Saved"
            else if (what !== "list") { root.drop(); root.good = what === "open" ? "The new look is on." : "Your own look is back."; Colours.refresh() }
        }
    }
}
