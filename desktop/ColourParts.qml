import QtQuick
import QtQuick.Layouts
import "I18n.js" as T

// A colour of its own for each part. A part without one follows the main colour.
SetCard {
    id: f
    icon: "configure"; title: T.tr("Colour of each part"); sub: T.tr("A part without its own colour follows the main one")
    readonly property var st: Colours.st
    readonly property var own: st.parts ?? {}
    property real sat: .3
    onOwnChanged: look()
    Component.onCompleted: { look(); Colours.refresh() }
    Connections { target: Colours; function onRead() { f.look() } }
    function look() { const c = Object.values(own).map(x => Qt.color(x).hslSaturation); if (c.length) sat = c.some(x => x > .42) ? .55 : .3 }
    function strength(v) {      // of all own colours at once
        sat = v; const all = {}
        for (const k in own) if (Qt.color(own[k]).hslHue >= 0) all[k] = Qt.hsla(Qt.color(own[k]).hslHue, v, .7, 1).toString()
        if (Object.keys(all).length) Colours.part(all)
    }

    SetLine {
        text: T.tr("Strength"); sub: T.tr("Of all colours you choose below")
        SetChoice { model: [[.3, T.tr("Matte")], [.55, T.tr("Vivid")]]; value: f.sat; onPick: v => f.strength(v) }
        SetPill { text: T.tr("Reset"); usable: Object.keys(f.own).length > 0; onHit: Colours.reset() }
    }
    Repeater {
        model: [["folders", "Folders", "folder"], ["icons", "Icons", "preferences-desktop-icons"], ["text", "Text", "preferences-desktop-font"], ["terminal", "Terminal", "utilities-terminal"], ["surface", "Windows and menus", "preferences-system-windows"]]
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
            Layout.fillWidth: true; spacing: 10
            Icon { implicitSize: 24; name: part.modelData[2]; Layout.rightMargin: 2 }
            Rectangle { implicitWidth: 18; implicitHeight: 18; radius: 9; color: drag.pressed ? Qt.hsla(part.hue, f.sat, .7, 1) : part.shown }
            Text { text: T.tr(part.modelData[1]); color: Theme.ink; font.pixelSize: 14; Layout.preferredWidth: f.width > 560 ? 148 : 92; elide: Text.ElideRight }
            Rectangle {
                id: hues; Layout.fillWidth: true; implicitHeight: 20; radius: 10; opacity: part.follows && !drag.pressed && !activeFocus && !drag.containsMouse ? .4 : 1; border { width: activeFocus ? 2 : 0; color: Theme.ink }
                Behavior on opacity { NumberAnimation { duration: 120 } }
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
            SetPill { text: T.tr("Follows"); choice: true; on: part.follows; onHit: { const c = {}; c[part.key] = "follow"; Colours.part(c) } }
        }
    }
}
