import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "I18n.js" as T

// A small terminal for those who like one. It is no shell: session/commands.py compares each line with what bin/avela offers and a few questions about
// the computer, and runs it word by word. Anything else can be opened in a real terminal, typed in and not yet run.
SetPage {
    id: pg
    property var list: []          // what there is, from bin/avela itself
    property var said: []          // [{ ask, text, bad }], what stands on the paper
    property string refused        // the line that does not run here
    property bool belongs: false   // it is one of ours, but needs a terminal
    readonly property var helper: ["python3", "-I", Prefs.folder + "/session/commands.py"]
    readonly property var groups: list.reduce((g, c) => { const last = g[g.length - 1]; if (last?.name === c.group) last.all.push(c); else g.push({ name: c.group, all: [c] }); return g }, [])
    readonly property var icons: ({ "Desktop": "preferences-desktop-plasma", "Colours and icons": "preferences-desktop-color", "Help": "help-browser", "The desktop itself": "user-desktop", "About this computer": "computer" })
    Process { running: true; command: [...pg.helper, "list"]; stdout: StdioCollector { onStreamFinished: { try { pg.list = JSON.parse(text) } catch (e) { console.warn("commands:", e) } } } }

    // ---- what the next word can be
    function line(c) { return c.parts.map(p => p.opt ? "[" + p.name + "]" : p.name).join(" ") }
    function fits(p, w) { return p.any.some(a => a.toLowerCase() === w.toLowerCase()) || p.free !== "" && RegExp("^(?:" + p.free + ")$").test(w) }
    readonly property var typed: prompt.text.replace(/^\s+/, "").split(/\s+/)
    readonly property var next: {
        const t = typed, last = t[t.length - 1].toLowerCase(), r = []
        for (const c of list) if (c.here && c.parts.length >= t.length && t.slice(0, -1).every((w, i) => fits(c.parts[i], w))) for (const a of c.parts[t.length - 1].any) if (a.toLowerCase().startsWith(last) && !r.includes(a)) r.push(a)
        return r
    }
    readonly property string rest: prompt.text && next.length && next[0].length > typed[typed.length - 1].length ? next[0].slice(typed[typed.length - 1].length) : ""
    // is there more to come after this word?
    function goesOn(words) { return list.some(c => c.here && c.parts.length > words.length && words.every((w, i) => fits(c.parts[i], w))) }
    function take(word) { const w = [...typed.slice(0, -1), word]; prompt.text = w.join(" ") + (goesOn(w) ? " " : ""); prompt.forceActiveFocus() }
    // Tab: as far as all of them agree, and the first one when that is where we are
    function complete() {
        if (!prompt.text || !next.length) return false
        const now = typed[typed.length - 1]; let same = next[0]; for (const n of next) while (!n.toLowerCase().startsWith(same.toLowerCase())) same = same.slice(0, -1)
        if (next.length === 1) { if (now === next[0] && !goesOn(typed)) return false; take(next[0]) } else if (same.length > now.length) prompt.text = [...typed.slice(0, -1), same].join(" "); else take(next[0])
        return true
    }
    function fill(c) {      // up to the first word that is a choice
        const w = []; for (const p of c.parts) { if (p.any.length !== 1 || p.opt || p.name !== p.any[0]) break; w.push(p.name) }
        if (!c.here) { prompt.text = ""; refuse(line(c), true); return }
        refused = ""; prompt.text = w.join(" ") + (w.length < c.parts.length ? " " : ""); prompt.forceActiveFocus(); show(paper, true)
    }

    // ---- running one
    property int back: 0           // how far back in what was typed
    function refuse(text, ours) { refused = text; belongs = ours; Qt.callLater(() => pg.show(paper, true)) }
    function go() {
        const t = prompt.text.trim(); if (!t || job.running) return
        prompt.text = ""; back = 0; refused = ""
        SetHelp.typed = [...SetHelp.typed.filter(x => x !== t), t].slice(-100)
        if (t === "clear") { said = []; return }
        job.line = t; job.exec({ command: [...helper, "run", t], environment: { AVELA_COLOURS: "1", COLUMNS: String(Math.max(40, Math.floor(paper.width / cell.advanceWidth) - 4)) } })
    }
    function older(d) { const l = SetHelp.typed; back = Math.max(0, Math.min(l.length, back + d)); prompt.text = back ? l[l.length - back] : "" }
    Process {
        id: job; property string line
        stdout: StdioCollector { id: out } stderr: StdioCollector { id: err }
        property int code: 0
        onExited: code => { job.code = code; ends.restart() }
    }
    Timer { id: ends; interval: 30; onTriggered: {      // the last words may come just after the end
        const refuse = job.code === 3 || job.code === 4
        pg.said = [...pg.said, { ask: job.line, text: refuse ? "" : job.code === 130 ? T.tr("Stopped") : out.text.replace(/\n+$/, "") || err.text.trim() || T.tr("Done"), bad: job.code !== 0, no: refuse }].slice(-30)
        if (refuse) pg.refuse(job.line, job.code === 4)
        Qt.callLater(() => roll.contentY = Math.max(0, roll.contentHeight - roll.height))
    } }
    // the colours a program writes with, in ours; everything else is shown as it is
    function hue(c) { return String(Qt.alpha(c, 1)) }
    readonly property var inks: ({ "1": "font-weight:600", "2": "color:" + hue(Theme.dim), "31": "color:" + hue(Theme.bad), "32": "color:" + hue(Theme.accent), "33": "color:#ff9a3c", "36": "color:" + hue(Theme.accent) })
    function paint(t) {
        const parts = t.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/\x1b\[(?![\d;]*m)[\d;?]*[A-Za-z]/g, "").split(/\x1b\[([\d;]*)m/); let r = ""
        for (let i = 0; i < parts.length; i += 2) { const s = i ? (parts[i - 1] || "0").split(";").map(n => inks[n]).filter(x => x).join(";") : ""; r += s ? `<span style="${s}">${parts[i]}</span>` : parts[i] }
        return `<div style="white-space:pre-wrap">${r.replace(/[\x00-\x09\x0b-\x1f]/g, "")}</div>`
    }
    TextMetrics { id: cell; font { family: "monospace"; pixelSize: 13 } text: "M" }
    component Say: Text { textFormat: Text.PlainText; color: Theme.ink; font { family: "monospace"; pixelSize: 13 } }

    SetCard {
        icon: "avela-start"; title: T.tr("Avela's commands"); sub: T.tr("Runs the commands below and nothing else")
        corner: SetPill { visible: job.running || pg.said.length > 0; text: job.running ? T.tr("Stop") : T.tr("Clear"); onHit: { if (job.running) job.signal(2); else { pg.said = []; pg.refused = "" } prompt.forceActiveFocus() } }
        Rectangle {
            id: paper; Layout.fillWidth: true; implicitHeight: Math.max(190, Math.min(340, pg.height * .42)); radius: 12; color: Theme.deep(Theme.base, 1.35); border { width: 1; color: prompt.activeFocus ? Theme.fill : Theme.line } clip: true
            MouseArea { anchors.fill: parent; cursorShape: Qt.IBeamCursor; onClicked: prompt.forceActiveFocus() }
            Flickable {
                id: roll; anchors { fill: parent; margins: 14 } contentHeight: inside.height; clip: true; boundsBehavior: Flickable.StopAtBounds
                Column {
                    id: inside; width: roll.width; spacing: 8
                    Say { visible: !pg.said.length; width: parent.width; wrapMode: Text.Wrap; color: Theme.dim; bottomPadding: 6; text: T.tr("Type a command, or click one below. Tab finishes a word, the arrow up brings back the last one.") }
                    Repeater { model: ScriptModel { values: pg.said }
                        Column {
                            id: one; required property var modelData
                            width: parent.width; spacing: 3
                            Row { width: parent.width; Say { text: "> "; color: Theme.accent } Say { width: parent.width - 2 * cell.advanceWidth; wrapMode: Text.WrapAnywhere; text: one.modelData.ask } }
                            Say { visible: one.modelData.no; width: parent.width; wrapMode: Text.Wrap; color: Theme.dim; text: T.tr("This does not run here.") }
                            TextEdit { visible: !one.modelData.no; width: parent.width; readOnly: true; selectByMouse: true; wrapMode: TextEdit.Wrap; textFormat: TextEdit.RichText; text: pg.paint(one.modelData.text); color: one.modelData.bad ? Theme.bad : Qt.alpha(Theme.ink, .85); selectionColor: Theme.fill; font { family: "monospace"; pixelSize: 13 } Accessible.role: Accessible.StaticText; Accessible.name: one.modelData.text.replace(/\x1b\[[\d;]*m/g, "") }
                        }
                    }
                    Row {
                        width: parent.width
                        Say { text: "> "; color: Theme.accent }
                        Item {
                            width: parent.width - 2 * cell.advanceWidth; height: prompt.height
                            TextInput {
                                id: prompt; width: parent.width; visible: !job.running; clip: true; color: Theme.ink; selectByMouse: true; selectionColor: Theme.fill; font { family: "monospace"; pixelSize: 13 } maximumLength: 300; inputMethodHints: Qt.ImhNoAutoUppercase | Qt.ImhNoPredictiveText
                                activeFocusOnTab: true; Accessible.role: Accessible.EditableText; Accessible.name: T.tr("Command"); Accessible.focusable: true
                                onTextEdited: { pg.refused = ""; pg.back = 0 }
                                Keys.onReturnPressed: pg.go(); Keys.onEnterPressed: pg.go()
                                Keys.onUpPressed: pg.older(1); Keys.onDownPressed: pg.older(-1)
                                Keys.onTabPressed: e => { e.accepted = pg.complete() }      // nothing to finish: on to the next control
                                Keys.onRightPressed: e => { if (cursorPosition === text.length && pg.rest && !(e.modifiers & Qt.ShiftModifier)) pg.take(pg.next[0]); else e.accepted = false }
                                Keys.onEscapePressed: { text = ""; pg.refused = ""; pg.back = 0 }
                                Keys.onPressed: e => { if (e.key === Qt.Key_L && e.modifiers & Qt.ControlModifier) { pg.said = []; e.accepted = true } }
                            }
                            Say { visible: !job.running && pg.rest !== "" && prompt.cursorPosition === prompt.text.length && prompt.contentWidth < prompt.width - 40; x: prompt.contentWidth; text: pg.rest; color: Theme.dim; opacity: .7 }
                            Say { visible: job.running; text: job.line + "  …"; color: Theme.dim }
                        }
                    }
                }
            }
            SetScroll { view: roll }
        }
        Flow {      // what the next word can be
            id: ways; Layout.fillWidth: true; Layout.preferredHeight: shown.length ? implicitHeight : 32; spacing: 6; visible: pg.refused === ""
            readonly property int most: 14
            readonly property var shown: pg.next.length === 1 && pg.next[0] === pg.typed[pg.typed.length - 1] ? [] : pg.next.slice(0, most)
            Repeater { model: ScriptModel { values: ways.shown }
                SetPill { required property string modelData; text: modelData; onHit: pg.take(modelData) } }
            Text { visible: pg.next.length > ways.most; height: 32; verticalAlignment: Text.AlignVCenter; text: T.tr("%1 more").replace("%1", pg.next.length - ways.most); color: Theme.dim; font.pixelSize: 12 }
        }
        SetCommand { text: pg.refused; hint: pg.belongs ? T.tr("This one belongs in a real terminal. It is typed in there, and Enter runs it.") : T.tr("This is not one of the commands below, so nothing was run. A real terminal runs everything you type: only go on when you know what it does.") }
    }
    SetCard { SetLine { icon: "view-visible"; text: T.tr("Show the command beside a setting"); sub: T.tr("Under colours, wallpaper, pointer, bar and dock stands how the same is done with a command"); SetSwitch { name: T.tr("Show the command beside a setting"); on: Prefs.commands; onHit: Prefs.set("commands", !on) } } }
    Repeater {
        model: pg.groups
        SetCard {
            id: group; required property var modelData
            icon: pg.icons[modelData.name] ?? "utilities-terminal"; title: T.tr(modelData.name); sub: modelData.name === "About this computer" ? T.tr("They only look and change nothing") : ""
            Repeater { model: group.modelData.all
                Rectangle {
                    id: row; required property var modelData
                    readonly property string text: pg.line(modelData)
                    Layout.fillWidth: true; Layout.topMargin: -6; implicitHeight: told.height + 18; radius: 12; color: area.containsMouse ? Qt.alpha(Theme.ink, .08) : Qt.alpha(Theme.ink, .04); border { width: activeFocus ? 2 : 0; color: Theme.ink }
                    Behavior on color { Tint {} }
                    activeFocusOnTab: true; Accessible.role: Accessible.Button; Accessible.name: text; Accessible.description: T.tr(modelData.say); Accessible.focusable: true; Accessible.onPressAction: pg.fill(modelData)
                    Keys.onSpacePressed: pg.fill(modelData); Keys.onReturnPressed: pg.fill(modelData); Keys.onEnterPressed: pg.fill(modelData)
                    Column {
                        id: told; anchors { left: parent.left; leftMargin: 14; right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter } spacing: 2
                        Say { width: parent.width; elide: Text.ElideRight; text: row.text.replace(/\|/g, " | ") }
                        Text { width: parent.width; wrapMode: Text.Wrap; text: T.tr(row.modelData.say) + (row.modelData.here ? "" : " · " + T.tr("only in a terminal")); textFormat: Text.PlainText; color: Theme.dim; font.pixelSize: 12 }
                    }
                    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: pg.fill(row.modelData) }
                }
            }
        }
    }
    Component.onCompleted: Qt.callLater(() => prompt.forceActiveFocus())
}
