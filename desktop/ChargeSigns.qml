import QtQuick

// The top bar: a sign and a number for each thing with a battery of its own, the emptiest first when there are many. Takes no room when there is nothing.
MouseArea {
    id: root
    readonly property var shown: !Prefs.charge ? [] : Charge.all.length > 4 ? Charge.all.slice().sort((a, b) => a.charge - b.charge).slice(0, 4) : Charge.all
    visible: shown.length > 0
    implicitWidth: row.implicitWidth; implicitHeight: 26
    Accessible.role: Accessible.Button; Accessible.name: shown.map(d => d.title + " " + d.text).join(", "); Accessible.onPressAction: clicked(null)
    Row {
        id: row; anchors.centerIn: parent; spacing: 13
        Repeater {
            model: root.shown
            Row {
                id: one
                required property var modelData
                spacing: 5
                Icon { anchors.verticalCenter: parent.verticalCenter; implicitSize: 16; name: one.modelData.sign; fallback: one.modelData.icon }
                Text { anchors.verticalCenter: parent.verticalCenter; visible: !one.modelData.guess || !one.modelData.charging; text: one.modelData.guess ? "…" : one.modelData.text; color: one.modelData.charge <= 15 && !one.modelData.charging ? Theme.bad : Theme.ink; font.pixelSize: 12; font.weight: Font.DemiBold; font.features: { "tnum": 1 } }
                Icon { visible: one.modelData.charging; anchors.verticalCenter: parent.verticalCenter; implicitSize: 16; name: Charge.sign("avela-charge-bolt", "battery-full-charging") }
            }
        }
    }
}
