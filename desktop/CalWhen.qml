import QtQuick
import "I18n.js" as T

// A date and a time next to each other. The date is taken from the month while its pill is lit; both answer to the arrow keys and the wheel.
Row {
    id: w
    property string name
    property string day              // 2026-12-25
    property int minutes: 0
    property bool timed: true
    property bool lit: false
    signal lightUp()
    signal moved(string day, int minutes)
    spacing: 6
    readonly property var here: Qt.locale()
    function turn(n) { const t = minutes + n; moved(t < 0 || t > 1439 ? Cal.iso(Cal.shift(Cal.day(day), t < 0 ? -1 : 1)) : day, (t + 1440) % 1440) }
    // 14, 1430, 14.30, 2:30 pm
    function parse(s) {
        const m = s.trim().toLowerCase().match(/^(\d{1,2})[:. ]?(\d{2})?\s*(am|pm|a|p)?\.?$/) ?? s.trim().match(/^(\d{1,2})[:. ](\d{2})/)
        if (!m) return -1
        let h = Number(m[1]); const min = Number(m[2] ?? 0)
        const half = m[3] ?? (s.toLowerCase().includes(here.pmText.toLowerCase()) && here.pmText ? "pm" : "")
        if (half) { if (h < 1 || h > 12) return -1; h = h % 12 + (half[0] === "p" ? 12 : 0) }
        return h < 24 && min < 60 ? h * 60 + min : -1
    }
    Rectangle {
        id: pill
        width: 128; height: 30; radius: 10; color: Qt.alpha(Theme.ink, area.containsMouse ? .16 : .1); border { width: w.lit || activeFocus ? 2 : 0; color: activeFocus && !w.lit ? Theme.ink : Theme.accent }
        activeFocusOnTab: true; onActiveFocusChanged: if (activeFocus) w.lightUp()
        Accessible.role: Accessible.Button; Accessible.focusable: true; Accessible.name: w.name + ": " + w.here.toString(Cal.day(w.day), Locale.LongFormat); Accessible.onPressAction: w.lightUp()
        Keys.onPressed: e => { const by = { [Qt.Key_Left]: -1, [Qt.Key_Right]: 1, [Qt.Key_Up]: -7, [Qt.Key_Down]: 7 }[e.key]; if (by) { w.moved(Cal.iso(Cal.shift(Cal.day(w.day), by)), w.minutes); e.accepted = true } }
        Text { anchors.centerIn: parent; text: Cal.big(w.here.toString(Cal.day(w.day), "ddd d. MMM yyyy")); color: Theme.ink; font.pixelSize: 12; font.weight: Font.DemiBold; font.features: { "tnum": 1 } }
        MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; onClicked: pill.forceActiveFocus() }
    }
    Rectangle {
        visible: w.timed; width: 76; height: 30; radius: 10; color: Qt.alpha(Theme.ink, .1); border { width: input.activeFocus ? 2 : 0; color: input.wrong ? "#ff8a7a" : Theme.accent }
        TextInput {
            id: input
            readonly property bool wrong: w.parse(text) < 0
            anchors.fill: parent; horizontalAlignment: TextInput.AlignHCenter; verticalAlignment: TextInput.AlignVCenter; color: wrong ? "#ff8a7a" : Theme.ink; selectionColor: Theme.fill; selectByMouse: true; activeFocusOnTab: true; maximumLength: 12; font.pixelSize: 12; font.weight: Font.DemiBold; font.features: { "tnum": 1 }
            Accessible.name: w.name + ", " + T.tr("Time")
            readonly property string shown: Cal.clock(w.minutes)
            onShownChanged: if (parse_() !== w.minutes) text = shown
            Component.onCompleted: text = shown
            function parse_() { return w.parse(text) }
            onTextEdited: if (!wrong && text.replace(/\D/g, "").length >= 3) w.moved(w.day, parse_())
            onActiveFocusChanged: { if (activeFocus) selectAll(); else done() }
            function done() { if (!wrong && parse_() !== w.minutes) w.moved(w.day, parse_()); text = shown }
            Keys.onUpPressed: { w.turn(15); text = shown } Keys.onDownPressed: { w.turn(-15); text = shown }
        }
        WheelHandler { property int sum: 0; onWheel: e => { sum += e.angleDelta.y; const n = Math.trunc(sum / 120); if (n) { sum -= n * 120; w.turn(n * 15); input.text = input.shown } } }
    }
    function grab() { pill.forceActiveFocus() }
    function settle() { input.done() }      // before saving: what was typed last
}
