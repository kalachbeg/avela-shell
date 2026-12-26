import QtQuick
import "I18n.js" as T
// One line to type, for a widget: Desk.data = { title, text, note, fit, done(text), point }.
FocusScope {
    id: ask
    property bool blurred: false
    readonly property bool good: Desk.data.fit.test(line.text.trim())
    readonly property Item face: board
    function save() { if (!good) return; Desk.data.done(line.text.trim()); Ui.close() }
    Keys.onEscapePressed: Ui.close()
    Surface {
        id: board; readonly property point p: Desk.data.point
        width: 340; height: note.y + note.height + 66; blurred: ask.blurred; x: Math.max(8, Math.min(ask.width - width - 8, p.x - width / 2)); y: Math.max(52, Math.min(ask.height - height - 72, p.y - height / 2))
        Accessible.role: Accessible.Dialog; Accessible.name: Desk.data.title
        MouseArea { anchors.fill: parent }
        Text { x: 18; y: 16; text: Desk.data.title; color: Theme.ink; font.pixelSize: 14; font.weight: Font.DemiBold }
        SetField { id: line; x: 12; y: 44; width: parent.width - 24; hint: Desk.data.title; input.focus: true; input.maximumLength: 60; onAccepted: ask.save(); input.Keys.onEscapePressed: Ui.close() }
        Text { id: note; x: 18; y: 94; width: parent.width - 36; text: Desk.data.note; color: Theme.dim; font.pixelSize: 12; wrapMode: Text.Wrap }
        SetPill { anchors { right: parent.right; bottom: parent.bottom; margins: 14 } text: T.tr("Done"); on: true; opacity: ask.good ? 1 : .45; onHit: ask.save() }
    }
    Component.onCompleted: { line.text = Desk.data.text; line.input.forceActiveFocus() }
}
