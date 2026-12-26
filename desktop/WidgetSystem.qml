import QtQuick
import "I18n.js" as T

// Processor, memory and disk. A click opens the panel with everything.
Widget {
    id: me
    words: numbers.values.map(v => v.name + " " + v.text).join(", ")
    onAsksChanged: { Usage.eyes += asks ? 1 : -1; Usage.wide += asks ? 1 : -1 }
    readonly property bool asks: seen
    Component.onDestruction: if (asks) { Usage.eyes--; Usage.wide-- }
    function hit() { if (!sample) Ui.toggle("system", screen) }
    WidgetNumbers {
        id: numbers; of: me; visible: !me.nested
        values: [[T.tr("Processor"), "cpu", Usage.cpu, ""], [T.tr("Memory"), "memory", Usage.ram, Usage.total ? Usage.size(Usage.taken) + " / " + Usage.size(Usage.total) : ""], [T.tr("Disk"), "drive-harddisk", Usage.disk, Usage.room ? T.tr("%1 free").replace("%1", Usage.size(Usage.room)) : ""]]
            .map(v => ({ name: v[0], icon: v[1], value: v[2], note: v[3], text: Math.round(v[2]) + "%", hot: v[2] > 90 }))
    }

    // small: one ring in the other, the names below
    readonly property bool nested: look === "rings" && size === "s"
    function tone(i) { const v = numbers.values[i]; return v.hot ? Theme.alarm(back) : Theme.material.mix(tint, ink, [0, .45, .8][i]) }
    Item {
        visible: me.nested; anchors { fill: parent; margins: 16 }
        Repeater {
            model: me.nested ? 3 : 0
            WidgetRing { required property int index; anchors.horizontalCenter: parent.horizontalCenter; y: index * 16; width: 140 - index * 32; thick: 11; value: numbers.values[index].value; ink: me.ink; tint: me.tone(index) }
        }
        Row {
            anchors.bottom: parent.bottom; width: parent.width
            Repeater {
                model: me.nested ? 3 : 0
                Column {
                    id: one
                    required property int index
                    width: parent.width / 3
                    Text { anchors.horizontalCenter: parent.horizontalCenter; text: numbers.values[one.index].text; color: me.ink; font.pixelSize: 14; font.weight: Font.DemiBold; font.features: { "tnum": 1 } }
                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter; spacing: 4
                        Rectangle { width: 6; height: 6; radius: 3; color: me.tone(one.index); anchors.verticalCenter: parent.verticalCenter }
                        Text { text: ["CPU", "RAM", numbers.values[2].name][one.index]; color: me.dim; font.pixelSize: 11 }
                    }
                }
            }
        }
    }
}
