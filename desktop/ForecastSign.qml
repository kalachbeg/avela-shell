import QtQuick
import "I18n.js" as T

// The weather beside the clock: a sign and the temperature. Off until a town is chosen and it is turned on in the popup.
MouseArea {
    id: sign
    signal hit()
    readonly property var now: Forecast.st.now
    visible: Forecast.bar && !!now && Date.now() / 1000 - Forecast.st.read < 10800      // nothing rather than something old
    width: row.width; height: row.height; onClicked: hit()
    Accessible.role: Accessible.Button; Accessible.name: visible ? T.tr("Weather") + ": " + Forecast.degrees(now.t) + ", " + Forecast.words(now.code) : ""; Accessible.onPressAction: hit()
    Row {
        id: row; spacing: 6
        Icon { anchors.verticalCenter: parent.verticalCenter; implicitSize: 20; name: sign.now ? Forecast.sign(sign.now.code, sign.now.day) : ""; fallback: "weather-none-available" }
        Text { anchors.verticalCenter: parent.verticalCenter; text: sign.now ? Forecast.degrees(sign.now.t) : ""; color: Theme.ink; font.pixelSize: 13; font.weight: Font.DemiBold; font.features: { "tnum": 1 } }
    }
}
