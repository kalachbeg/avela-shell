import QtCore
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasma5support as P5
import "I18n.js" as T

// The colour chooser shared by the control panel and the settings app.
// One source is active at a time: auto (wallpaper), palette or custom.
ColumnLayout {
    id: f
    property bool big: false
    property color fg: Kirigami.Theme.textColor
    property color dim: Qt.alpha(fg, .68)
    property color accent: Qt.darker(Kirigami.Theme.focusColor, 1.12)
    readonly property color dark: { const l = bright(accent) + .05; return l / (bright("#1f1a16") + .05) >= (bright("#f7f5f1") + .05) / l ? "#1f1a16" : "#f7f5f1" }      // text on the accent, the one that is easier to read
    function bright(c) { const f = x => x <= .04045 ? x / 12.92 : Math.pow((x + .055) / 1.055, 2.4), q = Qt.color(c); return .2126 * f(q.r) + .7152 * f(q.g) + .0722 * f(q.b) }
    property var st: ({ mode: "", accent: "", pick: 0, colors: [], palette: [], custom: "#d3b492" })
    property int pending: 0
    property int serial: 0
    property real hue: .09
    property real sat: .3
    readonly property int dot: big ? 34 : 22
    spacing: big ? 14 : 8

    readonly property string cmd: "'" + StandardPaths.writableLocation(StandardPaths.HomeLocation).toString().replace("file://", "") + "/.local/share/avela/color/avela-color' "
    P5.DataSource {
        id: sh; engine: "executable"
        onNewData: (src, d) => {
            disconnectSource(src)
            if (src.indexOf("#set") > 0) { f.pending--; if (f.pending === 0) f.refresh(); return }
            if (f.pending > 0) return            // an older answer must not undo a newer click
            try { f.st = JSON.parse(d.stdout.trim()); f.fromCustom() } catch (e) { console.warn("colours:", e) }
        }
    }
    function refresh() { sh.connectSource(cmd + "status #" + (++serial)) }
    function fromCustom() { if (drag.pressed) return; const c = Qt.color(st.custom); if (c.hslHue >= 0) hue = c.hslHue; sat = c.hslSaturation > .42 ? .55 : .3 }
    function choose(mode, arg, patch) {
        st = Object.assign({}, st, { mode: mode }, patch)      // show the choice at once
        pending++
        sh.connectSource(cmd + mode + (arg === "" ? "" : " '" + arg + "'") + "; : #set" + (++serial))
    }
    function pick(key, value) { st = Object.assign({}, st, { [key]: value }); pending++; sh.connectSource(cmd + key + " " + value + "; : #set" + (++serial)) }
    function chooseCustom() { const c = Qt.hsla(hue, sat, .7, 1).toString(); choose("custom", c, { custom: c, accent: c }) }
    Component.onCompleted: refresh()

    component Tab: Rectangle {
        id: tab
        property string text; property bool on: false
        signal hit()
        implicitWidth: tt.implicitWidth + (f.big ? 28 : 20); implicitHeight: f.big ? 32 : 26; radius: height / 2
        color: on ? f.accent : tm.containsMouse ? Qt.alpha(f.fg, .2) : Qt.alpha(f.fg, .12)
        Behavior on color { ColorAnimation { duration: 120 } }
        activeFocusOnTab: true; Accessible.role: Accessible.RadioButton; Accessible.name: text; Accessible.checked: on; Keys.onSpacePressed: hit(); border.width: activeFocus ? 2 : 0; border.color: f.fg
        Text { id: tt; anchors.centerIn: parent; text: tab.text; color: tab.on ? f.dark : f.fg; font.pixelSize: f.big ? 13 : 11; font.weight: Font.DemiBold }
        MouseArea { id: tm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: if (!tab.on) tab.hit() }
    }

    RowLayout {
        Layout.fillWidth: true; spacing: 6
        Text { text: T.tr("Colours"); color: f.dim; font.pixelSize: f.big ? 14 : 11; Layout.fillWidth: true }
        Tab { text: T.tr("Wallpaper"); on: f.st.mode === "auto"; onHit: f.choose("auto", "", {}) }
        Tab { text: T.tr("Palette"); on: f.st.mode === "palette"; onHit: f.choose("palette", "", {}) }
        Tab { text: T.tr("Custom"); on: f.st.mode === "custom"; onHit: f.choose("custom", "", {}) }
    }
    // every source uses the same row, so the panel never jumps
    Item {
        Layout.fillWidth: true; implicitHeight: f.dot + 8
        RowLayout {
            anchors.fill: parent; spacing: 0; visible: f.st.mode !== "custom"
            Repeater {
                model: f.st.mode === "auto" ? f.st.colors.map((c, i) => ({ c: c, n: T.tr("Wallpaper") + " " + (i + 1), i: i })) : f.st.palette.map((p, i) => ({ c: p[0], n: T.tr(p[1]), i: i }))
                Item {
                    id: sw
                    required property var modelData
                    readonly property bool current: f.st.mode === "auto" ? f.st.pick === modelData.i : Qt.colorEqual(f.st.lastPalette ?? "#000001", modelData.c)
                    Layout.fillWidth: true; Layout.fillHeight: true
                    function take() { if (sw.current) return; if (f.st.mode === "auto") f.choose("auto", String(sw.modelData.i), { pick: sw.modelData.i }); else f.choose("palette", sw.modelData.c, { lastPalette: sw.modelData.c }) }
                    activeFocusOnTab: true; Accessible.role: Accessible.RadioButton; Accessible.name: modelData.n; Accessible.checkable: true; Accessible.checked: current; Accessible.onPressAction: take(); Keys.onSpacePressed: take(); Keys.onReturnPressed: take()
                    Rectangle { anchors.centerIn: parent; width: f.dot + 7; height: width; radius: width / 2; color: "transparent"; border.width: 2; border.color: sw.activeFocus ? f.fg : sw.modelData.c; visible: sw.current || sw.activeFocus }
                    Rectangle { anchors.centerIn: parent; width: f.dot - (sw.current ? 2 : 0); height: width; radius: width / 2; color: sw.modelData.c; scale: sm.containsMouse && !sw.current ? 1.1 : 1; Behavior on scale { NumberAnimation { duration: 90 } } }
                    MouseArea { id: sm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: sw.take() }
                    QQC2.ToolTip.text: modelData.n; QQC2.ToolTip.visible: sm.containsMouse || sw.activeFocus; QQC2.ToolTip.delay: 600
                }
            }
        }
        RowLayout {
            anchors.fill: parent; spacing: 8; visible: f.st.mode === "custom"
            Rectangle {
                id: bar; Layout.fillWidth: true; Layout.leftMargin: 2; implicitHeight: 20; radius: 10; border { width: activeFocus ? 2 : 0; color: f.fg }
                function by(d) { f.hue = Math.max(0, Math.min(.999, f.hue + d)); f.chooseCustom() }
                activeFocusOnTab: true; Accessible.role: Accessible.Slider; Accessible.name: T.tr("Colour"); Accessible.description: Math.round(f.hue * 360) + "°"; Accessible.onIncreaseAction: by(.03); Accessible.onDecreaseAction: by(-.03)
                Keys.onRightPressed: by(.03); Keys.onUpPressed: by(.03); Keys.onLeftPressed: by(-.03); Keys.onDownPressed: by(-.03)
                gradient: Gradient { orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: Qt.hsla(0, f.sat, .7, 1) } GradientStop { position: .17; color: Qt.hsla(.17, f.sat, .7, 1) } GradientStop { position: .33; color: Qt.hsla(.33, f.sat, .7, 1) }
                    GradientStop { position: .5; color: Qt.hsla(.5, f.sat, .7, 1) } GradientStop { position: .67; color: Qt.hsla(.67, f.sat, .7, 1) } GradientStop { position: .83; color: Qt.hsla(.83, f.sat, .7, 1) } GradientStop { position: 1; color: Qt.hsla(1, f.sat, .7, 1) } }
                Rectangle { x: f.hue * (parent.width - width); anchors.verticalCenter: parent.verticalCenter; width: 26; height: 26; radius: 13; color: Qt.hsla(f.hue, f.sat, .7, 1); border.width: 3; border.color: f.fg }
                MouseArea { id: drag; anchors.fill: parent; anchors.margins: -4; preventStealing: true; cursorShape: Qt.PointingHandCursor
                    function at(x) { f.hue = Math.max(0, Math.min(.999, (x - 17) / (bar.width - 26))) }
                    onPressed: e => at(e.x); onPositionChanged: e => at(e.x); onReleased: f.chooseCustom() }
            }
            Tab { text: T.tr("Matte"); on: f.sat < .42; onHit: { f.sat = .3; f.chooseCustom() } }
            Tab { text: T.tr("Vivid"); on: f.sat >= .42; onHit: { f.sat = .55; f.chooseCustom() } }
        }
    }
    RowLayout {
        visible: f.big && (f.st.styles ?? []).length > 1; Layout.fillWidth: true; spacing: 6
        Text { text: T.tr("Icon style"); color: f.dim; font.pixelSize: 14; Layout.fillWidth: true }
        Repeater { model: [["normal", T.tr("Colourful")], ["light", T.tr("Bright")], ["dark", T.tr("Dark")], ["clear", T.tr("Glass")], ["paper", T.tr("Paper")], ["line", T.tr("Drawing")]].filter(m => (f.st.styles ?? []).includes(m[0]))
            Tab { required property var modelData; text: modelData[1]; on: f.st.style === modelData[0]; onHit: f.pick("style", modelData[0]) } }
    }
    RowLayout {
        visible: f.big && (f.st.marks ?? []).length > 1; Layout.fillWidth: true; spacing: 6
        Text { text: T.tr("Start button"); color: f.dim; font.pixelSize: 14; Layout.fillWidth: true }
        Repeater { model: f.big ? (f.st.marks ?? []).filter(m => !(f.st.systems ?? {})[m] || m === f.st.mark) : []
            Rectangle {
                id: mk
                required property string modelData; required property int index
                readonly property bool on: f.st.mark === modelData
                implicitWidth: 40; implicitHeight: 40; radius: 12; color: Qt.alpha(f.fg, mm.containsMouse ? .14 : .06); border.width: on || activeFocus ? 2 : 0; border.color: activeFocus ? f.fg : f.accent
                activeFocusOnTab: true; Accessible.role: Accessible.RadioButton; Accessible.name: T.tr("Start button") + " " + (index + 1); Accessible.checked: on; Keys.onSpacePressed: if (!on) f.pick("mark", modelData)
                Image { anchors.centerIn: parent; width: 26; height: 26; sourceSize: Qt.size(52, 52); cache: false; source: StandardPaths.writableLocation(StandardPaths.HomeLocation) + "/.local/state/avela/marks/" + mk.modelData + ".svg" }
                MouseArea { id: mm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: if (!mk.on) f.pick("mark", mk.modelData) }
            } }
    }
}
