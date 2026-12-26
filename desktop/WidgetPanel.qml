import QtQuick
import QtQuick.Layouts
import "I18n.js" as T

// Beside the widget that is chosen while they are arranged: everything about it, in one place.
Item {
    id: me
    required property Item board
    readonly property var it: Widgets.find(Widgets.chosen)
    readonly property rect at: board.places[Widgets.chosen] ?? Qt.rect(0, 0, 0, 0)
    property var last: it         // stays while the panel goes
    onItChanged: if (it) last = it
    function take() { choices.nextItemInFocusChain(true)?.forceActiveFocus() }
    FocusScope {
        id: box
        width: 348; height: Math.min(parent.height - 208, inside.implicitHeight + 34)
        // to the side with room, else below or above; it never covers the widget when that can be helped
        readonly property real gap: 24
        readonly property bool east: me.at.x + me.at.width + gap + width < me.width - 12
        readonly property bool west: me.at.x - gap - width > 12
        readonly property bool beside: east || west
        x: east ? me.at.x + me.at.width + gap : west ? me.at.x - gap - width : Math.max(12, Math.min(me.width - width - 12, me.at.x + me.at.width / 2 - width / 2))
        y: Math.max(124, Math.min(me.height - height - 84, beside ? me.at.y + me.at.height / 2 - height / 2 : me.at.y + me.at.height + gap + height < me.height - 84 ? me.at.y + me.at.height + gap : me.at.y - gap - height))
        Behavior on x { Glide {} }
        Behavior on y { Glide {} }
        opacity: 0; Component.onCompleted: opacity = 1; Behavior on opacity { Glide { duration: Theme.quick } }
        Accessible.role: Accessible.Dialog; Accessible.name: title.text
        Keys.onEscapePressed: { const f = me.board.frameOf(Widgets.chosen); Widgets.chosen = ""; if (f) f.forceActiveFocus() }
        Glass { anchors.fill: parent; backdrop: me.board.picture; follow: Qt.point(box.x, box.y); radius: Theme.radius + 4; tint: Qt.alpha(Theme.base, .93) }
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.LeftButton | Qt.RightButton; onWheel: e => e.accepted = true }
        Flickable {
            anchors { fill: parent; margins: 17 } contentHeight: inside.implicitHeight; clip: contentHeight > height; boundsBehavior: Flickable.StopAtBounds; interactive: contentHeight > height
            ColumnLayout {
                id: inside; width: parent.width; spacing: 15
                RowLayout {
                    spacing: 10
                    Icon { implicitSize: 26; name: Widgets.kind(me.last?.kind)?.icon ?? "" }
                    Text { id: title; Layout.fillWidth: true; text: Widgets.kind(me.last?.kind)?.name ?? ""; color: Theme.ink; font.pixelSize: 16; font.weight: Font.DemiBold; elide: Text.ElideRight }
                    CalRound { icon: "edit-copy-symbolic"; tip: T.tr("Duplicate"); onHit: Widgets.copy(Widgets.chosen) }
                    CalRound { icon: "edit-delete-symbolic"; tip: T.tr("Remove"); onHit: Widgets.remove(Widgets.chosen) }
                }
                WidgetChoices { id: choices; Layout.fillWidth: true; it: me.last ?? ({ kind: "clock", look: "thin", size: "m" }); onPick: what => Widgets.change(Widgets.chosen, what) }
                // what only this kind has, as in its menu
                Flow {
                    Layout.fillWidth: true; spacing: 6; visible: own.count > 0
                    Repeater { id: own; model: (me.board.frameOf(Widgets.chosen)?.body?.more ?? []).filter(o => o); SetPill { required property var modelData; text: modelData.text; on: modelData.on === true; onHit: modelData.run() } }
                }
            }
        }
    }
}
