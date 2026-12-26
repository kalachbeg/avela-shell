import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.ksysguard.sensors as Sensors
PlasmoidItem {
    id: root
    preferredRepresentation: fullRepresentation
    Sensors.Sensor { id: cpu; sensorId: "cpu/all/usage"; updateRateLimit: 1500 }
    Sensors.Sensor { id: ram; sensorId: "memory/physical/usedPercent"; updateRateLimit: 1500 }
    component Gauge: Row {
        property string name; property real v
        spacing: 6
        Text { text: name; color: Qt.alpha(Kirigami.Theme.textColor, .7); font.pixelSize: 12 }
        Text { width: 30; text: Math.round(v) + "%"; color: v > 85 ? Kirigami.Theme.negativeTextColor : Kirigami.Theme.textColor; font.pixelSize: 12; font.weight: Font.DemiBold; font.features: { "tnum": 1 } }
    }
    fullRepresentation: Item {
        Layout.minimumWidth: row.implicitWidth + 16; Layout.maximumWidth: Layout.minimumWidth; Layout.preferredWidth: Layout.minimumWidth
        Row { id: row; anchors.centerIn: parent; spacing: 10
            Gauge { name: "CPU"; v: Number(cpu.value) || 0 }
            Gauge { name: "RAM"; v: Number(ram.value) || 0 } }
    }
}
