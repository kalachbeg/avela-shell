import QtQuick
import "I18n.js" as T

// The date with what comes next, or the month.
Widget {
    id: me
    readonly property var here: Qt.locale()
    readonly property date now: Widgets.now
    readonly property string today: Cal.iso(now)
    // what is over is no longer next
    readonly property var next: sample && !Cal.soon.length ? example : coming
    readonly property var example: [[T.tr("Dinner with friends"), 0, 19, "palevioletred"], [T.tr("Dentist"), 1, 10, "darksalmon"], [T.tr("Football"), 3, 17, "cornflowerblue"]].map(e => { const d = Cal.iso(Cal.shift(now, e[1])); return { title: e[0], first: d, last: d, start: d + "T" + e[2] + ":00", end: d + "T" + (e[2] + 1) + ":00", colour: e[3] } })
    readonly property var coming: { const t = today + "T" + String(now.getHours()).padStart(2, "0") + ":" + String(now.getMinutes()).padStart(2, "0"); return Cal.soon.filter(e => !e.done && (e.allday ? e.last >= today : e.end >= t)) }
    readonly property string weekday: Cal.big(here.dayName(now.getDay()))
    readonly property string month: Cal.big(here.standaloneMonthName(now.getMonth()))
    readonly property bool wide: size !== "s"
    uses: true
    words: weekday + " " + now.getDate() + ". " + month + (next.length ? ", " + T.tr("Next") + ": " + say(next[0]) + " " + when(next[0]) : "")
    onTodayChanged: if (seen && !sample) Cal.look()
    Component.onCompleted: if (!Colours.st.palette?.length) Colours.refresh()      // for the colours of the entries
    readonly property bool asks: seen && !sample
    onAsksChanged: Cal.eyes += asks ? 1 : -1
    Component.onDestruction: if (asks) Cal.eyes--
    function hit() { if (!sample) Ui.toggle("history", screen) }
    function say(e) { return e.title || T.tr("Untitled") }
    function when(e) { const d = Cal.near(e.first < today ? today : e.first); return e.allday ? d : d + " " + Cal.time(e, e.first) }

    component Entry: Item {
        id: one
        property var e
        property bool day: true
        width: parent?.width ?? 0; height: 36
        Rectangle { width: 3; height: parent.height - 4; y: 2; radius: 1.5; color: Cal.shade(one.e?.colour ?? "") }
        Text { x: 12; width: parent.width - 12; text: one.e ? me.say(one.e) : ""; color: me.ink; font.pixelSize: 13; font.weight: Font.DemiBold; elide: Text.ElideRight; textFormat: Text.PlainText }
        Text { x: 12; y: 18; width: parent.width - 12; text: one.e ? me.when(one.e) : ""; color: me.dim; font.pixelSize: 11; elide: Text.ElideRight; font.features: { "tnum": 1 } }
    }
    component Nothing: Row {
        spacing: 7
        Icon { implicitSize: 15; name: "checkmark-symbolic"; anchors.verticalCenter: parent.verticalCenter; opacity: .7 }
        Text { text: T.tr("Nothing planned"); color: me.dim; font.pixelSize: 12 }
    }

    // ---- the day
    Item {
        visible: me.look === "day"; anchors { fill: parent; margins: 18; topMargin: 15; bottomMargin: 16 }
        Column {
            id: date; width: me.size === "m" ? 112 : parent.width
            Text { visible: me.size !== "l"; text: me.weekday; color: me.tint; font.pixelSize: 15; font.weight: Font.DemiBold }
            Text { x: -4; topPadding: -8; bottomPadding: -6; text: me.now.getDate(); color: me.ink; font.pixelSize: me.size === "s" ? 76 : 84; font.weight: Font.Light; font.letterSpacing: -3; renderType: Text.CurveRendering }
            Text { visible: me.size === "m"; text: me.month; color: me.dim; font.pixelSize: 14 }
        }
        Column {
            visible: me.size === "l"; x: 122; y: 26; width: parent.width - x
            Text { text: me.weekday; color: me.tint; font.pixelSize: 19; font.weight: Font.DemiBold }
            Text { text: me.month + " " + me.now.getFullYear(); color: me.dim; font.pixelSize: 14 }
        }
        Rectangle { visible: me.size === "l"; y: 104; width: parent.width; height: 1; color: Qt.alpha(me.ink, .13) }
        Rectangle { visible: me.size === "m"; x: 124; width: 1; height: parent.height; color: Qt.alpha(me.ink, .13) }
        Column {
            readonly property int most: me.size === "s" ? 1 : 4
            visible: me.next.length > 0; anchors.bottom: me.size === "m" ? undefined : parent.bottom; x: me.size === "m" ? 142 : 0; y: 2; width: parent.width - x; spacing: me.size === "l" ? 12 : 13
            Repeater { model: me.next.slice(0, parent.most); Entry { required property var modelData; e: modelData } }
        }
        Nothing { visible: !me.next.length; anchors.bottom: me.size === "m" ? undefined : parent.bottom; anchors.verticalCenter: me.size === "m" ? parent.verticalCenter : undefined; x: me.size === "m" ? 142 : 0 }
    }

    // ---- the month
    Item {
        id: sheet
        visible: me.look === "month"; anchors { fill: parent; margins: me.wide ? 18 : 13; topMargin: me.wide ? 15 : 12 }
        readonly property int first: me.here.firstDayOfWeek % 7
        readonly property date one: new Date(me.now.getFullYear(), me.now.getMonth(), 1)
        readonly property date start: Cal.shift(one, -((one.getDay() - first + 7) % 7))
        readonly property int rows: Math.ceil((((one.getDay() - first + 7) % 7) + new Date(me.now.getFullYear(), me.now.getMonth() + 1, 0).getDate()) / 7)
        readonly property var marks: { const r = {}; for (const e of Cal.month) for (let d = Cal.day(e.first), n = 0; Cal.iso(d) <= e.last && n < 45; d = Cal.shift(d, 1), n++) r[Cal.iso(d)] = r[Cal.iso(d)] ?? e.colour ?? ""; return r }
        readonly property real head: me.wide ? 58 : 38
        readonly property real cw: width / 7
        readonly property real ch: (height - head) / rows
        Text { x: (sheet.cw - 16) / 2 - 2; text: me.month; color: me.tint; font.pixelSize: me.wide ? 17 : 13; font.weight: Font.DemiBold }
        Repeater {
            model: 7
            Text { required property int index; x: index * sheet.cw; y: sheet.head - (me.wide ? 24 : 17); width: sheet.cw; horizontalAlignment: Text.AlignHCenter; text: me.here.dayName((sheet.first + index) % 7, Locale.NarrowFormat).toUpperCase(); color: me.dim; font.pixelSize: me.wide ? 12 : 10; font.weight: Font.DemiBold }
        }
        Repeater {
            model: sheet.rows * 7
            Item {
                id: cell
                required property int index
                readonly property date day: Cal.shift(sheet.start, index)
                readonly property string key: Cal.iso(day)
                readonly property bool here: day.getMonth() === me.now.getMonth()
                readonly property bool now: key === me.today
                x: index % 7 * sheet.cw; y: sheet.head + Math.floor(index / 7) * sheet.ch; width: sheet.cw; height: sheet.ch
                Rectangle { visible: cell.now; anchors.centerIn: parent; width: Math.min(parent.width, parent.height, 34) - 1; height: width; radius: width / 2; color: Theme.solid }
                Text { visible: cell.here; anchors.centerIn: parent; text: cell.day.getDate(); color: cell.now ? Theme.dark : me.ink; opacity: cell.now || cell.key > me.today ? 1 : .55; font.pixelSize: me.wide ? 14 : 11; font.weight: cell.now ? Font.Bold : Font.Medium; font.features: { "tnum": 1 } }
                Rectangle { visible: cell.here && cell.key in sheet.marks && !cell.now; anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: me.wide ? 3 : 0 } width: me.wide ? 5 : 3; height: width; radius: width / 2; color: Cal.shade(sheet.marks[cell.key] ?? "") }
            }
        }
    }
}
