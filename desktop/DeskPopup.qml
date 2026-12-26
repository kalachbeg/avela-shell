import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "I18n.js" as T

// What the desktop shows above the windows: its menus, the field for a new name, the question before an unknown program, "Open with", and what the widgets ask for.
PanelWindow {
    id: win
    Pop { id: pop; win: win; name: "desk"; onOpened: body.item?.forceActiveFocus() }
    visible: pop.there
    WlrLayershell.namespace: "utility"
    BackgroundEffect.blurRegion: Region { item: Theme.sheer && pop.still ? body.item?.face ?? null : null; radius: Theme.radius }
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: pop.on ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    mask: pop.mask
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.LeftButton | Qt.RightButton; onPressed: { if (body.item?.leave) body.item.leave(); else Ui.close() } }
    Loader { id: body; anchors.fill: parent; active: pop.there; opacity: pop.fade; scale: Desk.mode === "menu" ? 1 : .97 + .03 * pop.shown; sourceComponent: ({ menu: menu, rename: rename, ask: ask, "with": choose, pick: some, day: day, line: line })[Desk.mode] ?? null; onLoaded: item.forceActiveFocus() }

    Component { id: some; DeskPick { blurred: pop.still } }
    Component { id: day; DeskDay { blurred: pop.still } }
    Component { id: line; DeskLine { blurred: pop.still } }
    Component { id: menu; FocusScope {
        readonly property Item face: list.face
        PadMenu { id: list; blurred: pop.still; onOpenChanged: if (!open) Qt.callLater(() => { if (Desk.mode === "menu" && !list?.open && Ui.popup === "desk") Ui.close() }) }
        Item { focus: true; Keys.onPressed: e => { list.key(e); e.accepted = true } }
        Component.onCompleted: list.show(Desk.data.point, Desk.data.entries, !!Desk.data.byKey)
    } }

    Component { id: rename; FocusScope {
        id: box
        readonly property string id: Desk.data.id
        readonly property var it: Desk.byId[id] ?? null
        readonly property string old: it ? it.label || it.name : ""
        readonly property int n: Desk.cells[id] ?? 0
        function leave() { const t = name.text; if (it && t !== old && t.trim() && !t.includes("/")) Desk.named(id, t); Ui.close() }
        onItChanged: if (!it) Ui.close()
        readonly property Item face: field
        Surface {
            id: field; width: 260; height: 52; blurred: pop.still
            x: Math.max(8, Math.min(win.width - width - 8, Desk.px(box.n) + Desk.cw / 2 - width / 2)); y: Desk.py(box.n) + 62
            MouseArea { anchors.fill: parent }
            SetField { id: name; anchors { fill: parent; margins: 8 } hint: T.tr("New name"); wrong: text.includes("/"); input.focus: true; onAccepted: if (!wrong) box.leave(); input.Keys.onEscapePressed: Ui.close() }
        }
        Component.onCompleted: { name.text = old; const e = it?.what === "file" ? old.search(/(\.tar)?\.[^. ]{1,12}$/) : -1; name.input.forceActiveFocus(); if (e > 0) name.input.select(0, e); else name.input.selectAll() }
    } }

    Component { id: ask; FocusScope {
        id: q
        property int at: 0
        readonly property var it: Desk.data.list[at]
        function next() { if (at + 1 < Desk.data.list.length) { at++; no.forceActiveFocus() } else Ui.close() }
        Keys.onEscapePressed: Ui.close()
        readonly property Item face: card
        Surface {
            id: card; anchors.centerIn: parent; width: 440; height: col.implicitHeight + 44; blurred: pop.still
            Accessible.role: Accessible.Dialog; Accessible.name: title.text
            MouseArea { anchors.fill: parent }
            ColumnLayout {
                id: col; x: 22; y: 22; width: parent.width - 44; spacing: 12
                RowLayout { spacing: 14; Layout.fillWidth: true
                    Icon { implicitSize: 40; name: "dialog-warning" }
                    ColumnLayout { spacing: 2; Layout.fillWidth: true
                        Text { id: title; Layout.fillWidth: true; text: T.tr("Start this program?"); color: Theme.ink; font.pixelSize: 15; font.weight: Font.DemiBold }
                        Text { Layout.fillWidth: true; text: Desk.label({ name: q.it.name }); textFormat: Text.PlainText; elide: Text.ElideRight; maximumLineCount: 1; color: Theme.ink; font.pixelSize: 13 } } }
                Text { Layout.fillWidth: true; wrapMode: Text.Wrap; text: T.tr("It has not been started from here before. Only go on if you know where it comes from; you will not be asked again."); color: Theme.dim; font.pixelSize: 13 }
                Rectangle { Layout.fillWidth: true; implicitHeight: cmd.implicitHeight + 16; radius: 10; color: Qt.alpha(Theme.ink, .06)
                    Text { id: cmd; x: 10; y: 8; width: parent.width - 20; text: Desk.label({ name: q.it.command }); textFormat: Text.PlainText; wrapMode: Text.WrapAnywhere; maximumLineCount: 4; elide: Text.ElideRight; color: Theme.ink; font { pixelSize: 12; family: "monospace" } } }
                RowLayout { Layout.alignment: Qt.AlignRight; spacing: 8
                    SetPill { id: no; text: T.tr("Cancel"); focus: true; onHit: q.next(); KeyNavigation.right: yes }
                    SetPill { id: yes; text: T.tr("Start"); on: true; onHit: { Desk.work(["start", q.it.uri]); q.next() } KeyNavigation.left: no } }
            }
        }
    } }

    Component { id: choose; FocusScope {
        id: pick
        readonly property var usual: Desk.data.apps.map(id => Search.all.find(a => a.id === id)).filter(a => a)
        readonly property var found: find.text.trim() ? Search.find(find.text) : [...usual, ...Search.all.filter(a => !usual.includes(a))]
        property int at: 0
        onFoundChanged: at = 0
        function go(a) { if (!a) return; Desk.work(["with", a.id, ...Desk.data.uris]); Ui.close() }
        readonly property Item face: board
        Surface {
            id: board; readonly property point p: Desk.data.point ?? Qt.point((win.width - width) / 2, (win.height - height) / 2)
            width: 340; height: 420; blurred: pop.still; x: Math.max(8, Math.min(win.width - width - 8, p.x)); y: Math.max(8, Math.min(win.height - height - 8, p.y))
            Accessible.role: Accessible.Dialog; Accessible.name: T.tr("Open with…")
            MouseArea { anchors.fill: parent }
            Text { x: 18; y: 16; text: T.tr("Open with…"); color: Theme.ink; font.pixelSize: 14; font.weight: Font.DemiBold }
            SetField {
                id: find; x: 12; y: 44; width: parent.width - 24; icon: "search-symbolic"; hint: T.tr("Search"); input.focus: true; onAccepted: pick.go(pick.found[pick.at])
                input.Keys.onDownPressed: pick.at = Math.min(pick.found.length - 1, pick.at + 1); input.Keys.onUpPressed: pick.at = Math.max(0, pick.at - 1); input.Keys.onEscapePressed: Ui.close()
            }
            ListView {
                id: programs; anchors { fill: parent; topMargin: 90; margins: 12 } clip: true; spacing: 4; boundsBehavior: Flickable.StopAtBounds; model: pick.found; currentIndex: pick.at; highlightMoveDuration: 120
                delegate: SetRow { required property var modelData; required property int index; width: programs.width; link: true; on: pick.at === index; icon: modelData.icon; text: modelData.name; onHit: pick.go(modelData) }
            }
            Text { anchors.centerIn: parent; visible: pick.found.length === 0; text: T.tr("No results"); color: Theme.dim; font.pixelSize: 13 }
        }
        Component.onCompleted: find.input.forceActiveFocus()
    } }
}
