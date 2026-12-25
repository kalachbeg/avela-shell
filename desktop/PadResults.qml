import QtQuick
import Quickshell
import "I18n.js" as T

// What the search found: programs in large, below them settings and files.
Item {
    id: res
    property PadFind find
    property int at: 0
    property real ic: 80
    signal menu(string id, point p)
    readonly property int columns: 7
    readonly property int nA: find.programs.length
    readonly property int nS: find.pages.length
    readonly property int nF: find.files.length
    readonly property int count: nA + nS + nF
    function go(i) {
        if (i < 0 || i >= count) return
        const f = find; let run
        if (i < nA) { const a = f.programs[i]; run = () => a.execute() }
        else if (i < nA + nS) { const p = f.pages[i - nA]; run = () => Quickshell.execDetached(p[4] ?? [Prefs.folder + "/bin/avela", "settings", p[1]]) }
        else { const p = f.files[i - nA - nS][0]; run = () => Quickshell.execDetached(["xdg-open", p]) }
        Ui.close(); run()
    }
    function move(dx, dy) {
        if (!count) return
        const i = Math.min(at, count - 1), s = nA, t = nA + nS, last = Math.floor((nA - 1) / columns) * columns
        if (i < nA) {
            if (dx) at = Math.max(0, Math.min(nA - 1, i + dx))
            else if (dy < 0) at = i >= columns ? i - columns : i
            else if (i < last) at = Math.min(nA - 1, i + columns)
            else if (nS || nF) at = nF && i % columns > 3 ? t : s
        } else {
            const right = i >= t, first = right ? t : s, end = right ? count - 1 : t - 1, r = i - first
            if (dx > 0 && !right && nF) at = t + Math.min(r, nF - 1)
            else if (dx < 0 && right && nS) at = s + Math.min(r, nS - 1)
            else if (dy < 0 && r === 0) { if (nA) at = Math.min(nA - 1, last + (right && nS ? 4 : 0)) }
            else if (dy) at = Math.max(first, Math.min(end, i + dy))
        }
    }

    component Hit: MouseArea {
        id: hit
        property int slot
        property string icon
        property string text
        property string sub
        readonly property bool on: res.at === slot
        width: parent?.width ?? 0; height: 52; hoverEnabled: true; onClicked: res.go(slot)
        Accessible.role: Accessible.ListItem; Accessible.name: sub ? text + ", " + sub : text; Accessible.selected: on; Accessible.onPressAction: res.go(slot)
        Rectangle { anchors.fill: parent; radius: 14; color: Qt.alpha(Theme.ink, hit.on ? .13 : .07); border { width: hit.on ? 1 : 0; color: Qt.alpha(Theme.accent, .7) } opacity: hit.on || hit.containsMouse ? 1 : 0; Behavior on opacity { NumberAnimation { duration: 100 } } }
        Icon { x: 12; anchors.verticalCenter: parent.verticalCenter; implicitSize: 32; name: hit.icon }
        Column { anchors { left: parent.left; right: parent.right; leftMargin: 58; rightMargin: 14; verticalCenter: parent.verticalCenter } spacing: 1
            Text { width: parent.width; text: hit.text; color: Theme.ink; font.pixelSize: 14; elide: Text.ElideMiddle; textFormat: Text.PlainText }
            Text { width: parent.width; visible: hit.sub !== ""; text: hit.sub; color: Theme.soft; font.pixelSize: 11; elide: Text.ElideMiddle; textFormat: Text.PlainText } }
    }
    component Group: Rectangle {
        property string title
        default property alias rows: list.data
        height: list.implicitHeight + 46; radius: 20; color: Qt.alpha(Theme.base, Theme.over(.5)); border { width: 1; color: Theme.line }
        Text { x: 20; y: 14; text: parent.title; color: Theme.soft; font.pixelSize: 12; font.weight: Font.DemiBold }
        Column { id: list; x: 8; y: 38; width: parent.width - 16 }
    }
    Column {
        id: body; width: Math.min(res.width, 1120); anchors.horizontalCenter: parent.horizontalCenter; spacing: 26
        Grid {
            visible: res.nA > 0; anchors.horizontalCenter: parent.horizontalCenter; columns: Math.min(res.columns, Math.max(1, res.nA))
            Repeater {
                model: ScriptModel { values: res.find.programs; objectProp: "id" }
                PadTile { required property var modelData; required property int index; key: modelData.id; fixed: true; ic: res.ic; width: Math.floor(body.width / res.columns); height: res.ic + 68; lit: res.at === index; onHit: res.go(index); onMenu: p => res.menu(key, p) }
            }
        }
        Row {
            id: lists; visible: res.nS + res.nF > 0; spacing: 20; anchors.horizontalCenter: parent.horizontalCenter
            readonly property real one: res.nS && res.nF ? (body.width - spacing) / 2 : Math.min(body.width, 640)
            Group { visible: res.nS > 0; width: lists.one; title: T.tr("Settings")
                Repeater { model: res.find.pages; Hit { required property var modelData; required property int index; slot: res.nA + index; icon: modelData[2]; text: modelData[0]; sub: modelData[3] ?? "" } } }
            Group { visible: res.nF > 0; width: lists.one; title: T.tr("Files")
                Repeater { model: res.find.files; Hit { required property var modelData; required property int index; slot: res.nA + res.nS + index; icon: res.find.icon(modelData); text: modelData[0].slice(modelData[0].lastIndexOf("/") + 1)
                    sub: modelData[0].slice(0, modelData[0].lastIndexOf("/")).replace(Theme.home, "~") } } }
        }
    }
    Text { anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 150 } visible: res.count === 0 && !res.find.busy; text: T.tr("No results"); color: Theme.soft; font.pixelSize: 16 }
}
