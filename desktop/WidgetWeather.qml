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

    // ---- straight on the wallpaper
    Row {
        visible: !!me.now && me.open; anchors.centerIn: parent; spacing: me.size === "s" ? 10 : 18
        Sign { of: me.now; implicitSize: me.size === "s" ? 72 : 128; anchors.verticalCenter: parent.verticalCenter }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            Text { text: me.now ? Forecast.degrees(me.now.t) : ""; color: me.ink; font.pixelSize: me.size === "s" ? 46 : 84; font.weight: Font.Light; font.letterSpacing: -2; lineHeight: .9; renderType: Text.CurveRendering }
            Text { text: me.now ? Forecast.words(me.now.code) : ""; color: me.ink; font.pixelSize: me.size === "s" ? 13 : 17; font.weight: Font.DemiBold }
            Text { visible: me.size !== "s"; text: me.town; color: me.dim; font.pixelSize: 14; textFormat: Text.PlainText }
        }
    }

    // ---- the card
    Item {
        visible: !!me.now && !me.open; anchors { fill: parent; margins: 18; topMargin: 15; bottomMargin: 15 }
        Text { width: parent.width - 66; text: me.town; color: me.ink; font.pixelSize: 14; font.weight: Font.DemiBold; elide: Text.ElideRight; textFormat: Text.PlainText }
        Text { x: -3; y: 14; text: me.now ? Forecast.degrees(me.now.t) : ""; color: me.ink; font.pixelSize: 60; font.weight: Font.Light; font.letterSpacing: -2; renderType: Text.CurveRendering }
        Sign { of: me.now; anchors { right: parent.right; rightMargin: -4 } y: me.size === "s" ? 2 : 0; implicitSize: me.size === "s" ? 64 : 78 }
        Column {
            visible: me.size === "s"; anchors.bottom: parent.bottom; width: parent.width; spacing: 2
            Text { width: parent.width; text: me.now ? Forecast.words(me.now.code) : ""; color: me.ink; font.pixelSize: 14; font.weight: Font.DemiBold; elide: Text.ElideRight }
            Range { }
        }
        component Range: Text { visible: !!me.today; text: me.today ? "↑ " + Forecast.degrees(me.today.high) + "   ↓ " + Forecast.degrees(me.today.low) : ""; color: me.dim; font.pixelSize: 13; font.features: { "tnum": 1 } }
        Column {
            visible: me.size !== "s"; anchors { right: parent.right; rightMargin: 88 } y: 32; spacing: 1
            Text { anchors.right: parent.right; width: Math.min(implicitWidth, 120); text: me.now ? Forecast.words(me.now.code) : ""; color: me.ink; font.pixelSize: 13; font.weight: Font.DemiBold; elide: Text.ElideRight }
            Range { anchors.right: parent.right; font.pixelSize: 12 }
        }
        Row {
            id: strip; visible: me.size !== "s"; y: 112; width: parent.width
            Repeater {
                model: me.st.hours.slice(0, 6)
                Item {
                    id: h
                    required property var modelData
                    width: strip.width / 6; height: 78
                    Text { anchors.horizontalCenter: parent.horizontalCenter; text: Forecast.hour(h.modelData.hour); color: me.dim; font.pixelSize: 11; font.features: { "tnum": 1 } }
                    Sign { of: h.modelData; anchors.horizontalCenter: parent.horizontalCenter; y: 20; implicitSize: 30 }
                    Text { anchors.horizontalCenter: parent.horizontalCenter; y: 56; text: Forecast.degrees(h.modelData.t); color: me.ink; font.pixelSize: 13; font.weight: Font.DemiBold; font.features: { "tnum": 1 } }
                }
            }
        }
        Column {
            id: days; visible: me.size === "l"; y: 204; width: parent.width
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
                    Text { anchors.verticalCenter: parent.verticalCenter; width: 56; text: d.modelData.date === Cal.iso(Widgets.now) ? T.tr("Today") : Cal.big(Forecast.here.toString(Cal.day(d.modelData.date), "ddd").replace(".", "")); color: me.ink; font.pixelSize: 13; font.weight: Font.DemiBold; elide: Text.ElideRight }
                    Sign { of: ({ code: d.modelData.code }); x: 62; anchors.verticalCenter: parent.verticalCenter; implicitSize: 28 }
                    Text { x: 98; width: 34; anchors.verticalCenter: parent.verticalCenter; horizontalAlignment: Text.AlignRight; text: Forecast.degrees(d.modelData.low); color: me.dim; font.pixelSize: 13; font.features: { "tnum": 1 } }
                    Rectangle {
                        id: track; x: 144; width: parent.width - 144 - 42; height: 5; radius: 2.5; anchors.verticalCenter: parent.verticalCenter; color: Qt.alpha(me.ink, .12)
                        Rectangle { x: (d.modelData.low - days.low) / days.whole * (parent.width - 6); width: 6 + (d.modelData.high - d.modelData.low) / days.whole * (parent.width - 6); height: 5; radius: 2.5; color: Theme.fill }
                    }
                    Text { anchors { right: parent.right; verticalCenter: parent.verticalCenter } text: Forecast.degrees(d.modelData.high); color: me.ink; font.pixelSize: 13; font.weight: Font.DemiBold; font.features: { "tnum": 1 } }
                }
            }
        }
    }
}
