import QtQuick
import "I18n.js" as T

// The weather: now, the next hours, five days. Without a town it asks for one.
CalCard {
    id: card
    property bool setting: false
    readonly property var st: Forecast.st
    readonly property var now: st.now
    readonly property bool asks: !Forecast.town
    readonly property real low: Math.min(...st.days.map(d => d.low))
    readonly property real high: Math.max(...st.days.map(d => d.high))
    function back() { if (!setting) return false; setting = false; return true }

    // no town yet
    Column {
        visible: card.asks; x: 18; y: 40; width: parent.width - 36; spacing: 6
        Icon { anchors.horizontalCenter: parent.horizontalCenter; implicitSize: 72; name: "weather-few-clouds" }
        Text { width: parent.width; topPadding: 4; text: T.tr("Weather"); color: Theme.ink; font.pixelSize: 15; font.weight: Font.DemiBold; horizontalAlignment: Text.AlignHCenter }
        Text { width: parent.width; text: T.tr("Which town? The name and the place you pick go to Open-Meteo, nothing else."); color: Theme.dim; font.pixelSize: 12; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.Wrap }
    }
    ForecastTown { visible: card.asks; x: 14; y: 206; width: parent.width - 28; height: 240 }

    // settings
    Item {
        visible: !card.asks && card.setting; anchors { fill: parent; margins: 14; topMargin: 10; rightMargin: 12 }
        Text { x: 4; height: 30; verticalAlignment: Text.AlignVCenter; text: T.tr("Weather"); color: Theme.ink; font.pixelSize: 15; font.weight: Font.DemiBold }
        CalRound { anchors.right: parent.right; icon: "window-close-symbolic"; tip: T.tr("Go back"); onHit: card.setting = false }
        Rectangle {
            y: 42; width: parent.width; height: 50; radius: 12; color: Qt.alpha(Theme.ink, .06)
            Icon { id: pin; x: 12; anchors.verticalCenter: parent.verticalCenter; implicitSize: 18; name: "mark-location"; fallback: "edit-find" }
            Column { anchors { left: pin.right; leftMargin: 10; right: off.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
                Text { width: parent.width; text: Forecast.town?.name ?? ""; color: Theme.ink; font.pixelSize: 13; font.weight: Font.DemiBold; elide: Text.ElideRight; textFormat: Text.PlainText }
                Text { width: parent.width; text: Forecast.town?.area ?? ""; color: Theme.dim; font.pixelSize: 11; elide: Text.ElideRight; textFormat: Text.PlainText } }
            CalChip { id: off; anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter } text: T.tr("Remove"); onHit: { card.setting = false; Forecast.forget() } }
        }
        Item {
            y: 100; width: parent.width; height: 40
            Text { x: 4; width: parent.width - 60; anchors.verticalCenter: parent.verticalCenter; text: T.tr("Show beside the clock"); color: Theme.ink; font.pixelSize: 13; elide: Text.ElideRight }
            SetSwitch { anchors { right: parent.right; verticalCenter: parent.verticalCenter } name: T.tr("Show beside the clock"); on: Forecast.bar; onHit: Forecast.setBar(!Forecast.bar) }
        }
        ForecastTown { id: other; y: 150; width: parent.width; height: 280; onPicked: card.setting = false }
        onVisibleChanged: if (visible) other.start()
    }

    // the weather
    Item {
        visible: !card.asks && !card.setting; anchors.fill: parent
        Text { x: 18; y: 10; height: 30; width: parent.width - 70; verticalAlignment: Text.AlignVCenter; text: Forecast.town?.name ?? ""; color: Theme.ink; font.pixelSize: 15; font.weight: Font.DemiBold; elide: Text.ElideRight; textFormat: Text.PlainText }
        CalRound { anchors { right: parent.right; rightMargin: 12 } y: 10; icon: "configure-symbolic"; tip: T.tr("Weather") + ": " + T.tr("Settings"); onHit: card.setting = true }
        Column {
            visible: !card.now; anchors.centerIn: parent; width: parent.width - 40; spacing: 10
            Icon { anchors.horizontalCenter: parent.horizontalCenter; implicitSize: 64; name: "weather-none-available" }
            Text { width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.Wrap; color: Theme.dim; font.pixelSize: 13; text: card.st.problem === "offline" ? T.tr("No network") : card.st.problem ? T.tr("The weather service does not answer") : T.tr("Fetching the weather") }
        }
        Item {
            visible: !!card.now; anchors.fill: parent
            Accessible.role: Accessible.StaticText; Accessible.name: card.now ? Forecast.town?.name + ": " + Forecast.degrees(card.now.t) + ", " + Forecast.words(card.now.code) : ""
            Icon { x: 14; y: 44; implicitSize: 76; name: card.now ? Forecast.sign(card.now.code, card.now.day) : ""; fallback: "weather-none-available" }
            Text { id: big; x: 104; y: 38; text: card.now ? Forecast.degrees(card.now.t) : ""; color: Theme.ink; font.pixelSize: 50; font.weight: Font.Light; font.letterSpacing: -1 }
            Column {
                x: 107; y: 98; width: parent.width - 120
                Text { width: parent.width; text: card.now ? Forecast.words(card.now.code) : ""; color: Theme.ink; font.pixelSize: 13; font.weight: Font.DemiBold; elide: Text.ElideRight }
            }
            Text {
                x: 18; y: 126; width: parent.width - 36; color: Theme.dim; font.pixelSize: 11; elide: Text.ElideRight
                text: card.now ? [card.now.feels === null ? "" : T.tr("Feels like") + " " + Forecast.degrees(card.now.feels), card.now.wind === null ? "" : T.tr("Wind") + " " + Forecast.wind(card.now.wind), card.now.wet === null ? "" : T.tr("Humidity") + " " + Math.round(card.now.wet) + "%"].filter(t => t).join("  ·  ") : ""
            }
            Rectangle {
                id: strip; x: 12; y: 150; width: parent.width - 24; height: 80; radius: 12; color: Qt.alpha(Theme.ink, .06)
                Row {
                    x: 4; Repeater {
                        model: card.st.hours.slice(0, 6)
                        Item {
                            id: h
                            required property var modelData
                            width: (strip.width - 8) / 6; height: strip.height
                            Accessible.role: Accessible.StaticText; Accessible.name: Forecast.hour(modelData.hour) + ": " + Forecast.degrees(modelData.t) + ", " + Forecast.words(modelData.code)
                            Text { anchors.horizontalCenter: parent.horizontalCenter; y: 8; text: Forecast.hour(h.modelData.hour); color: Theme.dim; font.pixelSize: 11; font.features: { "tnum": 1 } }
                            Icon { anchors.horizontalCenter: parent.horizontalCenter; y: 26; implicitSize: 26; name: Forecast.sign(h.modelData.code, h.modelData.day); fallback: "weather-none-available" }
                            Text { anchors.horizontalCenter: parent.horizontalCenter; y: 56; text: Forecast.degrees(h.modelData.t); color: Theme.ink; font.pixelSize: 12; font.weight: Font.DemiBold; font.features: { "tnum": 1 } }
                        }
                    }
                }
            }
            Column {
                x: 18; y: 238; width: parent.width - 36
                Repeater {
                    model: card.st.days
                    Item {
                        id: d
                        required property var modelData
                        required property int index
                        width: parent.width; height: 35
                        Accessible.role: Accessible.StaticText; Accessible.name: name.text + ": " + Forecast.degrees(modelData.low) + " – " + Forecast.degrees(modelData.high) + ", " + Forecast.words(modelData.code)
                        Rectangle { visible: d.index > 0; width: parent.width; height: 1; color: Theme.line; opacity: .6 }
                        Text { id: name; anchors.verticalCenter: parent.verticalCenter; width: 46; text: d.index === 0 && d.modelData.date === Cal.iso(new Date()) ? T.tr("Today") : Cal.big(Forecast.here.toString(Cal.day(d.modelData.date), "ddd").replace(".", "")); color: Theme.ink; font.pixelSize: 12; font.weight: d.index ? Font.Normal : Font.DemiBold; elide: Text.ElideRight }
                        Icon { x: 48; anchors.verticalCenter: parent.verticalCenter; implicitSize: 24; name: Forecast.sign(d.modelData.code, true); fallback: "weather-none-available" }
                        Text { x: 74; width: 34; anchors.verticalCenter: parent.verticalCenter; horizontalAlignment: Text.AlignRight; visible: d.modelData.rain >= 10; text: Math.round(d.modelData.rain / 5) * 5 + "%"; color: Theme.dim; font.pixelSize: 10; font.features: { "tnum": 1 } }
                        Text { x: 110; width: 32; anchors.verticalCenter: parent.verticalCenter; horizontalAlignment: Text.AlignRight; text: Forecast.degrees(d.modelData.low); color: Theme.dim; font.pixelSize: 12; font.features: { "tnum": 1 } }
                        Rectangle {
                            id: track; x: 150; width: parent.width - 150 - 38; height: 4; radius: 2; anchors.verticalCenter: parent.verticalCenter; color: Qt.alpha(Theme.ink, .1)
                            readonly property real whole: Math.max(1, card.high - card.low)
                            Rectangle { x: (d.modelData.low - card.low) / track.whole * (parent.width - 6); width: 6 + (d.modelData.high - d.modelData.low) / track.whole * (parent.width - 6); height: 4; radius: 2; color: Theme.fill }
                        }
                        Text { anchors { right: parent.right; verticalCenter: parent.verticalCenter } width: 34; horizontalAlignment: Text.AlignRight; text: Forecast.degrees(d.modelData.high); color: Theme.ink; font.pixelSize: 12; font.weight: Font.DemiBold; font.features: { "tnum": 1 } }
                    }
                }
            }
            Text {
                width: parent.width - 36 - credit.width - 8
                anchors { left: parent.left; leftMargin: 18; bottom: parent.bottom; bottomMargin: 13 } elide: Text.ElideRight; color: Theme.dim; font.pixelSize: 11
                readonly property date at: new Date(card.st.read * 1000)
                text: (card.st.problem === "offline" ? T.tr("No network") + "  ·  " : card.st.problem ? T.tr("No answer") + "  ·  " : "") + T.tr("Updated") + " " + (at.toDateString() === new Date().toDateString() ? "" : Forecast.here.toString(at, "d. MMM ")) + Forecast.here.toString(at, Forecast.here.timeFormat(Locale.ShortFormat))
            }
        }
        Text { id: credit; anchors { right: parent.right; rightMargin: 18; bottom: parent.bottom; bottomMargin: 13 } text: "Open-Meteo"; color: Theme.soft; font.pixelSize: 11; font.underline: site.containsMouse
            MouseArea { id: site; anchors.fill: parent; hoverEnabled: true; onClicked: { Ui.close(); Qt.openUrlExternally("https://open-meteo.com/") } } }
    }
}
