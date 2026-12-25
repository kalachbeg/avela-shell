import QtQuick
import QtQuick.Layouts
import "I18n.js" as T

// Ready sets, and a colour of its own for each part. A part without one follows the main colour.
ColumnLayout {
    id: f
    readonly property var st: Colours.st
    readonly property var own: st.parts ?? {}
    property real sat: .3
    onOwnChanged: look()
    spacing: 14
    Component.onCompleted: { look(); Colours.refresh() }
    Connections { target: Colours; function onRead() { f.look() } }
    function look() { const c = Object.values(own).map(x => Qt.color(x).hslSaturation); if (c.length) sat = c.some(x => x > .42) ? .55 : .3 }
    function strength(v) {      // of all own colours at once
        sat = v; const all = {}
        for (const k in own) if (Qt.color(own[k]).hslHue >= 0) all[k] = Qt.hsla(Qt.color(own[k]).hslHue, v, .7, 1).toString()
        if (Object.keys(all).length) Colours.part(all)
    }

    Text { text: T.tr("Ready sets"); color: Theme.dim; font.pixelSize: 14 }
    GridLayout {
        Layout.fillWidth: true; columns: 2; columnSpacing: 8; rowSpacing: 8; uniformCellWidths: true
        Repeater {
            model: f.st.sets ?? []
            Rectangle {
                id: ready
                required property var modelData
                readonly property bool on: f.st.set === modelData.name
                Layout.fillWidth: true; implicitHeight: 42; radius: 12; color: on ? Qt.alpha(Theme.fill, .32) : area.containsMouse ? Qt.alpha(Theme.ink, .08) : Qt.alpha(Theme.ink, .04); border { width: activeFocus ? 2 : 0; color: Theme.ink }
                activeFocusOnTab: true; Accessible.role: Accessible.RadioButton; Accessible.name: T.tr(modelData.name); Accessible.checkable: true; Accessible.checked: on; Accessible.focusable: true
                Accessible.onPressAction: press()
                Keys.onSpacePressed: press(); Keys.onReturnPressed: press(); Keys.onEnterPressed: press()
                function press() { if (!on) Colours.pickSet(modelData) }
                Text { x: 14; width: dots.x - 20; anchors.verticalCenter: parent.verticalCenter; text: T.tr(ready.modelData.name); elide: Text.ElideRight; color: Theme.ink; font.pixelSize: 13; font.weight: ready.on ? Font.DemiBold : Font.Normal }
                Row {
                    id: dots; anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter } spacing: 4
                    Repeater { model: [ready.modelData.accent, ready.modelData.shown.folders, ready.modelData.shown.text, ready.modelData.shown.terminal, ready.modelData.shown.surface]; Rectangle { required property string modelData; width: 16; height: 16; radius: 8; color: modelData } }
                }
                MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: ready.press() }
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true; Layout.topMargin: 6; spacing: 6
        Text { text: T.tr("Parts"); color: Theme.dim; font.pixelSize: 14; Layout.fillWidth: true; elide: Text.ElideRight }
        SetChoice { model: [[.3, T.tr("Matte")], [.55, T.tr("Vivid")]]; value: f.sat; onPick: v => f.strength(v) }
        SetPill { text: T.tr("Reset"); usable: Object.keys(f.own).length > 0; onHit: Colours.reset() }
    }
    Repeater {
        model: [["folders", "Folders"], ["icons", "Icons"], ["text", "Text"], ["terminal", "Terminal"], ["surface", "Windows and menus"]]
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
            Rectangle { implicitWidth: 22; implicitHeight: 22; radius: 11; color: drag.pressed ? Qt.hsla(part.hue, f.sat, .7, 1) : part.shown }
            Text { text: T.tr(part.modelData[1]); color: Theme.ink; font.pixelSize: 14; Layout.preferredWidth: 148; elide: Text.ElideRight }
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
