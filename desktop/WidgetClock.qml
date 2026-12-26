import QtQuick
import QtQuick.Shapes
import "I18n.js" as T
import "Words.js" as Words

// The clock in five designs. It is drawn anew once a minute, with the second hand once a second.
Widget {
    id: me
    readonly property var here: Qt.locale()
    readonly property date now: Widgets.now
    readonly property string form: here.timeFormat(Locale.ShortFormat)
    readonly property bool twelve: /a/i.test(form)
    readonly property string sep: form.includes(".") && !form.includes(":") ? "." : ":"
    readonly property string hour: twelve ? String(now.getHours() % 12 || 12) : /HH/.test(form) ? two(now.getHours()) : String(now.getHours())
    readonly property string minute: two(now.getMinutes())
    readonly property string half: twelve ? now.getHours() < 12 ? here.amText : here.pmText : ""
    // the long date of the language, without the year
    readonly property string date: { const f = here.dateFormat(Locale.LongFormat).replace(/'(den|de|den )' ?/g, "").replace(/[,\s]*(\/|-)?\s*y+('[^']*')?\.?[,\s]*/g, (m, a, b, i, all) => i > 0 && i + m.length < all.length ? " " : ""); return Cal.big(here.toString(now, f).trim()) }
    readonly property string weekday: Cal.big(here.dayName(now.getDay()))
    function two(n) { return String(n).padStart(2, "0") }
    uses: true; seconds: look === "hands" && it.seconds === true
    words: here.toString(now, form) + ", " + date
    more: look === "hands" ? [{ text: T.tr("Second hand"), on: it.seconds === true, run: () => change({ seconds: !(it.seconds === true) }) }] : []
    function hit() { if (!sample) Ui.toggle("history", screen) }
    Loader { id: face; anchors.centerIn: parent; sourceComponent: ({ thin: thin, lines: lines, serif: serif, hands: hands, words: written })[me.look] ?? thin }
    readonly property real pad: look === "hands" ? 0 : plate ? 36 : 4
    // everything is drawn for the middle size and grows or shrinks with the room there is
    readonly property real k: Math.min((width - pad) / Math.max(1, face.item?.wants.width ?? 1), (height - pad * .8) / Math.max(1, face.item?.wants.height ?? 1))

    component Line: Text { color: me.ink; textFormat: Text.PlainText; renderType: Text.CurveRendering; anchors.horizontalCenter: parent.horizontalCenter }

    Component { id: thin; Column {
        readonly property size wants: Qt.size(440, 214)
        spacing: 22 * me.k
        Item {
            anchors.horizontalCenter: parent.horizontalCenter; width: big.width; height: big.height
            Digits { id: big; text: me.hour + ":" + me.minute; size: 142 * me.k; weight: .05; color: me.ink }
            Text { visible: me.twelve; anchors { left: big.right; leftMargin: 10 * me.k; bottom: big.bottom } text: me.half; color: me.dim; font.pixelSize: 22 * me.k }
        }
        Line { text: me.date; font.pixelSize: Math.max(12, 24 * me.k); font.weight: Font.Normal; font.letterSpacing: .4 * me.k }
    } }

    Component { id: lines; Column {
        readonly property size wants: Qt.size(280, 326)
        spacing: 14 * me.k
        Digits { anchors.horizontalCenter: parent.horizontalCenter; text: me.hour; size: 140 * me.k; weight: .19; color: me.ink }
        Digits { anchors.horizontalCenter: parent.horizontalCenter; text: me.minute; size: 140 * me.k; weight: .19; color: me.tint }
        Line { visible: me.size !== "s"; topPadding: 4 * me.k; text: me.weekday + " " + me.now.getDate(); font.pixelSize: 19 * me.k; font.weight: Font.DemiBold }
    } }

    Component { id: serif; Column {
        readonly property size wants: Qt.size(440, 206)
        spacing: -14 * me.k
        Line { text: me.hour + me.sep + me.minute; font.family: "Noto Serif Display"; font.weight: Font.Light; font.pixelSize: 158 * me.k; font.letterSpacing: -2 * me.k; font.features: ({ "lnum": 1 }); lineHeight: .92 }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter; spacing: 14 * me.k
            Rectangle { width: 34 * me.k; height: Math.max(1, me.k); anchors.verticalCenter: parent.verticalCenter; color: me.tint }
            Text { text: me.date; color: me.ink; font.family: "Noto Serif Display"; font.italic: true; font.pixelSize: Math.max(12, 24 * me.k); renderType: Text.CurveRendering }
            Rectangle { width: 34 * me.k; height: Math.max(1, me.k); anchors.verticalCenter: parent.verticalCenter; color: me.tint }
        }
    } }

    Component { id: written; Column {
        id: say
        readonly property size wants: Qt.size(Math.max(first.implicitWidth, second.implicitWidth, last.implicitWidth) / me.held, (first.implicitHeight * .84 + second.implicitHeight + last.implicitHeight) / me.held)
        readonly property var both: Words.time(me.now.getHours(), me.now.getMinutes(), me.here.name, me.twelve)
        Line { id: first; text: Cal.big(say.both[0]); font.family: "Noto Serif Display"; font.weight: Font.DemiBold; font.pixelSize: 88 * me.held; font.letterSpacing: -me.held; lineHeight: .84 }
        Line { id: second; text: say.both[1]; color: me.tint; font.family: "Noto Serif Display"; font.italic: true; font.weight: Font.Light; font.pixelSize: 88 * me.held; font.letterSpacing: -me.held; lineHeight: .9 }
        Line { id: last; topPadding: 8 * me.held; text: me.date; font.pixelSize: Math.max(12, 19 * me.held) }
    } }
    // words differ in length, but the letters keep one size all day
    readonly property real held: Math.min((width - pad) / 470, (height - pad * .8) / 222)

    Component { id: hands; Item {
        id: dial
        readonly property size wants: Qt.size(320, 320)
        readonly property real r: 160 * me.k
        readonly property real s: me.now.getSeconds()
        readonly property real m: me.now.getMinutes() + (me.seconds ? s / 60 : 0)
        width: 2 * r; height: width
        Repeater {
            model: 60
            Rectangle {
                required property int index
                readonly property bool five: index % 5 === 0
                visible: five || me.size !== "s"; width: Math.max(1, (index % 15 === 0 ? 4 : five ? 2.6 : 1.2) * me.k); height: (index % 15 === 0 ? 20 : five ? 13 : 6) * me.k; radius: width / 2; color: me.ink; opacity: five ? .95 : .5
                x: dial.r - width / 2; y: 13 * me.k; antialiasing: true; transform: Rotation { origin { x: width / 2; y: dial.r - 13 * me.k } angle: index * 6 }
            }
        }
        Text { visible: me.size !== "s"; anchors.horizontalCenter: parent.horizontalCenter; y: dial.r * 1.36; text: me.here.dayName(me.now.getDay(), Locale.ShortFormat).replace(".", "") + " " + me.now.getDate(); color: me.dim; font.pixelSize: 17 * me.k; font.weight: Font.DemiBold; renderType: Text.CurveRendering }
        component Hand: Rectangle {
            property real turn; property real wide; property real long; property real tail: 0
            width: wide * me.k; height: (long + tail) * me.k; radius: width / 2; antialiasing: true; x: dial.r - width / 2; y: dial.r - long * me.k
            transform: Rotation { origin { x: width / 2; y: long * me.k } angle: turn }
        }
        Hand { turn: me.now.getHours() % 12 * 30 + dial.m / 2; wide: 11; long: 80; tail: 14; color: me.ink }
        Hand { turn: dial.m * 6; wide: 7; long: 120; tail: 14; color: me.ink }
        Hand { visible: me.seconds; turn: dial.s * 6; wide: 2; long: 132; tail: 26; color: me.tint }
        Rectangle { anchors.centerIn: parent; width: 15 * me.k; height: width; radius: width / 2; color: me.tint; border { width: 2.5 * me.k; color: me.ink } }
    } }
}
