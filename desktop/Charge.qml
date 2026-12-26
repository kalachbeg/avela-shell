pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import "I18n.js" as T

// Everything around the computer that has a battery of its own: what UPower knows (Bluetooth, Logitech, gamepads ...) and the receivers session/charge asks. Nothing there, nothing shown.
Singleton {
    id: root
    signal low(var device)
    readonly property var kinds: ({ mouse: ["input-mouse", T.tr("Mouse")], keyboard: ["input-keyboard", T.tr("Keyboard")], headset: ["audio-headset", T.tr("Headset")], headphones: ["audio-headphones", T.tr("Headphones")],
        gamepad: ["input-gaming", T.tr("Gamepad")], pen: ["input-tablet", T.tr("Pen")], touchpad: ["input-touchpad", T.tr("Touchpad")], speaker: ["audio-speakers", T.tr("Speaker")] })
    readonly property var types: new Map([[UPowerDeviceType.Mouse, "mouse"], [UPowerDeviceType.Keyboard, "keyboard"], [UPowerDeviceType.Headset, "headset"], [UPowerDeviceType.Headphones, "headphones"],
        [UPowerDeviceType.GamingInput, "gamepad"], [UPowerDeviceType.Pen, "pen"], [UPowerDeviceType.Touchpad, "touchpad"], [UPowerDeviceType.Speakers, "speaker"]])
    property var asked: []
    readonly property var every: UPower.devices.values.filter(d => d.ready && d.isPresent && !d.isLaptopBattery && d.percentage > 0 && types.has(d.type))
        .map(d => ({ kind: types.get(d.type), name: d.model, charge: Math.round(d.percentage * 100), charging: d.state === UPowerDeviceState.Charging, off: false }))
        .concat(asked).map(d => Object.assign({ icon: kinds[d.kind][0], title: kinds[d.kind][1], sign: sign("avela-charge-" + d.kind, kinds[d.kind][0]), level: level(d.charge, d.charging ? "-charging" : ""), text: !d.guess ? d.charge + "%" : d.charging ? T.tr("Charging") : "~" + d.charge + "%" }, d))      // guess: on the cable some tell more than there is
    readonly property var all: every.filter(d => !d.off)      // switched on
    // our own sign, or the usual one while the icons were painted by an older Avela
    function sign(own, usual) { return (Quickshell.hasThemeIcon(own + "-symbolic") ? own : usual) + "-symbolic" }
    function level(n, more) { const p = Math.round(n / 10) * 10; return sign("avela-charge-level-" + p + more, "battery-" + String(p).padStart(3, "0") + more) }
    // each one is told of once, until it has been charged
    property var told: ({})
    onAllChanged: { for (const d of all) { const k = d.title + d.name; if (d.charging || d.charge > 20) delete told[k]; else if (d.charge <= 15 && !d.guess && !told[k]) { told[k] = true; low(d) } } }
    FileView {
        id: file; path: Quickshell.env("AVELA_CHARGE") || "/run/avela-charge/state.json"; printErrors: false; watchChanges: true
        onFileChanged: reload()
        onLoaded: { try { root.asked = JSON.parse(text()).filter(d => root.kinds[d.kind] && (d.off === true || d.charge > 0 && d.charge <= 100)).map(d => ({ kind: d.kind, name: String(d.name), charge: Math.round(d.charge), charging: d.charging === true, off: d.off === true, guess: d.guess === true })) } catch (e) { root.asked = [] } }
        onLoadFailed: if (root.asked.length) root.asked = []
    }
    function look() { file.reload() }
    Timer { interval: 60000; running: true; repeat: true; onTriggered: root.look() }      // the file comes and goes with the service, and then nobody tells
}
