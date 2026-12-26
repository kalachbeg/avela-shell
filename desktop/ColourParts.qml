import QtQuick
import QtQuick.Layouts
import "I18n.js" as T

// For those who want it: another colour of the picture as the main one, or a colour of its own for a part. Closed until asked for.
SetCard {
    id: f
    readonly property var st: Colours.st
    readonly property var own: st.parts ?? {}
    readonly property int count: Object.keys(own).length
    property bool open: false
    property real sat: .3
    icon: "configure"; title: T.tr("Fine tuning"); sub: count === 1 ? T.tr("One part has a colour of its own") : count ? T.tr("%1 parts have a colour of their own").replace("%1", count) : T.tr("A colour of its own for single parts")
    corner: [ SetPill { visible: f.count > 0; text: T.tr("Match again"); on: true; onHit: Colours.reset() }, SetPill { visible: f.count === 0 && Object.keys(f.st.own ?? {}).length > 0; text: T.tr("Bring my own colours back"); onHit: Colours.mine() }, SetPill { text: f.open ? T.tr("Hide") : T.tr("Show"); onHit: f.open = !f.open } ]
    onLitChanged: if (lit) open = true
    onOwnChanged: look()
    Component.onCompleted: look()
    function look() { const c = Object.values(own).map(x => Qt.color(x).hslSaturation); if (c.length) sat = c.some(x => x > .42) ? .55 : .3 }
    function strength(v) {      // of all own colours at once
        sat = v; const all = {}
        for (const k in own) if (Qt.color(own[k]).hslHue >= 0) all[k] = Qt.hsla(Qt.color(own[k]).hslHue, v, .7, 1).toString()
        if (Object.keys(all).length) Colours.part(all)
    }

    SetLine {
        visible: f.open && Colours.matching && f.st.colors.length > 1; text: T.tr("Main colour"); sub: T.tr("What stands out in the picture")
        Repeater {
            model: visible ? f.st.colors : []
            Rectangle {
                id: tone
                required property string modelData
                required property int index
                readonly property bool on: f.st.pick === index
                implicitWidth: 34; implicitHeight: 34; radius: 17; color: "transparent"; border { width: on || activeFocus ? 2 : 0; color: activeFocus ? Theme.ink : modelData }
                activeFocusOnTab: true; Accessible.role: Accessible.RadioButton; Accessible.name: T.tr("Main colour") + " " + (index + 1); Accessible.checkable: true; Accessible.checked: on; Accessible.focusable: true; Accessible.onPressAction: pick()
                Keys.onSpacePressed: pick(); Keys.onReturnPressed: pick(); Keys.onEnterPressed: pick()
                function pick() { if (!on) Colours.main(index) }
                Rectangle { anchors.centerIn: parent; width: 24; height: 24; radius: 12; color: tone.modelData }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: tone.pick() }
            }
        }
    }
    Repeater {
        model: [["folders", "Folders", "folder"], ["icons", "Icons", "preferences-desktop-icons"], ["surface", "Windows and menus", "preferences-system-windows"], ["terminal", "Terminal", "utilities-terminal"], ["text", "Text", "preferences-desktop-font"]]
        RowLayout {
            id: part
            required property var modelData
            readonly property string key: modelData[0]
            readonly property bool follows: !f.own[key]
            readonly property color shown: f.own[key] ?? f.st.follow?.[key] ?? Theme.accent
            property real hue: 0
            onShownChanged: place()
            Component.onCompleted: place()
            function place() { if (!drag.pressed && shown.hslHue >= 0) hue = shown.hslHue }
            function choose() { const c = {}; c[key] = Qt.hsla(hue, f.sat, .7, 1).toString(); Colours.part(c) }
            visible: f.open; Layout.fillWidth: true; spacing: 10
            Icon { implicitSize: 24; name: part.modelData[2]; Layout.rightMargin: 2 }
            Rectangle { implicitWidth: 18; implicitHeight: 18; radius: 9; color: drag.pressed ? Qt.hsla(part.hue, f.sat, .7, 1) : part.shown; border { width: 1; color: Theme.line } }
            Text { text: T.tr(part.modelData[1]); color: Theme.ink; font.pixelSize: 14; Layout.preferredWidth: f.width > 560 ? 148 : 92; elide: Text.ElideRight }
            Rectangle {
                id: hues; Layout.fillWidth: true; implicitHeight: 20; radius: 10; opacity: part.follows && !drag.pressed && !activeFocus && !drag.containsMouse ? .4 : 1; border { width: activeFocus ? 2 : 0; color: Theme.ink }
                Behavior on opacity { Glide { duration: Theme.quick } }
                activeFocusOnTab: true; Accessible.role: Accessible.Slider; Accessible.name: T.tr(part.modelData[1]); Accessible.focusable: true
                function step(d) { part.hue = Math.max(0, Math.min(.999, part.hue + d)); part.choose() }
                Keys.onLeftPressed: step(-.02); Keys.onRightPressed: step(.02)
                gradient: Gradient { orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: Qt.hsla(0, f.sat, .7, 1) } GradientStop { position: .17; color: Qt.hsla(.17, f.sat, .7, 1) } GradientStop { position: .33; color: Qt.hsla(.33, f.sat, .7, 1) }
                    GradientStop { position: .5; color: Qt.hsla(.5, f.sat, .7, 1) } GradientStop { position: .67; color: Qt.hsla(.67, f.sat, .7, 1) } GradientStop { position: .83; color: Qt.hsla(.83, f.sat, .7, 1) } GradientStop { position: 1; color: Qt.hsla(1, f.sat, .7, 1) } }
                Rectangle { visible: !part.follows || drag.pressed; x: part.hue * (parent.width - width); anchors.verticalCenter: parent.verticalCenter; width: 26; height: 26; radius: 13; color: Qt.hsla(part.hue, f.sat, .7, 1); border { width: 3; color: Theme.ink } }
                MouseArea { id: drag; anchors.fill: parent; anchors.margins: -4; hoverEnabled: true; preventStealing: true; cursorShape: Qt.PointingHandCursor
                    function at(x) { part.hue = Math.max(0, Math.min(.999, (x - 17) / (hues.width - 26))) }
                    onPressed: e => at(e.x); onPositionChanged: e => { if (pressed) at(e.x) } onReleased: part.choose() }
            }
            SetPill { text: T.tr("Matches"); choice: true; on: part.follows; onHit: { const c = {}; c[part.key] = "follow"; Colours.part(c) } }
        }
    }
    SetLine {
        visible: f.open && f.count > 0; text: T.tr("Strength"); sub: T.tr("Of the colours you chose yourself")
        SetChoice { model: [[.3, T.tr("Matte")], [.55, T.tr("Vivid")]]; value: f.sat; onPick: v => f.strength(v) }
    }
}
