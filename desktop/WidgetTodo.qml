import QtQuick
import "I18n.js" as T

// A short list of one's own. A click on the ring ticks it off, the line below takes a new one; thirty are the most.
Widget {
    id: me
    readonly property bool paper: look === "paper"
    readonly property color sheet: Theme.material.mix(Theme.solid, Theme.material.light(Theme.ink) > .5 ? Theme.ink : Theme.base, .42)
    readonly property color pen: paper ? Theme.textOn(sheet) : ink
    readonly property color soft: paper ? Qt.alpha(pen, .68) : dim
    readonly property color mark: paper ? pen : tint
    readonly property var items: sample && !it.items ? [[T.tr("Water the plants"), true], [T.tr("Call grandma"), false], [T.tr("Buy avocados"), false], [T.tr("Read twenty pages"), false]].map(i => ({ t: i[0], d: i[1] })) : it.items ?? []
    readonly property int open: items.filter(i => !i.d).length
    readonly property bool big: look === "count"
    readonly property int side: big ? size === "l" ? 170 : 124 : 0      // what the count takes on the left
    readonly property int hand: paper ? 21 : 14
    words: items.length ? T.tr("To do") + ", " + open + ": " + items.filter(i => !i.d).slice(0, 5).map(i => i.t).join(", ") : T.tr("Nothing to do")
    busy: field.activeFocus
    WidgetParts { id: parts; of: me; all: [["done", T.tr("What is done")]] }
    readonly property var shown: items.map((i, n) => Object.assign({ n: n }, i)).filter(i => !i.d || parts.has("done"))
    more: [...parts.entries, ...(items.some(i => i.d) && !sample ? [{ text: T.tr("Remove what is done"), icon: "edit-clear-all-symbolic", run: () => change({ items: items.filter(i => !i.d) }) }] : [])]
    function hit() { if (!sample) field.forceActiveFocus() }
    function set(n, what) { if (!sample) change({ items: items.map((i, k) => k === n ? Object.assign({}, i, what) : i) }) }
    function drop(n) { if (!sample) change({ items: items.filter((i, k) => k !== n) }) }
    function add() { const t = field.text.trim(); if (!t || items.length >= 30) return; change({ items: [...items, { t: t.slice(0, 120), d: false }] }); field.text = ""; Qt.callLater(() => list.positionViewAtEnd()) }

    Rectangle { visible: me.paper; anchors.fill: parent; radius: Theme.radius + 6; color: me.sheet; Grain { anchors.fill: parent; radius: parent.radius } }
    WidgetWord { id: head; x: 20; y: 21; text: T.tr("To do"); family: me.face(me.paper ? "hand" : "grotesk"); weight: me.weight(me.paper ? "hand" : "grotesk"); tall: me.paper ? 18 : 15; most: me.big ? me.side - 34 : parent.width - 80; color: me.pen; tight: me.paper ? 0 : -.02 }
    WidgetWord { anchors { right: parent.right; rightMargin: 20 } y: head.y; visible: me.items.length > 0 && !me.big; text: me.open || "✓"; like: "0"; family: me.face(me.paper ? "hand" : "grotesk"); weight: me.weight(me.paper ? "hand" : "grotesk"); tall: head.tall; color: me.mark }

    ListView {
        id: list; x: me.big ? me.side : 14; y: me.big ? 14 : 49; width: parent.width - x - (me.big ? 14 : 12); height: parent.height - y - (me.big ? 14 : 42); clip: true; spacing: me.big ? 6 : 0; model: me.shown; boundsBehavior: Flickable.StopAtBounds; interactive: contentHeight > height && !me.sample
        delegate: Item {
            id: row
            required property var modelData
            required property int index
            width: list.width; height: Math.max(me.big ? 44 : 28, name.implicitHeight + (me.big ? 14 : 8))
            Rectangle { visible: me.big; anchors.fill: parent; radius: Theme.radius; color: Qt.alpha(me.ink, .08) }
            HoverHandler { id: over; enabled: !me.sample }
            Accessible.role: Accessible.CheckBox; Accessible.name: modelData.t; Accessible.checkable: true; Accessible.checked: modelData.d; Accessible.onPressAction: me.set(modelData.n, { d: !modelData.d }); Accessible.onToggleAction: me.set(modelData.n, { d: !modelData.d })
            Rectangle {
                id: ring; x: me.big ? 13 : 5; y: me.big ? (row.height - height) / 2 : 5; width: 18; height: 18; radius: 9; color: row.modelData.d ? me.mark : "transparent"; border { width: row.modelData.d ? 0 : 1.6; color: Qt.alpha(me.pen, tick.containsMouse ? .9 : .45) }
                Text { visible: row.modelData.d; anchors.centerIn: parent; text: "✓"; color: Theme.textOn(me.mark); font.pixelSize: 12; font.weight: Font.Black }
                MouseArea { id: tick; anchors { fill: parent; margins: -5 } enabled: !me.sample; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: me.set(row.modelData.n, { d: !row.modelData.d }) }
            }
            Text { id: name; anchors { left: ring.right; leftMargin: 9; right: parent.right; rightMargin: away.visible ? me.big ? 34 : 24 : me.big ? 12 : 4; verticalCenter: ring.verticalCenter; verticalCenterOffset: (!me.big && implicitHeight > 28 ? (implicitHeight - 20) / 2 : 0) } text: row.modelData.t; color: row.modelData.d ? me.soft : me.pen; opacity: row.modelData.d ? .75 : 1; font { family: me.face(me.paper ? "hand" : "plain") || Qt.application.font.family; pixelSize: me.hand; strikeout: row.modelData.d; weight: Font.Medium } wrapMode: Text.Wrap; maximumLineCount: me.size === "s" ? 1 : 2; elide: Text.ElideRight; textFormat: Text.PlainText }
            Item { id: away; visible: over.hovered; anchors { right: parent.right; rightMargin: me.big ? 8 : 0; verticalCenter: ring.verticalCenter } width: 22; height: 22; Accessible.role: Accessible.Button; Accessible.name: T.tr("Remove"); Text { anchors.centerIn: parent; text: "×"; color: me.pen; opacity: out.containsMouse ? 1 : .6; font.pixelSize: 17 } MouseArea { id: out; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: me.drop(row.modelData.n) } }
        }
    }
    Text { visible: !me.items.length; x: me.big ? me.side + 6 : 20; y: me.big ? 21 : 52; width: parent.width - x - 20; text: T.tr("Nothing to do"); color: me.soft; font.family: me.face(me.paper ? "hand" : "plain"); font.pixelSize: me.hand; elide: Text.ElideRight }

    WidgetWord { visible: me.big; x: 20; y: 54; text: me.open; like: "0"; family: me.face("tall"); weight: me.weight("tall"); tall: Math.min(110, me.height - 134); most: me.side - 40; color: me.tint }
    CalRound { visible: me.big; x: 18; anchors { bottom: parent.bottom; bottomMargin: 18 } activeFocusOnTab: false; icon: "list-add-symbolic"; tip: T.tr("Something new"); onHit: if (!me.sample) field.forceActiveFocus() }
    Rectangle { visible: me.big && field.activeFocus; x: me.side; width: parent.width - x - 14; height: 44; radius: Theme.radius; anchors { bottom: parent.bottom; bottomMargin: 14 } color: Theme.material.mix(me.back, me.ink, .85); border { width: 1; color: me.tint } }
    Item {
        z: me.big && !field.activeFocus ? -1 : 0; opacity: !me.big || field.activeFocus ? 1 : 0; x: me.big ? me.side + 12 : 19; width: parent.width - x - (me.big ? 24 : 19); height: 26; anchors { bottom: parent.bottom; bottomMargin: me.big ? 23 : 11 }
        Rectangle { visible: !me.big; width: parent.width; height: 1; y: -4; color: Qt.alpha(me.pen, field.activeFocus ? .5 : .14) }
        Text { id: plus; x: 1; width: 16; horizontalAlignment: Text.AlignHCenter; anchors.verticalCenter: parent.verticalCenter; text: "+"; color: me.mark; font.pixelSize: 20; font.weight: Font.Medium }
        TextInput {
            id: field; anchors { left: plus.right; leftMargin: 11; right: parent.right; verticalCenter: parent.verticalCenter } color: me.pen; selectionColor: me.pen; selectedTextColor: me.paper ? me.sheet : me.back; font { family: me.face(me.paper ? "hand" : "plain") || Qt.application.font.family; pixelSize: me.hand } clip: true; maximumLength: 120; enabled: !me.sample; activeFocusOnTab: false; selectByMouse: activeFocus; Accessible.name: T.tr("Something new")
            onAccepted: me.add(); onActiveFocusChanged: if (!activeFocus) me.add(); Keys.onEscapePressed: e => { text = ""; e.accepted = false }
            Text { visible: !field.text && !field.activeFocus; width: parent.width; anchors.verticalCenter: parent.verticalCenter; text: me.items.length >= 30 ? T.tr("The list is full") : T.tr("Something new"); color: me.soft; font: field.font; elide: Text.ElideRight }
        }
        MouseArea { anchors.fill: parent; enabled: !me.sample && !field.activeFocus && !me.big; cursorShape: Qt.IBeamCursor; onClicked: field.forceActiveFocus() }
    }
}
