import QtQuick
import QtQuick.Layouts
import Quickshell
import QtQuick.Controls as QQC
import "I18n.js" as T

// The colour chooser of the control panel in the larger size of the settings app.
ColumnLayout {
    id: f
    property real hue: .09
    property real sat: .3
    readonly property var st: Colours.st
    spacing: 14
    Component.onCompleted: { if (st.mode) fromCustom(); Colours.refresh() }
    Connections { target: Colours; function onRead() { f.fromCustom() } }
    function fromCustom() { if (drag.pressed) return; const c = Qt.color(st.custom); if (c.hslHue >= 0) hue = c.hslHue; sat = c.hslSaturation > .42 ? .55 : .3 }
    function custom() { const c = Qt.hsla(hue, sat, .7, 1).toString(); Colours.choose("custom", c, { custom: c, accent: c }) }
    RowLayout {
        Layout.fillWidth: true; spacing: 6
        Text { text: T.tr("Colours"); color: Theme.dim; font.pixelSize: 14; Layout.fillWidth: true }
        SetChoice { model: [["auto", T.tr("Wallpaper")], ["palette", T.tr("Palette")], ["custom", T.tr("Custom")]]; value: f.st.mode; onPick: v => Colours.choose(v, "", {}) }
    }
    Item {
        Layout.fillWidth: true; implicitHeight: 42
        RowLayout {
            anchors.fill: parent; spacing: 0; visible: f.st.mode !== "custom"
            Repeater {
                model: f.st.mode === "auto" ? f.st.colors.map((c, i) => ({ c: c, n: T.tr("Wallpaper") + " " + (i + 1), i: i })) : f.st.palette.map((p, i) => ({ c: p[0], n: T.tr(p[1]), i: i }))
                MouseArea {
                    id: sw
                    required property var modelData
                    readonly property bool current: f.st.mode === "auto" ? f.st.pick === modelData.i : Qt.colorEqual(f.st.lastPalette ?? "#000001", modelData.c)
                    Layout.fillWidth: true; Layout.fillHeight: true; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    activeFocusOnTab: true; Accessible.role: Accessible.RadioButton; Accessible.name: modelData.n; Accessible.checkable: true; Accessible.checked: current; Accessible.focusable: true
                    Accessible.onPressAction: pick()
                    Keys.onSpacePressed: pick(); Keys.onReturnPressed: pick()
                    onClicked: pick()
                    function pick() { if (current) return; if (f.st.mode === "auto") Colours.choose("auto", String(modelData.i), { pick: modelData.i }); else Colours.choose("palette", modelData.c, { lastPalette: modelData.c }) }
                    Rectangle { anchors.centerIn: parent; width: 41; height: 41; radius: 21; color: "transparent"; border { width: 2; color: sw.activeFocus ? Theme.ink : sw.modelData.c } visible: sw.current || sw.activeFocus }
                    Rectangle { anchors.centerIn: parent; width: sw.current ? 32 : 34; height: width; radius: width / 2; color: sw.modelData.c; scale: sw.containsMouse && !sw.current ? 1.1 : 1; Behavior on scale { NumberAnimation { duration: 90 } } }
                    QQC.ToolTip.text: modelData.n; QQC.ToolTip.visible: containsMouse; QQC.ToolTip.delay: 600
                }
            }
        }
        RowLayout {
            anchors.fill: parent; spacing: 8; visible: f.st.mode === "custom"
            Rectangle {
                id: hues; Layout.fillWidth: true; Layout.leftMargin: 2; implicitHeight: 20; radius: 10; border { width: activeFocus ? 2 : 0; color: Theme.ink }
                activeFocusOnTab: true; Accessible.role: Accessible.Slider; Accessible.name: T.tr("Colours"); Accessible.focusable: true
                function step(d) { f.hue = Math.max(0, Math.min(.999, f.hue + d)); f.custom() }
                Keys.onLeftPressed: step(-.02); Keys.onRightPressed: step(.02)
                gradient: Gradient { orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: Qt.hsla(0, f.sat, .7, 1) } GradientStop { position: .17; color: Qt.hsla(.17, f.sat, .7, 1) } GradientStop { position: .33; color: Qt.hsla(.33, f.sat, .7, 1) }
                    GradientStop { position: .5; color: Qt.hsla(.5, f.sat, .7, 1) } GradientStop { position: .67; color: Qt.hsla(.67, f.sat, .7, 1) } GradientStop { position: .83; color: Qt.hsla(.83, f.sat, .7, 1) } GradientStop { position: 1; color: Qt.hsla(1, f.sat, .7, 1) } }
                Rectangle { x: f.hue * (parent.width - width); anchors.verticalCenter: parent.verticalCenter; width: 26; height: 26; radius: 13; color: Qt.hsla(f.hue, f.sat, .7, 1); border { width: 3; color: Theme.ink } }
                MouseArea { id: drag; anchors.fill: parent; anchors.margins: -4; preventStealing: true; cursorShape: Qt.PointingHandCursor
                    function at(x) { f.hue = Math.max(0, Math.min(.999, (x - 17) / (hues.width - 26))) }
                    onPressed: e => at(e.x); onPositionChanged: e => at(e.x); onReleased: f.custom() }
            }
            SetChoice { model: [[.3, T.tr("Matte")], [.55, T.tr("Vivid")]]; value: f.sat; onPick: v => { f.sat = v; f.custom() } }
        }
    }
    RowLayout {
        Layout.fillWidth: true; spacing: 6; visible: f.st.styles.length > 1
        Text { text: T.tr("Icon style"); color: Theme.dim; font.pixelSize: 14; Layout.fillWidth: true }
        SetChoice { model: [["gloss", T.tr("Glossy")], ["drawn", T.tr("Hand-drawn")], ["matte", T.tr("Matte")]].filter(s => f.st.styles.includes(s[0])); value: f.st.style; onPick: v => Colours.style(v) }
    }
    RowLayout {
        Layout.fillWidth: true; spacing: 6; visible: f.st.marks.length > 1
        Text { text: T.tr("Start button"); color: Theme.dim; font.pixelSize: 14; Layout.fillWidth: true }
        Repeater {
            model: f.st.marks
            MouseArea {
                id: mk
                required property string modelData
                readonly property bool current: f.st.mark === modelData
                implicitWidth: 44; implicitHeight: 44; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; activeFocusOnTab: true
                Accessible.role: Accessible.RadioButton; Accessible.name: T.tr("Start button") + " " + (index + 1); Accessible.checkable: true; Accessible.checked: current; Accessible.focusable: true
                Accessible.onPressAction: pick()
                required property int index
                Keys.onSpacePressed: pick(); Keys.onReturnPressed: pick()
                onClicked: pick()
                function pick() { if (!current) Colours.mark(modelData) }
                Rectangle { anchors.fill: parent; radius: 12; color: Qt.alpha(Theme.ink, mk.containsMouse ? .12 : .05); border { width: mk.current || mk.activeFocus ? 2 : 0; color: mk.activeFocus ? Theme.ink : Theme.accent } }
                Icon { anchors.centerIn: parent; implicitSize: 28; name: Quickshell.env("HOME") + "/.local/state/avela/marks/" + mk.modelData + ".svg" }
            }
        }
    }
}
