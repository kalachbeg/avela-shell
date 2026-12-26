import QtQuick
import "I18n.js" as T

// A list to choose a few things from, opened by a widget: Desk.data = { title, most, chosen: [id], all(): [{ id, text, sub, icon, also }], name(id), done([id]), point }. Every click counts at once.
FocusScope {
    id: pick
    property bool blurred: false
    property var chosen: Desk.data.chosen
    readonly property var all: Desk.data.all()
    readonly property var found: {
        const q = find.text.trim().toLocaleLowerCase(), mine = chosen.map(id => all.find(a => a.id === id) ?? { id: id, text: Desk.data.name(id), sub: "" })
        if (!q) return [...mine, ...all.filter(a => !chosen.includes(a.id))]
        const rank = a => { const n = [a.text, a.also ?? ""].map(t => t.toLocaleLowerCase()); return n.some(t => t.startsWith(q)) ? 0 : n.some(t => t.includes(q)) ? 1 : (a.sub ?? "").toLocaleLowerCase().includes(q) ? 2 : 3 }
        return all.map(a => [rank(a), a]).filter(x => x[0] < 3).sort((x, y) => x[0] - y[0]).map(x => x[1])
    }
    property int at: 0
    readonly property bool full: chosen.length >= Desk.data.most
    function go(a) { if (!a) return; if (chosen.includes(a.id)) chosen = chosen.filter(x => x !== a.id); else if (!full) chosen = [...chosen, a.id]; else return; Desk.data.done(chosen) }
    readonly property Item face: board
    Surface {
        id: board; readonly property point p: Desk.data.point
        width: 340; height: Math.min(440, 160 + 52 * Math.max(2, pick.all.length, pick.chosen.length)); blurred: pick.blurred; x: Math.max(8, Math.min(pick.width - width - 8, p.x - width / 2)); y: Math.max(52, Math.min(pick.height - height - 72, p.y - height / 2))
        Accessible.role: Accessible.Dialog; Accessible.name: Desk.data.title
        MouseArea { anchors.fill: parent }
        Text { x: 18; y: 16; text: Desk.data.title; color: Theme.ink; font.pixelSize: 14; font.weight: Font.DemiBold }
        Text { anchors { right: parent.right; rightMargin: 18 } y: 17; text: pick.chosen.length + " / " + Desk.data.most; color: Theme.dim; font.pixelSize: 13 }
        SetField {
            id: find; x: 12; y: 44; width: parent.width - 24; icon: "search-symbolic"; hint: T.tr("Search"); input.focus: true; onTextChanged: pick.at = 0; onAccepted: { const again = text !== ""; pick.go(pick.found[pick.at]); if (again) text = "" }
            input.Keys.onDownPressed: pick.at = Math.min(pick.found.length - 1, pick.at + 1); input.Keys.onUpPressed: pick.at = Math.max(0, pick.at - 1); input.Keys.onEscapePressed: Ui.close()
        }
        ListView {
            id: rows; anchors { fill: parent; topMargin: 90; margins: 12; bottomMargin: 56 } clip: true; spacing: 4; boundsBehavior: Flickable.StopAtBounds; model: pick.found; currentIndex: pick.at; highlightMoveDuration: 120
            delegate: SetRow { required property var modelData; required property int index; readonly property bool taken: pick.chosen.includes(modelData.id); width: rows.width; on: taken; activeFocusOnTab: false; border { width: pick.at === index ? 1 : 0; color: Theme.ink } opacity: taken || !pick.full ? 1 : .45; icon: modelData.icon ?? ""; text: modelData.text; sub: modelData.sub ?? ""; function press() { pick.at = index; pick.go(modelData) } }
        }
        Text { anchors.centerIn: parent; visible: pick.found.length === 0; text: T.tr("No results"); color: Theme.dim; font.pixelSize: 13 }
        SetPill { anchors { right: parent.right; bottom: parent.bottom; margins: 12 } text: T.tr("Done"); on: true; onHit: Ui.close() }
    }
    Component.onCompleted: find.input.forceActiveFocus()
}
