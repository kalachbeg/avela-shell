import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import "I18n.js" as T

// What the keys write, with a place to try it, and the language of the desktop.
ColumnLayout {
    id: f
    property var win: null
    readonly property alias start: words.input
    property var layouts: []
    property var tongue: ({ languages: [], language: "", now: "" })
    property string open: ""      // the list on show: keys, second or language
    readonly property string now: SetKde.boards[0] ?? ""
    readonly property string second: SetKde.boards[1] ?? ""
    function name(id) { return layouts.find(l => l[0] === id)?.[1] ?? id.toUpperCase() }
    // the one in use, then that of your country or English; there is no room for more
    readonly property var likely: { const land = Qt.locale().name.split("_")[1]?.toLowerCase() ?? ""; return first.of.concat([land === "gb" ? "gb" : land, "us"]).filter((l, i, all) => all.indexOf(l) === i && layouts.some(x => x[0] === l)).slice(0, 2) }
    QtObject { id: first; property var of: [] }      // stays in its place when another one is chosen
    onNowChanged: if (now && !likely.includes(now)) first.of = [now, ...first.of].slice(0, 2)
    Component.onCompleted: { if (now) first.of = [now]; SetHelp.account.run(["info"]) }
    Connections { target: SetHelp.account; function onSaid(args, d) { if (d.languages) f.tongue = d } }
    Process { running: true; command: ["python3", "-I", SetKde.helper, "layouts"]; stdout: StdioCollector { onStreamFinished: { try { f.layouts = JSON.parse(text) } catch (e) { console.warn("layouts:", e) } } } }
    spacing: 10

    SetField { id: words; Layout.fillWidth: true; Layout.bottomMargin: 6; implicitHeight: 48; radius: 16; icon: "input-keyboard-symbolic"; hint: T.tr("Try the keyboard here"); input.font.pixelSize: 16; onAccepted: f.win?.go(1) }
    Repeater {
        model: f.open === "" ? f.likely : []
        SetRow { required property string modelData; icon: "input-keyboard"; text: f.name(modelData); on: f.now === modelData; onHit: { SetKde.mainBoard(modelData); words.input.forceActiveFocus() } }
    }
    SetRow { visible: f.open === ""; link: true; icon: "edit-find"; text: T.tr("Another keyboard"); onHit: { f.open = "keys"; find.text = ""; find.input.forceActiveFocus() } }
    SetLine {
        visible: f.open === ""; Layout.topMargin: 4; icon: "input-keyboard"; text: f.second ? f.name(f.second) : T.tr("Another keyboard language"); sub: f.second ? T.tr("Switch with %1").replace("%1", SetKde.boardKey || "Alt+Shift") : T.tr("For writing in two languages, such as Danish and Turkish")
        SetPill { text: f.second ? T.tr("Remove") : T.tr("Add"); Accessible.name: text + ": " + (f.second ? f.name(f.second) : T.tr("Another keyboard language")); onHit: if (f.second) SetKde.board(SetKde.boards.filter(l => l !== f.second)); else { f.open = "second"; find.text = ""; find.input.forceActiveFocus() } }
    }
    SetField { id: find; visible: f.open === "keys" || f.open === "second"; Layout.fillWidth: true; icon: "search-symbolic"; hint: T.tr("Search"); input.Keys.onEscapePressed: f.open = ""; onAccepted: if (text && list.count) list.take(list.model[0]) }
    ListView {      // without a search only the main ones, not every variant
        id: list; visible: f.open !== ""; Layout.fillWidth: true; Layout.fillHeight: true; clip: true; spacing: 4; boundsBehavior: Flickable.StopAtBounds
        function take(l) { if (f.open === "keys") SetKde.mainBoard(l[0]); else if (f.open === "second") { if (l[0] !== f.now) SetKde.board([f.now, l[0]]) } else SetHelp.account.run(["language", l[0]]); f.open = ""; words.input.forceActiveFocus() }
        model: { if (f.open === "language") return f.tongue.languages; const all = f.layouts.filter(l => f.open !== "second" || l[0] !== f.now)
            return find.text.trim() ? SetKde.seek(all, find.text) : all.filter(l => !l[0].includes("(") || l[0] === f.now) }
        delegate: SetRow { required property var modelData; width: ListView.view.width; text: modelData[1]; on: (f.open === "language" ? f.tongue.language || f.tongue.now : f.now) === modelData[0]; onHit: list.take(modelData) }
        SetScroll { parent: list; view: list }
    }
    Item { visible: f.open === ""; Layout.fillHeight: true }
    SetShortcuts { visible: f.open === ""; icon: "preferences-desktop-keyboard" }
    SetLine {
        visible: f.open === "" && f.tongue.languages.length > 1; icon: "preferences-desktop-locale"; text: T.tr("Language"); sub: T.tr("Counts from the next time you log in")
        SetPill { text: f.tongue.languages.find(l => l[0] === (f.tongue.language || f.tongue.now))?.[1] ?? T.tr("Change"); Accessible.name: T.tr("Language") + ": " + text; onHit: f.open = "language" }
    }
}
