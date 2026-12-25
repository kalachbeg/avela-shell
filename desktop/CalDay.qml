import QtQuick
import "I18n.js" as T

// The chosen day: a line to write in, and its entries.
CalCard {
    id: card
    property string day
    signal details(string title)
    signal opened(var entry)
    readonly property var list: Cal.one
    onDayChanged: { Cal.chosen = day; rows.positionViewAtBeginning() }
    Component.onCompleted: Cal.chosen = day
    function type(letter) { field.input.forceActiveFocus(); if (letter) field.text += letter }
    function add() {      // a title and Enter is enough
        const t = field.text.trim(); if (!t) return
        field.text = ""; Cal.save({ title: t, start: day + "T00:00", allday: true })
    }
    Text { id: head; x: 18; y: 12; width: parent.width - 100; text: Cal.big(Qt.locale().toString(Cal.day(card.day), "dddd d. MMMM")); color: Theme.ink; font.pixelSize: 14; font.weight: Font.DemiBold; elide: Text.ElideRight }
    Text { anchors { right: parent.right; rightMargin: 18; baseline: head.baseline } text: card.list.length || ""; color: Theme.dim; font.pixelSize: 12; font.features: { "tnum": 1 } }
    SetField { id: field; x: 12; y: 40; width: parent.width - 24 - more.width - 8; icon: "list-add"; hint: T.tr("New entry"); input.maximumLength: 500; onAccepted: card.add() }
    CalChip { id: more; anchors { right: parent.right; rightMargin: 12; verticalCenter: field.verticalCenter } implicitHeight: 30; radius: 15; text: T.tr("Details"); onHit: { const t = field.text.trim(); field.text = ""; card.details(t) } }
    ListView {
        id: rows; anchors { left: parent.left; right: parent.right; leftMargin: 12; rightMargin: 12; top: field.bottom; topMargin: 10; bottom: parent.bottom; bottomMargin: back.visible ? 56 : 12 } clip: true; spacing: 6; boundsBehavior: Flickable.StopAtBounds
        model: card.list
        delegate: CalRow { width: rows.width; day: card.day; onOpened: card.opened(modelData) }
    }
    Column {
        anchors { horizontalCenter: rows.horizontalCenter; verticalCenter: rows.verticalCenter } visible: !card.list.length; spacing: 8
        Icon { anchors.horizontalCenter: parent.horizontalCenter; implicitSize: 30; name: "view-calendar"; opacity: .3 }
        Text { text: T.tr("Nothing planned"); color: Theme.soft; font.pixelSize: 13 }
    }
    Text { visible: Cal.bad.length > 0 && !back.visible; anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 12 } horizontalAlignment: Text.AlignHCenter; text: T.tr("Could not be read") + ": " + Cal.bad.join(", "); color: Theme.dim; font.pixelSize: 11; elide: Text.ElideRight; textFormat: Text.PlainText }
    Rectangle {
        id: back; visible: opacity > 0; opacity: Cal.back ? 1 : 0; anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 12 } height: 38; radius: 12; color: Qt.tint(Theme.base, Qt.alpha(Theme.ink, .18))
        Behavior on opacity { NumberAnimation { duration: 140 } }
        Accessible.role: Accessible.AlertMessage; Accessible.name: said.text
        Text { id: said; anchors { left: parent.left; leftMargin: 14; right: undo.left; rightMargin: 8; verticalCenter: parent.verticalCenter } text: T.tr("Removed") + ": " + Cal.gone; color: Theme.ink; font.pixelSize: 12; elide: Text.ElideRight; textFormat: Text.PlainText }
        CalChip { id: undo; anchors { right: parent.right; rightMargin: 7; verticalCenter: parent.verticalCenter } text: T.tr("Undo"); onHit: Cal.undo() }
    }
}
