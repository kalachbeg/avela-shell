import QtQuick
import "I18n.js" as T

// The weather of the town that was chosen in the calendar panel: now, the next hours, the next days. It is asked for no more often than there.
Widget {
    id: me
    readonly property bool open: look === "open"
    readonly property var st: sample && !Forecast.st.now ? example : Forecast.st
    readonly property var now: st.now
    readonly property string town: sample && !Forecast.town ? T.tr("Your town") : Forecast.town?.name ?? ""
    readonly property var today: st.days[0] ?? null
    readonly property var example: ({ now: { t: 8, code: 1, day: true }, problem: "",
        hours: [[14, 8, 1], [15, 8, 2], [16, 7, 2], [17, 6, 61], [18, 5, 61], [19, 5, 3]].map(h => ({ hour: h[0] + ":00", t: h[1], code: h[2], day: h[0] < 17 })),
        days: [[1, 9, 1], [2, 8, 61], [0, 6, 2], [-2, 4, 71], [1, 7, 0]].map((d, i) => ({ date: Cal.iso(Cal.shift(new Date(), i)), low: d[0], high: d[1], code: d[2], rain: 0 })) })
    readonly property bool asks: seen && !sample
    onAsksChanged: Forecast.eyes += asks ? 1 : -1
    Component.onDestruction: if (asks) Forecast.eyes--
    words: now ? town + ": " + Forecast.degrees(now.t) + ", " + Forecast.words(now.code) : T.tr("Choose a town")
    function hit() { if (!sample) Ui.toggle("history", screen) }

    component Sign: Icon { property var of; name: of ? Forecast.sign(of.code, of.day ?? true) : ""; fallback: "weather-none-available" }
    // no town yet, or nothing heard yet
    Column {
        visible: !me.now; anchors.centerIn: parent; width: parent.width - 28; spacing: 8
        Icon { anchors.horizontalCenter: parent.horizontalCenter; implicitSize: me.size === "s" && me.open ? 38 : 60; name: Forecast.town ? "weather-none-available" : "weather-few-clouds" }
        Text { width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.Wrap; color: me.ink; font.pixelSize: 13; font.weight: Font.DemiBold; text: !Forecast.town ? T.tr("Choose a town") : me.st.problem === "offline" ? T.tr("No network") : me.st.problem ? T.tr("The weather service does not answer") : T.tr("Fetching the weather") }
    }

    readonly property bool dry: !now
    readonly property string degrees: now ? Forecast.degrees(now.t) : ""
    readonly property string sky: now ? Forecast.words(now.code) : ""
    component Say: Text { color: me.ink; textFormat: Text.PlainText; elide: Text.ElideRight; font { family: me.face(); variableAxes: me.axes(undefined, Font.DemiBold); pixelSize: 13; weight: Font.DemiBold } }
    component Hush: Say { color: me.dim; font.weight: Font.Medium; font.variableAxes: me.axes(undefined, 500); font.features: ({ "tnum": 1 }) }
    component Large: Figure { text: me.degrees; family: me.face(); weight: me.it.face ? me.weight() : Font.Light; spacing: -.03; color: me.ink }
    component Range: Row {
        visible: !!me.today; spacing: 9
        Hush { text: me.today ? "↑ " + Forecast.degrees(me.today.high) : "" }
        Hush { text: me.today ? "↓ " + Forecast.degrees(me.today.low) : "" }
    }

    // ---- straight on the wallpaper
    Row {
        visible: !me.dry && me.look === "open"; anchors.centerIn: parent; spacing: me.size === "s" ? 12 : 22
        Sign { of: me.now; implicitSize: me.size === "s" ? 74 : 132; anchors.verticalCenter: parent.verticalCenter }
        Column {
            anchors.verticalCenter: parent.verticalCenter; spacing: me.size === "s" ? 9 : 14
            Large { size: me.size === "s" ? 38 : 68 }
            Column {
                spacing: 1
                Say { text: me.sky; font.pixelSize: me.size === "s" ? 13 : 17 }
                Hush { visible: me.size !== "s"; text: me.town; font.pixelSize: 14 }
            }
        }
    }

    // ---- the card
    Item {
        visible: !me.dry && me.look === "plate"; anchors { fill: parent; margins: 20; topMargin: 17; bottomMargin: 17 }
        Say { width: parent.width - 74; text: me.town; font.pixelSize: 14 }
        Large { id: big; x: -2; y: 34; size: me.size === "s" ? 46 : 48 }
        Sign { of: me.now; anchors { right: parent.right; rightMargin: -5 } y: -3; implicitSize: me.size === "s" ? 66 : 74 }
        Column {
            visible: me.size === "s"; anchors.bottom: parent.bottom; width: parent.width; spacing: 3
            Say { width: parent.width; text: me.sky; font.pixelSize: 14 }
            Range { }
        }
        Column {
            visible: me.size !== "s"; x: big.width + 14; width: parent.width - x - 82; y: 40; spacing: 3
            Say { width: parent.width; text: me.sky }
            Range { }
        }
        Row {
            id: strip; visible: me.size !== "s"; y: 114; width: parent.width
            Repeater {
                model: me.st.hours.slice(0, 6)
                Item {
                    id: h
                    required property var modelData
                    width: strip.width / 6; height: 78
                    Hush { anchors.horizontalCenter: parent.horizontalCenter; text: Forecast.hour(h.modelData.hour); font.pixelSize: 11 }
                    Sign { of: h.modelData; anchors.horizontalCenter: parent.horizontalCenter; y: 19; implicitSize: 30 }
                    Say { anchors.horizontalCenter: parent.horizontalCenter; y: 55; text: Forecast.degrees(h.modelData.t); font.features: ({ "tnum": 1 }) }
                }
            }
        }
        Column {
            id: days; visible: me.size === "l"; y: 206; width: parent.width
            readonly property real low: Math.min(...me.st.days.map(d => d.low))
            readonly property real whole: Math.max(1, Math.max(...me.st.days.map(d => d.high)) - low)
            Repeater {
                model: me.st.days.slice(0, 5)
                Item {
                    id: d
                    required property var modelData
                    required property int index
                    width: parent.width; height: 45
                    Rectangle { width: parent.width; height: 1; color: Qt.alpha(me.ink, .1) }
                    Say { anchors.verticalCenter: parent.verticalCenter; width: 56; text: d.modelData.date === Cal.iso(Widgets.now) ? T.tr("Today") : Cal.big(Forecast.here.toString(Cal.day(d.modelData.date), "ddd").replace(".", "")) }
                    Sign { of: ({ code: d.modelData.code }); x: 60; anchors.verticalCenter: parent.verticalCenter; implicitSize: 28 }
                    Hush { x: 96; width: 34; anchors.verticalCenter: parent.verticalCenter; horizontalAlignment: Text.AlignRight; text: Forecast.degrees(d.modelData.low) }
                    Rectangle {
                        id: track; x: 142; width: parent.width - 142 - 42; height: 5; radius: 2.5; anchors.verticalCenter: parent.verticalCenter; color: Qt.alpha(me.ink, .12)
                        Rectangle { x: (d.modelData.low - days.low) / days.whole * (parent.width - 6); width: 6 + (d.modelData.high - d.modelData.low) / days.whole * (parent.width - 6); height: 5; radius: 2.5; color: me.tint }
                    }
                    Say { anchors { right: parent.right; verticalCenter: parent.verticalCenter } text: Forecast.degrees(d.modelData.high); font.features: ({ "tnum": 1 }) }
                }
            }
        }
    }

    // ---- the day as a line: how warm it gets, and when
    Item {
        id: through
        visible: !me.dry && me.look === "curve"; anchors { fill: parent; margins: 20; topMargin: 18; bottomMargin: 15 }
        readonly property var hours: { const l = me.st.hours, n = me.size === "l" ? 8 : 6, step = l.length >= n * 3 ? 3 : l.length >= n * 2 ? 2 : 1; return l.filter((_, i) => i % step === 0).slice(0, n) }
        readonly property real one: width / Math.max(1, hours.length)
        readonly property real low: Math.min(...hours.map(h => h.t))
        readonly property real span: Math.max(4, Math.max(...hours.map(h => h.t)) - low)
        readonly property var points: hours.map((h, i) => Qt.point((i + .5) * one, 26 + (1 - (h.t - low) / span) * (field.height - 40)))
        Large { id: warm; x: -2; y: 1; size: 40; weight: me.it.face ? me.weight() : Font.Normal }
        Column {
            x: warm.width + 14; y: 0; width: parent.width - x - 60; spacing: 1
            Say { width: parent.width; text: me.sky; font.pixelSize: 14 }
            Hush { width: parent.width; text: me.town }
        }
        Sign { of: me.now; anchors { right: parent.right; rightMargin: -4 } y: -9; implicitSize: 58 }
        Item {
            id: field; y: 58; width: parent.width; height: parent.height - y - 20
            WidgetCurve { anchors.fill: parent; points: through.points; ink: me.tint }
            Repeater {
                model: through.hours
                Item {
                    id: p
                    required property var modelData
                    required property int index
                    readonly property point at: through.points[index] ?? Qt.point(0, 0)
                    x: at.x; y: at.y
                    Rectangle { visible: p.index === 0; anchors.centerIn: parent; width: 11; height: 11; radius: 5.5; color: me.tint; border { width: 2.5; color: me.ground === "none" ? me.ink : me.back } }
                    Say { anchors.horizontalCenter: parent.horizontalCenter; y: -25; text: Forecast.degrees(p.modelData.t); font.features: ({ "tnum": 1 }) }
                }
            }
        }
        Repeater { model: through.hours; Hush { required property var modelData; required property int index; x: (index + .5) * through.one - width / 2; anchors.bottom: parent.bottom; text: Forecast.hour(modelData.hour); font.pixelSize: 11 } }
    }

    // ---- set like the title of a page
    Item {
        id: page
        visible: !me.dry && me.look === "type"; anchors { fill: parent; margins: me.size === "l" ? 28 : 20 }
        Figure { id: huge; x: -3; text: me.degrees; size: me.size === "s" ? 72 : me.size === "m" ? 88 : 136; spacing: -.05; family: me.face("grotesk"); weight: me.weight("grotesk"); color: me.ink }
        Sign { visible: me.size !== "s"; of: me.now; anchors { right: parent.right; rightMargin: -6 } y: -6; implicitSize: me.size === "l" ? 116 : 88 }
        Column {
            anchors.bottom: parent.bottom; width: parent.width; spacing: me.size === "l" ? 6 : 2; bottomPadding: -4
            Text { width: parent.width; text: me.sky; color: me.tint; elide: Text.ElideRight; lineHeight: .9; wrapMode: Text.Wrap; maximumLineCount: me.size === "s" ? 2 : 1; renderType: Text.CurveRendering; font { family: me.face("serif"); variableAxes: me.axes("serif", me.weight("serif")); weight: me.weight("serif"); italic: me.face("serif") === Faces.family("serif"); pixelSize: me.size === "s" ? 25 : me.size === "m" ? 34 : 50 } }
            Row {
                spacing: 14
                Say { text: me.town; width: Math.min(implicitWidth, page.width - 110) }
                Range { }
            }
        }
    }
}
