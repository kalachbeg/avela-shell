import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC
import "I18n.js" as T

// One source is active at a time: wallpaper, palette or custom.
ColumnLayout {
    id: f
    property real hue: .09
    property real sat: .3
    readonly property var st: Colours.st
    spacing: 8
    Connections { target: Colours; function onRead() { if (drag.pressed) return; const c = Qt.color(f.st.custom); if (c.hslHue >= 0) f.hue = c.hslHue; f.sat = c.hslSaturation > .42 ? .55 : .3 } }
    function custom() { const c = Qt.hsla(hue, sat, .7, 1).toString(); Colours.choose("custom", c, { custom: c, accent: c }) }
    RowLayout {
        Layout.fillWidth: true; spacing: 6
        Text { text: T.tr("Colours"); color: Theme.dim; font.pixelSize: 11; Layout.fillWidth: true }
        Chip { text: T.tr("Wallpaper"); on: f.st.mode === "auto"; onHit: Colours.choose("auto", "", {}) }
        Chip { text: T.tr("Palette"); on: f.st.mode === "palette"; onHit: Colours.choose("palette", "", {}) }
        Chip { text: T.tr("Custom"); on: f.st.mode === "custom"; onHit: Colours.choose("custom", "", {}) }
    }
    Item {
        Layout.fillWidth: true; implicitHeight: 30
        RowLayout {
            anchors.fill: parent; spacing: 0; visible: f.st.mode !== "custom"
            Repeater {
                model: f.st.mode === "auto" ? f.st.colors.map((c, i) => ({ c: c, n: T.tr("Wallpaper") + " " + (i + 1), i: i })) : f.st.palette.map((p, i) => ({ c: p[0], n: T.tr(p[1]), i: i }))
                MouseArea {
                    id: sw
                    required property var modelData
                    readonly property bool current: f.st.mode === "auto" ? f.st.pick === modelData.i : Qt.colorEqual(f.st.lastPalette ?? "#000001", modelData.c)
                    Layout.fillWidth: true; Layout.fillHeight: true; hoverEnabled: true
                    onClicked: if (!current) { if (f.st.mode === "auto") Colours.choose("auto", String(modelData.i), { pick: modelData.i }); else Colours.choose("palette", modelData.c, { lastPalette: modelData.c }) }
                    Rectangle { anchors.centerIn: parent; width: 29; height: 29; radius: 15; color: "transparent"; border { width: 2; color: sw.modelData.c } visible: sw.current }
                    Rectangle { anchors.centerIn: parent; width: sw.current ? 20 : 22; height: width; radius: width / 2; color: sw.modelData.c; scale: sw.containsMouse && !sw.current ? 1.1 : 1; Behavior on scale { NumberAnimation { duration: 90 } } }
                    QQC.ToolTip.text: modelData.n; QQC.ToolTip.visible: containsMouse; QQC.ToolTip.delay: 600
                }
            }
        }
        RowLayout {
            anchors.fill: parent; spacing: 8; visible: f.st.mode === "custom"
            Rectangle {
                id: hues; Layout.fillWidth: true; Layout.leftMargin: 2; implicitHeight: 20; radius: 10
                gradient: Gradient { orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: Qt.hsla(0, f.sat, .7, 1) } GradientStop { position: .17; color: Qt.hsla(.17, f.sat, .7, 1) } GradientStop { position: .33; color: Qt.hsla(.33, f.sat, .7, 1) }
                    GradientStop { position: .5; color: Qt.hsla(.5, f.sat, .7, 1) } GradientStop { position: .67; color: Qt.hsla(.67, f.sat, .7, 1) } GradientStop { position: .83; color: Qt.hsla(.83, f.sat, .7, 1) } GradientStop { position: 1; color: Qt.hsla(1, f.sat, .7, 1) } }
                Rectangle { x: f.hue * (parent.width - width); anchors.verticalCenter: parent.verticalCenter; width: 26; height: 26; radius: 13; color: Qt.hsla(f.hue, f.sat, .7, 1); border { width: 3; color: Theme.ink } }
                MouseArea { id: drag; anchors.fill: parent; anchors.margins: -4; preventStealing: true
                    function at(x) { f.hue = Math.max(0, Math.min(.999, (x - 17) / (hues.width - 26))) }
                    onPressed: e => at(e.x); onPositionChanged: e => at(e.x); onReleased: f.custom() }
            }
            Chip { text: T.tr("Matte"); on: f.sat < .42; onHit: { f.sat = .3; f.custom() } }
            Chip { text: T.tr("Vivid"); on: f.sat >= .42; onHit: { f.sat = .55; f.custom() } }
        }
    }
}
