import QtQuick
import "I18n.js" as T

// The date in large, and what comes next.
Rectangle {
    id: card
    property date now
    signal opened(string day)
    readonly property var here: Qt.locale()
    // what is over is no longer next
    readonly property var next: { const t = Cal.iso(now) + "T" + String(now.getHours()).padStart(2, "0") + ":" + String(now.getMinutes()).padStart(2, "0"); return Cal.soon.find(e => !e.done && (e.allday ? e.last >= t.slice(0, 10) : e.end >= t)) ?? null }
    radius: 16; color: Theme.fill
    Text { x: 18; y: 14; text: Cal.big(card.here.dayName(card.now.getDay())); color: Theme.dark; font.pixelSize: 15; font.weight: Font.DemiBold }
    Text { id: num; x: 15; y: 26; text: card.now.getDate(); color: Theme.dark; font.pixelSize: 68; font.weight: Font.Light; font.letterSpacing: -2; font.features: { "tnum": 0 } }
    Text { x: 18; anchors { bottom: parent.bottom; bottomMargin: 14 } text: Cal.big(card.here.standaloneMonthName(card.now.getMonth())) + " " + card.now.getFullYear(); color: Theme.dark; opacity: .8; font.pixelSize: 13 }
    Rectangle {
        id: tile
        anchors { right: parent.right; top: parent.top; bottom: parent.bottom; margins: 10 } width: 132; radius: 12; color: Theme.base
        activeFocusOnTab: !!card.next; border { width: activeFocus ? 2 : 0; color: Theme.ink }
        Accessible.role: card.next ? Accessible.Button : Accessible.StaticText; Accessible.name: card.next ? T.tr("Next") + ": " + card.next.title + ", " + when.text : none.text; Accessible.onPressAction: go()
        function go() { if (card.next) card.opened(card.next.first < Cal.iso(card.now) ? Cal.iso(card.now) : card.next.first) }
        Keys.onSpacePressed: go(); Keys.onReturnPressed: go(); Keys.onEnterPressed: go()
        Rectangle { anchors.fill: parent; radius: 12; color: Theme.ink; opacity: area.containsMouse && card.next ? .08 : 0; Behavior on opacity { NumberAnimation { duration: 120 } } }
        Column {
            visible: !!card.next; x: 12; y: 11; width: parent.width - 24; spacing: 3
            Row { spacing: 6
                Rectangle { width: 8; height: 8; radius: 4; anchors.verticalCenter: parent.verticalCenter; color: Cal.shade(card.next?.colour ?? "") }
                Text { text: T.tr("Next"); color: Theme.dim; font.pixelSize: 11; font.weight: Font.DemiBold } }
            Text { width: parent.width; text: card.next?.title || T.tr("Untitled"); color: Theme.ink; font.pixelSize: 14; font.weight: Font.DemiBold; wrapMode: Text.Wrap; maximumLineCount: card.next?.allday ? 3 : 2; elide: Text.ElideRight; textFormat: Text.PlainText; lineHeight: .95 }
        }
        Column {
            id: when; visible: !!card.next; anchors { left: parent.left; leftMargin: 12; right: parent.right; rightMargin: 8; bottom: parent.bottom; bottomMargin: 10 }
            readonly property string text: card.next ? Cal.near(card.next.first) + " " + Cal.time(card.next, card.next.first) : ""
            Text { width: parent.width; text: card.next ? Cal.near(card.next.first) : ""; color: Theme.dim; font.pixelSize: 11; elide: Text.ElideRight }
            Text { width: parent.width; visible: !card.next?.allday; text: card.next ? Cal.time(card.next, card.next.first) : ""; color: Theme.dim; font.pixelSize: 11; elide: Text.ElideRight; font.features: { "tnum": 1 } }
        }
        Column {
            visible: !card.next; anchors.centerIn: parent; width: parent.width - 20; spacing: 6
            Icon { anchors.horizontalCenter: parent.horizontalCenter; implicitSize: 24; name: "checkmark"; opacity: .6 }
            Text { id: none; width: parent.width; text: T.tr("Nothing planned"); color: Theme.dim; font.pixelSize: 12; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.Wrap }
        }
        MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; onClicked: tile.go() }
    }
}
