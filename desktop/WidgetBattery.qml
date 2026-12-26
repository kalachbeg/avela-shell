import QtQuick
import Quickshell.Services.UPower
import "I18n.js" as T

// The computer itself, when it has a battery, and what is connected without a cable (Charge.qml).
Widget {
    id: me
    readonly property var own: UPower.displayDevice?.isLaptopBattery ? UPower.displayDevice : null
    readonly property var all: (own ? [{ title: T.tr("This computer"), name: "", icon: "computer-laptop", charge: Math.round(own.percentage * 100), charging: own.state === UPowerDeviceState.Charging }] : [])
        .concat(Charge.all.length || !sample || own ? Charge.all : [{ title: T.tr("Headset"), name: "", icon: "audio-headset", charge: 86 }, { title: T.tr("Mouse"), name: "", icon: "input-mouse", charge: 62 }, { title: T.tr("Keyboard"), name: "", icon: "input-keyboard", charge: 41 }]).slice(0, 4)
    words: all.length ? numbers.values.map(v => v.name + " " + v.text).join(", ") : none.text
    function hit() { if (!sample) Ui.toggle("control", screen) }
    WidgetNumbers {
        id: numbers; of: me; visible: me.all.length > 0
        values: me.all.map(d => ({ name: d.title, note: d.name, icon: d.sign ?? d.icon, value: d.charge, text: d.text ?? d.charge + "%", charging: d.charging, hot: d.charge <= 15 && !d.charging }))
    }
    Column {
        visible: !me.all.length; anchors.centerIn: parent; width: parent.width - 28; spacing: 8
        Icon { anchors.horizontalCenter: parent.horizontalCenter; implicitSize: me.size === "s" ? 48 : 34; name: "battery" }
        Text { id: none; width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.Wrap; text: T.tr("Nothing with a battery is connected"); color: me.dim; font.family: me.face(); font.variableAxes: me.axes(undefined, 500); font.pixelSize: 13 }
    }
}
