import QtQuick
import "I18n.js" as T

// The weather beside the clock: a sign and the temperature. Off until a town is chosen and it is turned on in the popup.
MouseArea {
    id: sign
    signal hit()
    readonly property bool dotted: ["dots", "pixel"].includes(ClockFace.now[0])      // the sign is written like the letters beside it
    readonly property var now: Forecast.st.now
    visible: Forecast.bar && !!now && Date.now() / 1000 - Forecast.st.read < 10800      // nothing rather than something old
    width: row.width; height: row.height; onClicked: hit()
    Accessible.role: Accessible.Button; Accessible.name: visible ? T.tr("Weather") + ": " + Forecast.degrees(now.t) + ", " + Forecast.words(now.code) : ""; Accessible.onPressAction: hit()
    Row {
        id: row; spacing: 6
        Loader { anchors.verticalCenter: parent.verticalCenter; active: sign.dotted; visible: active; sourceComponent: ForecastDots { code: sign.now?.code ?? 0; day: !!(sign.now?.day ?? true); square: ClockFace.now[0] === "pixel" } }
        Icon { visible: !sign.dotted; anchors.verticalCenter: parent.verticalCenter; implicitSize: 20; name: sign.now ? Forecast.sign(sign.now.code, sign.now.day) : ""; fallback: "weather-none-available" }
        Text { anchors.verticalCenter: parent.verticalCenter; text: sign.now ? Forecast.degrees(sign.now.t) : ""; color: Theme.ink; font: ClockFace.small }
    }
}
