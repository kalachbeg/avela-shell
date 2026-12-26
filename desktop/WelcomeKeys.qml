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
    property string open: ""      // the list on show: keys or language
    readonly property string now: SetKde.s.layout
    function name(id) { return layouts.find(l => l[0] === id)?.[1] ?? id.toUpperCase() }
    function fold(t) { return t.toLowerCase().replace(/\u0307/g, "").replace(/ı/g, "i") }      // Turkish i
    // the one in use, the one of your country, English
    readonly property var likely: { const land = Qt.locale().name.split("_")[1]?.toLowerCase() ?? ""; return first.of.concat([land === "gb" ? "gb" : land, "us"]).filter((l, i, all) => all.indexOf(l) === i && layouts.some(x => x[0] === l)).slice(0, 3) }
    QtObject { id: first; property var of: [] }      // stays in its place when another one is chosen
    onNowChanged: if (now && !first.of.includes(now)) first.of = [now, ...first.of].slice(0, 2)
    Component.onCompleted: { if (now) first.of = [now]; SetHelp.account.run(["info"]) }
    Connections { target: SetHelp.account; function onSaid(args, d) { if (d.languages) f.tongue = d } }
    Process { running: true; command: ["python3", "-I", SetKde.helper, "layouts"]; stdout: StdioCollector { onStreamFinished: { try { f.layouts = JSON.parse(text) } catch (e) { console.warn("layouts:", e) } } } }
    spacing: 10

    SetField { id: words; Layout.fillWidth: true; Layout.bottomMargin: 6; implicitHeight: 48; radius: 16; icon: "input-keyboard-symbolic"; hint: T.tr("Try the keyboard here"); input.font.pixelSize: 16; onAccepted: f.win?.go(1) }
    Repeater {
        model: f.open === "" ? f.likely : []
        SetRow { required property string modelData; icon: "input-keyboard"; text: f.name(modelData); on: f.now === modelData; onHit: { SetKde.set("layout", modelData); words.input.forceActiveFocus() } }
    }
    SetRow { visible: f.open === ""; link: true; icon: "edit-find"; text: T.tr("Another keyboard"); onHit: { f.open = "keys"; find.text = ""; find.input.forceActiveFocus() } }
    SetField { id: find; visible: f.open === "keys"; Layout.fillWidth: true; icon: "search-symbolic"; hint: T.tr("Search"); input.Keys.onEscapePressed: f.open = ""; onAccepted: if (text && list.count) list.take(list.model[0]) }
    ListView {      // without a search only the main ones, not every variant
        id: list; visible: f.open !== ""; Layout.fillWidth: true; Layout.fillHeight: true; clip: true; spacing: 4; boundsBehavior: Flickable.StopAtBounds
        function take(l) { if (f.open === "keys") SetKde.set("layout", l[0]); else SetHelp.account.run(["language", l[0]]); f.open = ""; words.input.forceActiveFocus() }
        model: { if (f.open === "language") return f.tongue.languages; const t = f.fold(find.text.trim()); const rank = l => l[0] === t ? 0 : f.fold(l[1]).startsWith(t) ? l[0].includes("(") ? 2 : 1 : 3
            return t ? f.layouts.filter(l => f.fold(l[1] + " " + l[0]).includes(t)).sort((a, b) => rank(a) - rank(b) || a[1].localeCompare(b[1])) : f.layouts.filter(l => !l[0].includes("(") || l[0] === f.now) }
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
