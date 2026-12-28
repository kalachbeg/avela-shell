import QtQuick
import QtQuick.Layouts
import "I18n.js" as T

// The main colour: found in the wallpaper, one of three suggestions, or any colour from the palette that the last one opens. Everything else follows it.
ColumnLayout {
    id: f
    readonly property var st: Colours.st
    readonly property bool found: Colours.matching && st.pick === 0
    readonly property bool own: st.mode === "custom" && !(st.ideas ?? []).some(i => i[1] === "custom" && i[2] === st.custom)
    property bool open: false
    property real hue: 0
    property real sat: .6
    property real val: .85
    readonly property color mixed: Qt.hsva(hue, sat, val, 1)
    spacing: 12; visible: st.mode !== ""
    function start() { const c = Qt.color(st.mode === "custom" ? st.custom : st.accent); if (c.hsvHue >= 0) hue = c.hsvHue; sat = c.hsvSaturation; val = c.hsvValue; open = true }
    function take() { Colours.choose("custom", mixed.toString()) }
    component Dot: Rectangle {
        id: dot
        property string name
        property bool on
        property color shade: "transparent"
        signal hit()
        implicitWidth: 40; implicitHeight: 40; radius: 20; color: "transparent"; border { width: on || activeFocus ? 2 : 0; color: activeFocus ? Theme.ink : shade }
        activeFocusOnTab: true; Accessible.role: Accessible.RadioButton; Accessible.name: name; Accessible.checkable: true; Accessible.checked: on; Accessible.focusable: true; Accessible.onPressAction: hit()
        Keys.onSpacePressed: hit(); Keys.onReturnPressed: hit(); Keys.onEnterPressed: hit()
        Rectangle { anchors.centerIn: parent; width: 30; height: 30; radius: 15; color: dot.shade; scale: over.containsMouse && !dot.on ? 1.1 : 1; Behavior on scale { Glide { duration: Theme.quick } } }
        MouseArea { id: over; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: dot.hit() }
    }
    SetLine {
        text: T.tr("Main colour"); sub: T.tr("Everything else follows this one.")
        SetPill { text: T.tr("Automatic"); choice: true; on: f.found; onHit: { f.open = false; Colours.choose("auto", "0") } }
        Repeater {
            model: f.st.ideas ?? []
            Dot {
                required property var modelData
                required property int index
                name: T.tr("Suggestion") + " " + (index + 1); shade: modelData[0]; on: modelData[1] === "auto" ? Colours.matching && f.st.pick === Number(modelData[2]) : f.st.mode === "custom" && f.st.custom === modelData[2]
                onHit: { f.open = false; Colours.choose(modelData[1], modelData[2]) }
            }
        }
        Dot {
            name: T.tr("Choose yourself"); on: f.own || f.open; shade: f.own ? f.st.custom : Theme.ink; onHit: if (f.open) f.open = false; else f.start()
            Canvas {      // every hue there is, until one was chosen
                anchors.centerIn: parent; width: 30; height: 30; visible: !f.own
                onPaint: { const c = getContext("2d"), g = c.createConicalGradient(15, 15, 0); for (let i = 0; i <= 12; i++) g.addColorStop(i / 12, Qt.hsva(i / 12 % 1, .75, 1, 1)); c.fillStyle = g; c.beginPath(); c.arc(15, 15, 15, 0, 2 * Math.PI); c.fill() }
            }
        }
    }
    SetSame { command: "avela color " + (f.st.mode === "auto" ? "auto " + f.st.pick : f.st.mode === "palette" ? "palette " + f.st.lastPalette : "custom " + f.st.custom) }
    RowLayout {
        visible: f.open; Layout.fillWidth: true; spacing: 16
        Rectangle {
            id: field; Layout.fillWidth: true; Layout.preferredHeight: 150; radius: 12; color: Qt.hsva(f.hue, 1, 1, 1); border { width: activeFocus ? 2 : 0; color: Theme.ink }
            activeFocusOnTab: true; Accessible.role: Accessible.Slider; Accessible.name: T.tr("Strength and brightness"); Accessible.focusable: true
            function step(a, b) { f.sat = Math.max(0, Math.min(1, f.sat + a)); f.val = Math.max(0, Math.min(1, f.val + b)); f.take() }
            Keys.onLeftPressed: step(-.04, 0); Keys.onRightPressed: step(.04, 0); Keys.onUpPressed: step(0, .04); Keys.onDownPressed: step(0, -.04)
            Rectangle { anchors { fill: parent; margins: field.border.width } radius: 12; gradient: Gradient { orientation: Gradient.Horizontal; GradientStop { position: 0; color: "white" } GradientStop { position: 1; color: "#00ffffff" } } }
            Rectangle { anchors { fill: parent; margins: field.border.width } radius: 12; gradient: Gradient { GradientStop { position: 0; color: "transparent" } GradientStop { position: 1; color: "black" } } }
            Rectangle { x: f.sat * parent.width - 11; y: (1 - f.val) * parent.height - 11; width: 22; height: 22; radius: 11; color: f.mixed; border { width: 3; color: "white" } }
            MouseArea {
                anchors.fill: parent; preventStealing: true; cursorShape: Qt.CrossCursor
                function at(e) { f.sat = Math.max(0, Math.min(1, e.x / width)); f.val = Math.max(0, Math.min(1, 1 - e.y / height)) }
                onPressed: e => at(e); onPositionChanged: e => at(e); onReleased: f.take()
            }
        }
        Rectangle {
            id: hues; Layout.preferredWidth: 22; Layout.preferredHeight: 150; radius: 11; border { width: activeFocus ? 2 : 0; color: Theme.ink }
            activeFocusOnTab: true; Accessible.role: Accessible.Slider; Accessible.name: T.tr("Hue"); Accessible.focusable: true
            function step(d) { f.hue = (f.hue + d + 1) % 1; f.take() }
            Keys.onUpPressed: step(-.02); Keys.onDownPressed: step(.02)
            gradient: Gradient {
                GradientStop { position: 0; color: "#f00" } GradientStop { position: .167; color: "#ff0" } GradientStop { position: .333; color: "#0f0" } GradientStop { position: .5; color: "#0ff" } GradientStop { position: .667; color: "#00f" } GradientStop { position: .833; color: "#f0f" } GradientStop { position: 1; color: "#f00" } }
            Rectangle { anchors.horizontalCenter: parent.horizontalCenter; y: f.hue * parent.height - 13; width: 26; height: 26; radius: 13; color: Qt.hsva(f.hue, 1, 1, 1); border { width: 3; color: "white" } }
            MouseArea { anchors { fill: parent; margins: -4 } preventStealing: true; cursorShape: Qt.PointingHandCursor; function at(e) { f.hue = Math.max(0, Math.min(.999, (e.y - 4) / hues.height)) } onPressed: e => at(e); onPositionChanged: e => at(e); onReleased: f.take() }
        }
        ColumnLayout {
            Layout.preferredWidth: 120; Layout.maximumWidth: 120; spacing: 10
            Rectangle { Layout.fillWidth: true; implicitHeight: 60; radius: 12; color: f.mixed }
            SetField { id: hex; Layout.fillWidth: true; hint: f.mixed.toString(); onAccepted: { const m = /^#?([0-9a-f]{6})$/i.exec(text.trim()); wrong = !m; if (m) { Colours.choose("custom", "#" + m[1].toLowerCase()); const c = Qt.color("#" + m[1]); if (c.hsvHue >= 0) f.hue = c.hsvHue; f.sat = c.hsvSaturation; f.val = c.hsvValue; text = "" } } }
        }
    }
}
