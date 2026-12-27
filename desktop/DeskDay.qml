import QtQuick
import "I18n.js" as T

// A name and a day for the countdown: Desk.data = { title, day, done(title, day), point }.
FocusScope {
    id: ask
    property bool blurred: false
    readonly property var here: Qt.locale()
    property string day: Desk.data.day
    property date shown: { const d = Cal.day(Desk.data.day); return new Date(d.getFullYear(), d.getMonth(), 1) }
    readonly property int first: here.firstDayOfWeek % 7
    readonly property date start: Cal.shift(shown, -((shown.getDay() - first + 7) % 7))
    readonly property Item face: board
    function turn(n) { const d = new Date(shown.getFullYear(), shown.getMonth() + n, 1); if (d.getFullYear() >= 1900 && d.getFullYear() <= 2200) shown = d }
    function step(n) { const d = Cal.shift(Cal.day(day), n); day = Cal.iso(d); shown = new Date(d.getFullYear(), d.getMonth(), 1) }
    function save() { Desk.data.done(name.text.trim().slice(0, 60), day); Ui.close() }
    Keys.onEscapePressed: Ui.close()
    Surface {
        id: board; readonly property point p: Desk.data.point
        width: 316; height: 424; blurred: ask.blurred; x: Math.max(8, Math.min(ask.width - width - 8, p.x - width / 2)); y: Math.max(52, Math.min(ask.height - height - 72, p.y - height / 2))
        Accessible.role: Accessible.Dialog; Accessible.name: T.tr("Name and day")
        MouseArea { anchors.fill: parent; onWheel: w => ask.turn(w.angleDelta.y > 0 ? -1 : 1) }
        SetField { id: name; x: 12; y: 12; width: parent.width - 24; hint: T.tr("What are you waiting for?"); input.focus: true; input.maximumLength: 60; onAccepted: ask.save(); input.Keys.onEscapePressed: Ui.close(); input.Keys.onDownPressed: grid.forceActiveFocus() }
        Text { x: 20; y: 66; text: Cal.big(ask.here.standaloneMonthName(ask.shown.getMonth())) + " " + ask.shown.getFullYear(); color: Theme.ink; font.pixelSize: 15; font.weight: Font.DemiBold }
        Row { x: 12; y: 104; Repeater { model: 7; Text { required property int index; width: (board.width - 24) / 7; horizontalAlignment: Text.AlignHCenter; text: ask.here.dayName((ask.first + index) % 7, Locale.NarrowFormat).toUpperCase(); color: Theme.dim; font.pixelSize: 11; font.weight: Font.DemiBold } } }
        Grid {
            id: grid; x: 12; y: 126; columns: 7; activeFocusOnTab: true; Accessible.role: Accessible.Table; Accessible.name: ask.here.toString(Cal.day(ask.day), Locale.LongFormat)
            Keys.onLeftPressed: ask.step(-1); Keys.onRightPressed: ask.step(1); Keys.onUpPressed: ask.step(-7); Keys.onDownPressed: ask.step(7); Keys.onPressed: e => { if (e.key === Qt.Key_PageUp || e.key === Qt.Key_PageDown) { ask.step(e.key === Qt.Key_PageUp ? -28 : 28); e.accepted = true } }
            Keys.onReturnPressed: ask.save(); Keys.onEnterPressed: ask.save()
            Repeater {
                model: 42
                Item {
                    id: cell
                    required property int index
                    readonly property date date: Cal.shift(ask.start, index)
                    readonly property string key: Cal.iso(date)
                    readonly property bool on: key === ask.day
                    readonly property bool mine: date.getMonth() === ask.shown.getMonth()
                    width: (board.width - 24) / 7; height: 39
                    Rectangle { anchors.centerIn: parent; width: 35; height: 35; radius: 17.5; color: cell.on ? Theme.fill : over.containsMouse ? Qt.alpha(Theme.ink, .1) : "transparent"; border { width: cell.on && grid.activeFocus ? 2 : cell.key === Cal.iso(Widgets.now) && !cell.on ? 1 : 0; color: grid.activeFocus && cell.on ? Theme.ink : Qt.alpha(Theme.ink, .4) } }
                    Text { anchors.centerIn: parent; text: cell.date.getDate(); color: cell.on ? Theme.dark : Theme.ink; opacity: cell.mine || cell.on ? 1 : .4; font.pixelSize: 14; font.weight: cell.on ? Font.Bold : Font.Medium }
                    MouseArea { id: over; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { ask.day = cell.key; if (!cell.mine) ask.shown = new Date(cell.date.getFullYear(), cell.date.getMonth(), 1) } }
                }
            }
        }
        CalRound { x: parent.width - 80; y: 60; icon: "go-previous-symbolic"; tip: T.tr("Previous month"); onHit: ask.turn(-1) }
        CalRound { x: parent.width - 44; y: 60; icon: "go-next-symbolic"; tip: T.tr("Next month"); onHit: ask.turn(1) }
        Text { anchors { left: parent.left; leftMargin: 20; verticalCenter: ok.verticalCenter } width: ok.x - 30; text: Cal.big(ask.here.toString(Cal.day(ask.day), "ddd d MMM yyyy")); color: Theme.dim; font.pixelSize: 13; elide: Text.ElideRight }
        SetPill { id: ok; anchors { right: parent.right; bottom: parent.bottom; margins: 14 } text: T.tr("Done"); on: true; onHit: ask.save() }
    }
    Component.onCompleted: { name.text = Desk.data.title; name.input.forceActiveFocus(); name.input.selectAll() }
}
