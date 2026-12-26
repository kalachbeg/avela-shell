import QtQuick
import "I18n.js" as T

// How far the year is: a dot for each day, three bars, or in percent.
Widget {
    id: me
    readonly property var here: Qt.locale()
    readonly property date now: Widgets.now
    readonly property int year: now.getFullYear()
    readonly property int days: (Date.UTC(year + 1, 0, 1) - Date.UTC(year, 0, 1)) / 864e5
    readonly property int day: (Date.UTC(year, now.getMonth(), now.getDate()) - Date.UTC(year, 0, 1)) / 864e5      // 0 is the first
    readonly property real ofDay: (now.getHours() * 60 + now.getMinutes()) / 1440
    readonly property int length: new Date(year, now.getMonth() + 1, 0).getDate()
    readonly property real part: (day + ofDay) / days
    function said(v) { const n = Math.floor(v * 100); return here.name.startsWith("tr") ? "%" + n : n + "%" }
    uses: true
    more: parts.entries
    WidgetParts { id: parts; of: me; all: me.look === "bars" ? [["year", T.tr("Year")], ["month", T.tr("Month")], ["day", T.tr("Day")]] : [["left", T.tr("Days left")]]; usual: ["year", "month", "day", "left"] }
    readonly property var bars3: ["year", "month", "day"].filter(n => parts.has(n))
    words: year + ": " + said(part)
    function hit() { if (!sample) Ui.toggle("history", screen) }
    Loader { anchors.fill: parent; sourceComponent: ({ dots: dots, bars: bars, percent: large })[me.look] ?? dots }

    Component { id: dots; Item {
        id: field
        readonly property bool small: me.size === "s"
        Text { id: name; x: 20; y: 14; text: me.year; color: me.ink; font.family: me.face("grotesk"); font.variableAxes: me.axes("grotesk", Font.Bold); font.pixelSize: field.small ? 19 : 22; font.weight: Font.Bold }
        Text { anchors { right: parent.right; rightMargin: 20; baseline: name.baseline } visible: parts.has("left"); text: field.small ? me.said(me.part) : T.tr(me.days - me.day - 1 === 1 ? "%1 day left" : "%1 days left").replace("%1", me.days - me.day - 1); color: me.dim; font.family: me.face("grotesk"); font.variableAxes: me.axes("grotesk", Font.Medium); font.pixelSize: field.small ? 14 : 15; font.weight: Font.Medium }
        // drawn once a day; the grid takes the most even step that lets all of them in
        Canvas {
            id: sheet; x: 18; y: field.small ? 48 : 54; width: parent.width - 36; height: parent.height - y - 18
            readonly property string key: [me.day, me.days, me.ink, me.tint, width, height].join(" ")
            onKeyChanged: requestPaint()
            onPaint: {
                const c = getContext("2d"), n = me.days, w = width - 4, h = height - 4; c.reset(); if (w < 20 || h < 20) return
                let step = 30; while (Math.floor(w / step) * Math.floor(h / step) < n && step > 3) step -= .1
                const across = Math.ceil(n / Math.floor(h / step)), down = Math.ceil(n / across), sx = across > 1 ? (w - step * .62) / (across - 1) : 0, sy = down > 1 ? (h - step * .62) / (down - 1) : 0, r = step * .31
                for (let i = 0; i < n; i++) {
                    const x = 2 + r + (i % across) * sx, y = 2 + r + Math.floor(i / across) * sy, today = i === me.day
                    c.beginPath(); c.arc(x, y, today ? r * 1.35 : r, 0, 2 * Math.PI); c.fillStyle = today ? me.tint : Qt.alpha(me.ink, i < me.day ? .82 : .17); c.fill()
                }
            }
        }
    } }
    Component { id: bars; Item { Column {
        x: 20; width: parent.width - 40; y: (parent.height - height) / 2 + 2; spacing: 17
        Repeater {
            model: me.bars3
            Item {
                id: one
                required property string modelData
                readonly property string name: modelData === "year" ? me.year : Cal.big(modelData === "month" ? me.here.standaloneMonthName(me.now.getMonth()) : me.here.dayName(me.now.getDay()))
                readonly property real part: modelData === "year" ? me.part : modelData === "month" ? (me.now.getDate() - 1 + me.ofDay) / me.length : me.ofDay
                width: parent.width; height: 43
                WidgetWord { id: number; anchors.right: parent.right; y: 5; text: me.said(one.part); like: "0"; tall: 17; family: me.face("grotesk"); weight: 800; color: me.ink }
                Text { width: number.x - 10; text: one.name; color: me.ink; font.family: me.face("grotesk"); font.variableAxes: me.axes("grotesk", Font.DemiBold); font.pixelSize: 17; font.weight: Font.DemiBold; elide: Text.ElideRight }
                Rectangle { y: 33; width: parent.width; height: 8; radius: 4; color: Qt.alpha(me.ink, .13); Rectangle { height: 8; radius: 4; width: Math.max(8, parent.width * one.part); color: me.tint } }
            }
        }
    } } }
    Component { id: large; Item {
        readonly property bool small: me.size === "s"
        WidgetWord { id: big; x: 21; y: parent.small ? 58 : 24; text: me.said(me.part); like: "0"; family: me.face("wide"); weight: me.weight("wide"); color: me.ink; tall: parent.small ? 58 : 40; most: parent.small ? parent.width - 42 : 190; tight: -.05 }
        Text { x: parent.small ? 20 : big.x + big.implicitWidth + 18; y: parent.small ? 16 : 20; text: me.year; color: me.tint; font.family: me.face("wide"); font.variableAxes: me.axes("wide", Font.DemiBold); font.pixelSize: 17; font.weight: Font.DemiBold }
        Text { x: parent.small ? 20 : big.x + big.implicitWidth + 18; visible: parts.has("left"); y: parent.small ? 150 : 44; width: parent.width - x - 16; text: T.tr(me.days - me.day - 1 === 1 ? "%1 day left" : "%1 days left").replace("%1", me.days - me.day - 1); color: me.dim; font.pixelSize: 14; elide: Text.ElideRight }
        // twelve pieces, one for each month
        Row {
            id: months; x: 20; width: parent.width - 40; spacing: 4; anchors { bottom: parent.bottom; bottomMargin: 20 }
            Repeater { model: 12; Rectangle { required property int index; readonly property real full: index < me.now.getMonth() ? 1 : index > me.now.getMonth() ? 0 : (me.now.getDate() - 1 + me.ofDay) / me.length; width: (months.width - 44) / 12; height: 10; radius: 3; color: Qt.alpha(me.ink, .13); Rectangle { visible: parent.full > 0; height: 10; radius: 3; width: Math.max(4, parent.width * parent.full); color: parent.full < 1 ? me.tint : Qt.alpha(me.ink, .82) } } }
        }
    } }
}
