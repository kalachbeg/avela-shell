import QtQuick

// Processor and memory in use, see Usage.qml.
Row {
    spacing: 16
    Component.onCompleted: Usage.eyes++
    Component.onDestruction: Usage.eyes--
    component Gauge: Row {
        property string name; property real v
        spacing: 6
        Text { text: name; color: Theme.soft; font.pixelSize: 12 }
        Text { text: Math.round(v) + "%"; color: v > 85 ? "#ff8a7a" : Theme.ink; font.pixelSize: 12; font.weight: Font.DemiBold; font.features: { "tnum": 1 } }
    }
    Gauge { name: "CPU"; v: Usage.cpu }
    Gauge { name: "RAM"; v: Usage.ram }
}
