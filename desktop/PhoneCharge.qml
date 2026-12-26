import QtQuick
// Signal and battery of a phone, as far as it tells them.
Row {
    id: r
    property var d
    readonly property bool near: d?.near ?? false
    spacing: 5; visible: near && (d.charge >= 0 || d.bars >= 0)
    Icon { visible: r.near && r.d.bars >= 0; anchors.verticalCenter: parent.verticalCenter; implicitSize: 16; name: visible ? Phone.signal(r.d) : "" }
    Text { visible: text !== ""; anchors.verticalCenter: parent.verticalCenter; text: r.near ? r.d.net : ""; textFormat: Text.PlainText; color: Theme.dim; font.pixelSize: 11; rightPadding: 5 }
    Icon { visible: r.near && r.d.charge >= 0; anchors.verticalCenter: parent.verticalCenter; implicitSize: 16; name: visible ? Phone.battery(r.d) : "" }
    Text { visible: r.near && r.d.charge >= 0; anchors.verticalCenter: parent.verticalCenter; text: visible ? r.d.charge + "%" : ""; color: r.near && r.d.charge <= 15 && !r.d.charging ? Theme.bad : Theme.ink; font.pixelSize: 12; font.weight: Font.DemiBold; font.features: { "tnum": 1 } }
}
