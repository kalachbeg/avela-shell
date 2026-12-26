import QtQuick
import QtQuick.Layouts
import "I18n.js" as T

// A colour of your own, for when the wallpaper does not decide. Everything else follows from it.
ColumnLayout {
    id: f
    property bool brief: false      // for little room
    property real hue: .09
    property real sat: .3
    readonly property var st: Colours.st
    spacing: 14; visible: st.mode !== "" && !Colours.matching
    Component.onCompleted: if (st.mode) look()
    Connections { target: Colours; function onRead() { f.look() } }
    function look() { if (drag.pressed) return; const c = Qt.color(st.custom); if (c.hslHue >= 0) hue = c.hslHue; sat = c.hslSaturation > .42 ? .55 : .3 }
    function own() { Colours.choose("custom", Qt.hsla(hue, sat, .7, 1).toString()) }

    GridLayout {
        Layout.fillWidth: true; columnSpacing: 2; rowSpacing: 4; uniformCellWidths: true; columns: f.width < 480 ? 5 : 10
        Repeater {
            model: f.st.palette
            MouseArea {
                id: sw
                required property var modelData
                readonly property bool current: f.st.mode === "palette" && Qt.colorEqual(f.st.lastPalette || "#000001", modelData[0])
                Layout.fillWidth: true; Layout.preferredWidth: 40; implicitHeight: f.brief ? 44 : 64; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                activeFocusOnTab: true; Accessible.role: Accessible.RadioButton; Accessible.name: T.tr(modelData[1]); Accessible.checkable: true; Accessible.checked: current; Accessible.focusable: true
                Accessible.onPressAction: pick()
                Keys.onSpacePressed: pick(); Keys.onReturnPressed: pick(); Keys.onEnterPressed: pick()
                onClicked: pick()
                function pick() { if (!current) Colours.choose("palette", modelData[0]) }
                Rectangle { anchors.centerIn: dot; width: 42; height: 42; radius: 21; color: "transparent"; border { width: 2; color: sw.activeFocus ? Theme.ink : sw.modelData[0] } visible: sw.current || sw.activeFocus }
                Rectangle { id: dot; anchors.horizontalCenter: parent.horizontalCenter; y: 5; width: 32; height: 32; radius: 16; color: sw.modelData[0]; scale: sw.containsMouse && !sw.current ? 1.1 : 1; Behavior on scale { Glide { duration: Theme.quick } }
                    Icon { anchors.centerIn: parent; implicitSize: 16; name: "checkmark-symbolic"; dark: true; visible: sw.current } }
                Text { visible: !f.brief; anchors.bottom: parent.bottom; width: parent.width; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; text: T.tr(sw.modelData[1]); color: sw.current ? Theme.ink : Theme.dim; font.pixelSize: 11 }
            }
        }
    }
    RowLayout {
        spacing: 14; Layout.fillWidth: true
        Text { visible: f.width > 480; text: T.tr("Own colour"); color: f.st.mode === "custom" ? Theme.ink : Theme.dim; font.pixelSize: 13; font.weight: f.st.mode === "custom" ? Font.DemiBold : Font.Normal }
        Rectangle {
            id: hues; Layout.fillWidth: true; implicitHeight: 20; radius: 10; border { width: activeFocus ? 2 : 0; color: Theme.ink }
            activeFocusOnTab: true; Accessible.role: Accessible.Slider; Accessible.name: T.tr("Own colour"); Accessible.focusable: true
            function step(d) { f.hue = Math.max(0, Math.min(.999, f.hue + d)); f.own() }
            Keys.onLeftPressed: e => { if (e.modifiers & Qt.AltModifier) e.accepted = false; else step(-.02) } Keys.onRightPressed: e => { if (e.modifiers & Qt.AltModifier) e.accepted = false; else step(.02) }
            gradient: Gradient { orientation: Gradient.Horizontal
                GradientStop { position: 0; color: Qt.hsla(0, f.sat, .7, 1) } GradientStop { position: .17; color: Qt.hsla(.17, f.sat, .7, 1) } GradientStop { position: .33; color: Qt.hsla(.33, f.sat, .7, 1) }
                GradientStop { position: .5; color: Qt.hsla(.5, f.sat, .7, 1) } GradientStop { position: .67; color: Qt.hsla(.67, f.sat, .7, 1) } GradientStop { position: .83; color: Qt.hsla(.83, f.sat, .7, 1) } GradientStop { position: 1; color: Qt.hsla(1, f.sat, .7, 1) } }
            Rectangle { visible: f.st.mode === "custom" || drag.pressed || drag.containsMouse || hues.activeFocus; x: f.hue * (parent.width - width); anchors.verticalCenter: parent.verticalCenter; width: 26; height: 26; radius: 13; color: Qt.hsla(f.hue, f.sat, .7, 1); border { width: 3; color: Theme.ink } }
            MouseArea { id: drag; anchors.fill: parent; anchors.margins: -4; hoverEnabled: true; preventStealing: true; cursorShape: Qt.PointingHandCursor
                function at(x) { f.hue = Math.max(0, Math.min(.999, (x - 17) / (hues.width - 26))) }
                onPressed: e => at(e.x); onPositionChanged: e => { if (pressed) at(e.x) } onReleased: f.own() }
        }
    }
}
