import QtQuick
import QtQuick.Layouts
import "I18n.js" as T

// Under the tiles of the control panel: how long, or how much is left.
Rectangle {
    id: card
    readonly property bool open: Focus.asked || Focus.on
    property bool counted: false
    property bool shown: visible      // the panel is there
    property bool moves: false        // changes unfold instead of just being there
    readonly property real whole: (Focus.on ? run.implicitHeight : pick.implicitHeight) + 24
    function count() { const on = shown && open && Focus.on; if (on !== counted) { counted = on; Focus.near += on ? 1 : -1 } }
    onShownChanged: count()
    Component.onDestruction: if (counted) Focus.near--
    Connections { target: Focus; function onOnChanged() { card.count() } }
    visible: implicitHeight > 0; Layout.fillWidth: true; Layout.topMargin: -10 * (1 - Math.min(1, implicitHeight / whole)); implicitHeight: open ? whole : 0; opacity: open ? 1 : 0; clip: true; radius: 16; color: Qt.alpha(Theme.ink, .12)
    Behavior on implicitHeight { enabled: card.moves; Glide {} }
    Behavior on opacity { enabled: card.moves; Glide { duration: Theme.quick } }
    component Key: SetPill { implicitHeight: 28; radius: 14 }

    RowLayout {
        id: run; visible: Focus.on; x: 12; y: 12; width: parent.width - 24; spacing: 14
        FocusDial { Layout.preferredWidth: 64; Layout.preferredHeight: 64; thick: 5 }
        ColumnLayout {
            Layout.fillWidth: true; spacing: 0
            Text { text: Focus.clock; color: Theme.ink; font.pixelSize: 24; font.weight: Font.DemiBold; font.features: { "tnum": 1 } }
            Text { Layout.fillWidth: true; text: T.tr(!Focus.quiet ? "Break" : Focus.done < .35 ? "The avocado is still hard" : Focus.done < .8 ? "It is getting softer" : "Nearly ripe"); color: Theme.dim; font.pixelSize: 12; elide: Text.ElideRight }
        }
        Key { text: T.tr("End"); onHit: Focus.stop() }
    }
    ColumnLayout {
        id: pick; visible: !Focus.on; x: 12; y: 12; width: parent.width - 24; spacing: 10
        RowLayout {
            Layout.fillWidth: true; spacing: 6
            Key { text: "25 " + T.tr("min"); onHit: Focus.start(25) }
            Key { text: "50 " + T.tr("min"); onHit: Focus.start(50) }
            Item { Layout.fillWidth: true }
            Key { implicitWidth: 28; text: "–"; Accessible.name: T.tr("Shorter"); usable: Focus.own > 5; onHit: Focus.set("own", Math.max(5, Focus.own - 5)) }
            Key { implicitWidth: 74; text: Focus.own + " " + T.tr("min"); onHit: Focus.start(Focus.own) }
            Key { implicitWidth: 28; text: "+"; Accessible.name: T.tr("Longer"); usable: Focus.own < 180; onHit: Focus.set("own", Math.min(180, Focus.own + 5)) }
        }
        Text { Layout.fillWidth: true; leftPadding: 4; text: Focus.minutes ? T.tr("Today") + ": " + Focus.minutes + " " + T.tr("min") : T.tr("Messages wait until the time is over."); color: Theme.dim; font.pixelSize: 11; elide: Text.ElideRight }
    }
}
