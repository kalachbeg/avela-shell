import QtQuick
import QtQuick.Layouts
import "I18n.js" as T

// Ready colours, one of your own, or those of the wallpaper. The colour engine paints the desktop at once, the latest click wins.
ColumnLayout {
    id: f
    readonly property var st: Colours.st
    property real hue: .25
    property real sat: .3
    spacing: 16
    Component.onCompleted: { look(); Colours.refresh() }
    Connections { target: Colours; function onRead() { f.look() } }
    function look() { if (drag.pressed || !st.mode) return; const c = Qt.color(st.custom); if (c.hslHue >= 0) hue = c.hslHue; sat = c.hslSaturation > .42 ? .55 : .3 }
    function own() { const c = Qt.hsla(hue, sat, .7, 1).toString(); Colours.choose("custom", c, { custom: c, accent: c }) }

    GridLayout {
        Layout.fillWidth: true; Layout.preferredHeight: 158; columns: 5; columnSpacing: 6; rowSpacing: 6; uniformCellWidths: true
        Accessible.role: Accessible.Grouping; Accessible.name: T.tr("Palette")
        Repeater {
            model: f.st.palette
            Rectangle {
                id: sw
                required property var modelData
                readonly property bool on: f.st.mode === "palette" && Qt.colorEqual(f.st.lastPalette ?? "#000001", modelData[0])
                Layout.fillWidth: true; implicitHeight: 76; radius: 18; color: Qt.alpha(on ? modelData[0] : Theme.ink, on ? .16 : over.containsMouse ? .07 : 0); border { width: activeFocus ? 2 : on ? 1 : 0; color: activeFocus ? Theme.ink : Qt.alpha(modelData[0], .7) }
                Behavior on color { ColorAnimation { duration: 140 } }
                activeFocusOnTab: true; Accessible.role: Accessible.RadioButton; Accessible.name: T.tr(modelData[1]); Accessible.checkable: true; Accessible.checked: on; Accessible.focusable: true; Accessible.onPressAction: pick()
                Keys.onSpacePressed: pick(); Keys.onReturnPressed: pick(); Keys.onEnterPressed: pick()
                Keys.onRightPressed: nextItemInFocusChain().forceActiveFocus(); Keys.onLeftPressed: e => { if (e.modifiers & Qt.AltModifier) e.accepted = false; else nextItemInFocusChain(false).forceActiveFocus() }
                function pick() { if (!on) Colours.choose("palette", modelData[0], { lastPalette: modelData[0], accent: modelData[0] }) }
                Rectangle { anchors.horizontalCenter: parent.horizontalCenter; y: 10; width: 36; height: 36; radius: 18; color: sw.modelData[0]; scale: sw.on ? 1.06 : over.pressed ? .92 : 1; Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutBack } }
                    Icon { anchors.centerIn: parent; implicitSize: 18; name: "checkmark-symbolic"; dark: true; visible: sw.on } }
                Text { anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 8 } width: parent.width - 6; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; text: T.tr(sw.modelData[1]); color: sw.on ? Theme.ink : Theme.dim; font.pixelSize: 12 }
                MouseArea { id: over; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: sw.pick() }
            }
        }
    }
    RowLayout {
        spacing: 12; Layout.fillWidth: true
        Text { text: T.tr("Own colour"); color: f.st.mode === "custom" ? Theme.ink : Theme.dim; font.pixelSize: 13; font.weight: Font.DemiBold; Layout.preferredWidth: 112; elide: Text.ElideRight }
        Rectangle {
            id: hues; Layout.fillWidth: true; implicitHeight: 20; radius: 10; border { width: activeFocus ? 2 : 0; color: Theme.ink }
            activeFocusOnTab: true; Accessible.role: Accessible.Slider; Accessible.name: T.tr("Own colour"); Accessible.focusable: true
            function step(d) { f.hue = Math.max(0, Math.min(.999, f.hue + d)); f.own() }
            Keys.onLeftPressed: e => { if (e.modifiers & Qt.AltModifier) e.accepted = false; else step(-.02) } Keys.onRightPressed: e => { if (e.modifiers & Qt.AltModifier) e.accepted = false; else step(.02) }
            gradient: Gradient { orientation: Gradient.Horizontal
                GradientStop { position: 0; color: Qt.hsla(0, f.sat, .7, 1) } GradientStop { position: .17; color: Qt.hsla(.17, f.sat, .7, 1) } GradientStop { position: .33; color: Qt.hsla(.33, f.sat, .7, 1) }
                GradientStop { position: .5; color: Qt.hsla(.5, f.sat, .7, 1) } GradientStop { position: .67; color: Qt.hsla(.67, f.sat, .7, 1) } GradientStop { position: .83; color: Qt.hsla(.83, f.sat, .7, 1) } GradientStop { position: 1; color: Qt.hsla(1, f.sat, .7, 1) } }
            Rectangle { visible: f.st.mode === "custom" || drag.pressed || drag.containsMouse || hues.activeFocus; x: f.hue * (parent.width - width); anchors.verticalCenter: parent.verticalCenter; width: 26; height: 26; radius: 13; color: Qt.hsla(f.hue, f.sat, .7, 1); border { width: 3; color: Theme.ink } }
            MouseArea { id: drag; anchors.fill: parent; anchors.margins: -6; hoverEnabled: true; preventStealing: true; cursorShape: Qt.PointingHandCursor
                function at(x) { f.hue = Math.max(0, Math.min(.999, (x - 19) / (hues.width - 26))) }
                onPressed: e => at(e.x); onPositionChanged: e => { if (pressed) at(e.x) } onReleased: f.own() }
        }
        SetChoice { model: [[.3, T.tr("Matte")], [.55, T.tr("Vivid")]]; value: f.sat; onPick: v => { f.sat = v; f.own() } }
    }
    RowLayout {
        spacing: 12; Layout.fillWidth: true
        SetPill { choice: true; on: f.st.mode === "auto"; text: T.tr("From the wallpaper"); onHit: Colours.choose("auto", "", {}) }
        Repeater {
            model: f.st.mode === "auto" ? f.st.colors : []
            Rectangle {
                id: tone
                required property string modelData
                required property int index
                readonly property bool on: f.st.pick === index
                implicitWidth: 32; implicitHeight: 32; radius: 16; color: "transparent"; border { width: on || activeFocus ? 2 : 0; color: activeFocus ? Theme.ink : modelData }
                activeFocusOnTab: true; Accessible.role: Accessible.RadioButton; Accessible.name: T.tr("From the wallpaper") + " " + (index + 1); Accessible.checkable: true; Accessible.checked: on; Accessible.focusable: true; Accessible.onPressAction: pick()
                Keys.onSpacePressed: pick(); Keys.onReturnPressed: pick(); Keys.onEnterPressed: pick()
                function pick() { if (!on) Colours.choose("auto", String(index), { pick: index, accent: modelData }) }
                Rectangle { anchors.centerIn: parent; width: 22; height: 22; radius: 11; color: tone.modelData }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: tone.pick() }
            }
        }
        Item { Layout.fillWidth: true }
    }
    Item { Layout.fillHeight: true }
}
