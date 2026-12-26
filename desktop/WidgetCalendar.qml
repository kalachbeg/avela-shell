import QtQuick
import "I18n.js" as T

// The date with what comes next, the month, the week, or today as large as it gets.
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

    component Say: Text { color: me.ink; textFormat: Text.PlainText; elide: Text.ElideRight; font { family: me.face(); variableAxes: me.axes(undefined, Font.DemiBold); pixelSize: 13; weight: Font.DemiBold } }
    component Hush: Say { color: me.dim; font.weight: Font.Medium; font.variableAxes: me.axes(undefined, 500) }
    component Entry: Item {
        id: one
        property var e
        property bool day: true
        width: parent?.width ?? 0; height: 36
        Rectangle { width: 4; height: parent.height - 5; y: 2; radius: 2; color: me.ground === "tint" ? me.ink : Cal.shade(one.e?.colour ?? "") }
        Say { x: 13; width: parent.width - 13; text: one.e ? me.say(one.e) : "" }
        Hush { x: 13; y: 18; width: parent.width - 13; text: one.e ? me.when(one.e) : ""; font.pixelSize: 12; font.features: ({ "tnum": 1 }) }
    }
    component Nothing: Row {
        spacing: 7
        WidgetSymbol { size: 14; name: "checkmark-symbolic"; color: me.dim; anchors.verticalCenter: parent.verticalCenter }
        Hush { text: T.tr("Nothing planned") }
    }

    // ---- the day
    Item {
        visible: me.look === "day"; anchors { fill: parent; margins: 20; topMargin: 18; bottomMargin: 18 }
        Column {
            visible: me.size !== "l"; spacing: 11
            Say { text: me.weekday; color: me.tint; font.pixelSize: 15 }
            Figure { x: -2; text: me.now.getDate(); size: me.size === "s" ? 56 : 64; spacing: -.03; family: me.face(); weight: me.it.face ? me.weight() : Font.Light; color: me.ink }
            Hush { visible: me.size === "m"; text: me.month; font.pixelSize: 14 }
        }
        Row {
            visible: me.size === "l"; spacing: 18; y: 4
            Figure { text: me.now.getDate(); size: 58; spacing: -.03; family: me.face(); weight: me.it.face ? me.weight() : Font.Light; color: me.ink }
            Column {
                anchors.verticalCenter: parent.verticalCenter; spacing: 1
                Say { text: me.weekday; color: me.tint; font.pixelSize: 19 }
                Hush { text: me.month + " " + me.now.getFullYear(); font.pixelSize: 14 }
            }
        }
        Rectangle { visible: me.size === "l"; y: 84; width: parent.width; height: 1; color: Qt.alpha(me.ink, .13) }
        Column {
            readonly property int most: me.size === "s" ? 1 : me.size === "m" ? 4 : 4
            visible: me.next.length > 0; anchors.bottom: me.size === "s" ? parent.bottom : undefined; x: me.size === "m" ? 132 : 0; y: me.size === "l" ? 106 : 1; width: parent.width - x; spacing: me.size === "l" ? 17 : 15
            Repeater { model: me.next.slice(0, parent.most); Entry { required property var modelData; e: modelData } }
        }
        Nothing { visible: !me.next.length; anchors.bottom: me.size === "s" ? parent.bottom : undefined; x: me.size === "m" ? 132 : 0; y: me.size === "l" ? 108 : 2 }
    }

    // ---- the week: today stands out, a dot where something is planned
    Item {
        id: week
        visible: me.look === "week"; anchors { fill: parent; margins: 12; leftMargin: 14; rightMargin: 14 }
        readonly property bool tall: me.size === "l"
        readonly property date start: Cal.shift(me.now, -((me.now.getDay() - me.here.firstDayOfWeek % 7 + 7) % 7))
        readonly property real one: width / 7
        Say { visible: week.tall; x: 8; y: 6; text: me.month; color: me.tint; font.pixelSize: 17 }
        Repeater {
            model: me.look === "week" ? 7 : 0
            Rectangle {
                id: d
                required property int index
                readonly property date day: Cal.shift(week.start, index)
                readonly property string key: Cal.iso(day)
                readonly property bool now: key === me.today
                readonly property string mark: { const e = [...Cal.month, ...me.next].find(e => e.first <= key && e.last >= key); return e ? e.colour || " " : "" }
                x: index * week.one + 2; y: week.tall ? 40 : 0; width: week.one - 4; height: 86; radius: Math.min(width / 2, 15); color: now ? me.tint : "transparent"
                readonly property color pen: now ? me.ground === "tint" ? me.back : Theme.textOn(me.tint) : me.ink
                Hush { anchors.horizontalCenter: parent.horizontalCenter; y: 12; text: me.here.dayName(d.day.getDay(), Locale.ShortFormat).replace(".", "").slice(0, 2); color: d.now ? d.pen : me.dim; font.pixelSize: 12 }
                Say { anchors.horizontalCenter: parent.horizontalCenter; y: 32; text: d.day.getDate(); color: d.pen; opacity: d.key < me.today ? .55 : 1; font.pixelSize: 21; font.features: ({ "tnum": 1 }) }
                Rectangle { visible: d.mark !== ""; anchors.horizontalCenter: parent.horizontalCenter; y: 68; width: 6; height: 6; radius: 3; color: d.now || me.ground === "tint" ? d.pen : Cal.shade(d.mark.trim()) }
            }
        }
        Row {
            visible: week.tall; x: 8; y: 146; width: parent.width - 16; spacing: 20
            Repeater { model: week.tall ? me.next.slice(0, 2) : []; Item { required property var modelData; width: (parent.width - 20) / 2; height: 36; Entry { width: parent.width; e: parent.modelData } } }
            Nothing { visible: !me.next.length }
        }
    }

    // ---- today, as large as it gets
    Item {
        visible: me.look === "date"; anchors { fill: parent; margins: me.size === "s" ? 18 : 26 }
        Row {
            width: parent.width
            Say { width: parent.width / 2; text: me.weekday; color: me.tint; font.family: me.face("tall"); font.variableAxes: me.axes("tall", 700); font.weight: Font.Bold; font.pixelSize: me.size === "s" ? 20 : 30 }
            Say { width: parent.width / 2; horizontalAlignment: Text.AlignRight; text: me.here.monthName(me.now.getMonth(), me.size === "s" ? Locale.ShortFormat : Locale.LongFormat).replace(".", ""); font.family: me.face("tall"); font.variableAxes: me.axes("tall", 700); font.weight: Font.Bold; font.pixelSize: me.size === "s" ? 20 : 30 }
        }
        Figure { anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter } text: me.now.getDate(); size: me.size === "s" ? 146 : 226; spacing: -.01; family: me.face("tall"); weight: me.weight("tall"); color: me.ink }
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
        Say { x: (sheet.cw - 16) / 2 - 2; text: me.month; color: me.tint; font.pixelSize: me.wide ? 18 : 14 }
        Repeater {
            model: 7
            Text { required property int index; x: index * sheet.cw; y: sheet.head - (me.wide ? 24 : 17); width: sheet.cw; horizontalAlignment: Text.AlignHCenter; text: me.here.dayName((sheet.first + index) % 7, Locale.NarrowFormat).toUpperCase(); color: me.dim; font { family: me.face(); variableAxes: me.axes(undefined, Font.DemiBold); pixelSize: me.wide ? 12 : 10; weight: Font.DemiBold } }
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
                Rectangle { visible: cell.now; anchors.centerIn: parent; width: Math.min(parent.width, parent.height, 34) - 1; height: width; radius: width / 2; color: me.tint }
                Text { visible: cell.here; anchors.centerIn: parent; text: cell.day.getDate(); color: cell.now ? me.ground === "tint" ? me.back : Theme.textOn(me.tint) : me.ink; opacity: cell.now || cell.key > me.today ? 1 : .55; font { family: me.face(); variableAxes: me.axes(undefined, cell.now ? Font.Bold : Font.Medium); pixelSize: me.wide ? 14 : 11; weight: cell.now ? Font.Bold : Font.Medium; features: ({ "tnum": 1 }) } }
                Rectangle { visible: cell.here && cell.key in sheet.marks && !cell.now; anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: me.wide ? 3 : 0 } width: me.wide ? 5 : 3; height: width; radius: width / 2; color: me.ground === "tint" ? me.ink : Cal.shade(sheet.marks[cell.key] ?? "") }
            }
        }
    }
}
