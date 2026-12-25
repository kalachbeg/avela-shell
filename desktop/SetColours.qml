import QtQuick
import QtQuick.Layouts
import "I18n.js" as T

// The main colour: a ready one, one from the wallpaper, or your own.
ColumnLayout {
    id: f
    property real hue: .09
    property real sat: .3
    readonly property var st: Colours.st
    spacing: 14
    Component.onCompleted: if (st.mode) fromCustom()
    Connections { target: Colours; function onRead() { f.fromCustom() } }
    function fromCustom() { if (drag.pressed) return; const c = Qt.color(st.custom); if (c.hslHue >= 0) hue = c.hslHue; sat = c.hslSaturation > .42 ? .55 : .3 }
    function custom() { const c = Qt.hsla(hue, sat, .7, 1).toString(); Colours.choose("custom", c, { custom: c, accent: c }) }
    SetChoice { Layout.fillWidth: true; model: [["palette", T.tr("Palette")], ["auto", T.tr("From the wallpaper")], ["custom", T.tr("Own colour")]]; value: f.st.mode; onPick: v => Colours.choose(v, "", {}) }
    Item {
        id: spot; Layout.fillWidth: true; implicitHeight: f.st.mode === "custom" ? 40 : swatches.columns > 5 || f.st.mode === "auto" ? 66 : 138
        GridLayout {
            id: swatches; anchors.fill: parent; columnSpacing: 2; rowSpacing: 6; uniformCellWidths: true; columns: f.st.mode !== "auto" && spot.width < 620 ? 5 : 10; visible: f.st.mode !== "custom"
            Repeater {
                model: f.st.mode === "auto" ? f.st.colors.map((c, i) => ({ c: c, n: String(i + 1), i: i })) : f.st.palette.map((p, i) => ({ c: p[0], n: T.tr(p[1]), i: i }))
                MouseArea {
                    id: sw
                    required property var modelData
                    readonly property bool current: f.st.mode === "auto" ? f.st.pick === modelData.i : f.st.mode === "palette" && Qt.colorEqual(f.st.lastPalette ?? "#000001", modelData.c)
                    Layout.fillWidth: true; Layout.maximumWidth: 90; Layout.preferredWidth: 40; Layout.alignment: Qt.AlignLeft; implicitHeight: 66; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    activeFocusOnTab: true; Accessible.role: Accessible.RadioButton; Accessible.name: f.st.mode === "auto" ? T.tr("From the wallpaper") + " " + modelData.n : modelData.n; Accessible.checkable: true; Accessible.checked: current; Accessible.focusable: true
                    Accessible.onPressAction: pick()
                    Keys.onSpacePressed: pick(); Keys.onReturnPressed: pick(); Keys.onEnterPressed: pick()
                    onClicked: pick()
                    function pick() { if (current) return; if (f.st.mode === "auto") Colours.choose("auto", String(modelData.i), { pick: modelData.i, accent: modelData.c }); else Colours.choose("palette", modelData.c, { lastPalette: modelData.c, accent: modelData.c }) }
                    Rectangle { anchors.horizontalCenter: dot.horizontalCenter; anchors.verticalCenter: dot.verticalCenter; width: 44; height: 44; radius: 22; color: "transparent"; border { width: 2; color: sw.activeFocus ? Theme.ink : sw.modelData.c } visible: sw.current || sw.activeFocus }
                    Rectangle { id: dot; anchors.horizontalCenter: parent.horizontalCenter; y: 5; width: 34; height: 34; radius: 17; color: sw.modelData.c; scale: sw.containsMouse && !sw.current ? 1.1 : 1; Behavior on scale { NumberAnimation { duration: 90 } }
                        Icon { anchors.centerIn: parent; implicitSize: 16; name: "checkmark-symbolic"; dark: true; visible: sw.current } }
                    Text { anchors.bottom: parent.bottom; width: parent.width; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; text: sw.modelData.n; color: sw.current ? Theme.ink : Theme.dim; font.pixelSize: 11 }
                }
            }
        }
        RowLayout {
            anchors.fill: parent; spacing: 14; visible: f.st.mode === "custom"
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
}
