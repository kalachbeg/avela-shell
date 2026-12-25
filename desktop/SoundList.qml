import QtQuick
import QtQuick.Layouts
import Quickshell
import "I18n.js" as T

// The programs with a volume of their own. In the control panel one line for each, in the settings (wide) with more to choose.
Column {
    id: list
    property bool wide: false
    property var kinds: [true, false]      // plays, records
    readonly property var keys: kinds.reduce((all, out) => [...all, ...Streams.order.filter(k => Streams.known[k]?.out === out)], [])
    readonly property int count: keys.length
    property bool on: visible
    property bool counted: false
    function follow(v) { if (v !== counted) { counted = v; Streams.watchers += v ? 1 : -1 } }
    onOnChanged: follow(on)
    Component.onCompleted: follow(on)
    Component.onDestruction: follow(false)
    spacing: wide ? 14 : 8

    component Arrow: Item {
        id: arrow; property bool open: false; property string name; signal hit()
        implicitWidth: 24; implicitHeight: 24; activeFocusOnTab: true; Accessible.role: Accessible.Button; Accessible.name: name; Accessible.focusable: true; Accessible.onPressAction: hit()
        Keys.onSpacePressed: hit(); Keys.onReturnPressed: hit(); Keys.onEnterPressed: hit()
        Rectangle { anchors.fill: parent; radius: 12; color: Qt.alpha(Theme.ink, near.containsMouse ? .14 : 0); border { width: arrow.activeFocus ? 2 : 0; color: Theme.ink } }
        Icon { anchors.centerIn: parent; implicitSize: 12; name: "go-down-symbolic"; opacity: .7; rotation: arrow.open ? 180 : 0; Behavior on rotation { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } } }
        MouseArea { id: near; anchors.fill: parent; hoverEnabled: true; onClicked: arrow.hit() }
    }
    component Fold: Item {      // what unfolds below a row
        id: fold; property bool open: false; default property alias content: inner.data
        width: parent.width; height: open ? inner.implicitHeight + 6 : 0; visible: height > 0; clip: true
        Behavior on height { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
        ColumnLayout { id: inner; y: 6; width: parent.width; spacing: list.wide ? 8 : 6 }
    }
    component Volume: SetSlide {
        property bool out: true
        Layout.preferredHeight: list.wide ? 36 : 32; clickable: true; soft: true
        icon: out ? muted || value < .005 ? "audio-volume-muted" : value < .34 ? "audio-volume-low" : value < .67 ? "audio-volume-medium" : "audio-volume-high" : muted ? "microphone-sensitivity-muted" : "microphone-sensitivity-high"
    }

    Repeater {
        model: ScriptModel { values: list.keys }
        Column {
            id: row
            required property string modelData
            readonly property var me: Streams.known[modelData] ?? Streams.blank
            readonly property bool here: me.streams.length > 0
            readonly property bool several: me.streams.length > 1
            property real last: 0      // kept while the program is silent for a moment
            property bool lastMuted: false
            readonly property real volume: here ? Streams.level(me) : last
            onVolumeChanged: if (here) last = volume
            readonly property bool muted: here ? Streams.silent(me) : lastMuted
            onMutedChanged: if (here) lastMuted = muted
            readonly property var device: list.wide && me.out && here ? Streams.device(me) : null
            property bool open: false      // its streams one by one
            property bool choosing: false      // its device
            width: list.width; opacity: here ? 1 : .45; Behavior on opacity { NumberAnimation { duration: 200 } }
            Accessible.role: Accessible.ListItem; Accessible.name: me.title
            RowLayout {
                width: parent.width; spacing: list.wide ? 12 : 9
                Icon { implicitSize: list.wide ? 28 : 24; name: row.me.icon }
                RowLayout {
                    spacing: 2; Layout.fillWidth: false; Layout.preferredWidth: list.wide ? Math.min(210, list.width * .28) : 96
                    ColumnLayout {
                        spacing: 0; Layout.fillWidth: true
                        Text { Layout.fillWidth: true; text: row.me.title; color: Theme.ink; font.pixelSize: list.wide ? 13 : 12; wrapMode: list.wide ? Text.NoWrap : Text.Wrap; maximumLineCount: list.wide ? 1 : 2; lineHeight: list.wide ? 1 : .95; elide: Text.ElideRight; textFormat: Text.PlainText }
                        Text { Layout.fillWidth: true; visible: list.wide && text !== ""; text: !row.here ? T.tr("Silent now") : row.several ? row.me.streams.length + " " + T.tr("sounds") : row.me.streams[0].what; color: Theme.dim; font.pixelSize: 11; elide: Text.ElideRight; textFormat: Text.PlainText }
                    }
                    Arrow { visible: row.several || row.open; open: row.open; name: row.me.title + ": " + T.tr("Each sound by itself"); onHit: row.open = !row.open }
                }
                Volume { out: row.me.out; name: row.me.title; value: row.volume; muted: row.muted; onMoved: v => Streams.set(row.me, v); onIconClicked: Streams.mute(row.me); onHeldChanged: Streams.held = held ? row.modelData : "" }
                SetPill { visible: list.wide && row.me.out && Sound.devices.filter(d => d.isSink).length > 1; Layout.preferredWidth: 118; text: T.tr("Device"); on: row.choosing; usable: row.here; Accessible.name: row.me.title + ": " + T.tr("Device"); onHit: { row.choosing = !row.choosing; Streams.ask() } }
            }
            Fold { open: row.open && row.several
                Repeater {
                    model: ScriptModel { values: row.me.streams; objectProp: "id" }
                    RowLayout {
                        id: one
                        required property var modelData
                        required property int index
                        readonly property var au: modelData.node?.audio ?? null
                        Layout.fillWidth: true; Layout.leftMargin: list.wide ? 40 : 33; spacing: list.wide ? 12 : 9
                        Text { id: its; Layout.fillWidth: false; Layout.preferredWidth: list.wide ? Math.min(210, list.width * .28) : 96; text: one.modelData.what || T.tr("Sound") + " " + (one.index + 1); color: Theme.dim; font.pixelSize: 11; elide: Text.ElideRight; textFormat: Text.PlainText }
                        Volume { Layout.preferredHeight: list.wide ? 32 : 28; out: row.me.out; name: its.text; value: one.au?.volume ?? 0; muted: one.au?.muted ?? false; onMoved: v => Sound.set(one.au, v); onIconClicked: if (one.au) one.au.muted = !one.au.muted; onHeldChanged: Streams.held = held ? row.modelData : "" }
                    }
                }
            }
            Fold { open: row.choosing && row.here
                SetRow { Layout.leftMargin: 40; icon: "audio-card"; text: T.tr("Automatic"); sub: T.tr("Goes along with the chosen device"); on: !Streams.bound(row.me); Accessible.name: row.me.title + ": " + text; onHit: Streams.send(row.me, null) }
                Repeater {
                    model: ScriptModel { values: Sound.devices.filter(d => d.isSink) }
                    SetRow { required property var modelData; readonly property var what: Sound.about(modelData); Layout.leftMargin: 40; icon: what[2]; text: what[0]; sub: what[1]; on: Streams.bound(row.me) && row.device === modelData; Accessible.name: row.me.title + ": " + text; onHit: Streams.send(row.me, modelData) }
                }
            }
        }
    }
}
