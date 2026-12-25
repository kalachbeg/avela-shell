import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Io
import "I18n.js" as T

SetPage {
    id: pg
    readonly property var bt: Bluetooth.defaultAdapter
    readonly property bool on: bt?.enabled ?? false
    readonly property var known: bt ? bt.devices.values.filter(d => d.paired || d.bonded).sort(byName) : []
    readonly property var found: bt ? bt.devices.values.filter(d => !d.paired && !d.bonded && d.deviceName).sort(byName) : []
    property var fresh: null      // the device that is being added; once paired it may come back by itself
    Connections { target: pg.fresh; function onPairedChanged() { const d = pg.fresh; if (d.paired) { pg.fresh = null; d.trusted = true; d.connect() } } }
    function byName(a, b) { return a.name.localeCompare(b.name) }
    function toggle() { if (bt.state === BluetoothAdapterState.Blocked) unblock.running = true; else bt.enabled = !bt.enabled }
    Process { id: unblock; command: ["rfkill", "unblock", "bluetooth"]; onExited: if (pg.bt) pg.bt.enabled = true }
    Component.onDestruction: if (bt?.discovering) bt.discovering = false
    SetCard { SetLine { text: "Bluetooth"; sub: pg.bt ? "" : T.tr("No adapter found"); SetSwitch { name: "Bluetooth"; usable: !!pg.bt; on: pg.on; onHit: pg.toggle() } } }
    SetCard {
        title: T.tr("Devices"); visible: pg.on
        Repeater {
            model: ScriptModel { values: pg.known }
            SetLine {
                required property var modelData
                text: modelData.name; sub: (modelData.connected ? T.tr("Connected") : modelData.state === BluetoothDeviceState.Connecting ? T.tr("Connecting") : T.tr("Not connected")) + (modelData.batteryAvailable ? " · " + Math.round(modelData.battery * 100) + "%" : "")
                SetPill { visible: !modelData.connected; text: T.tr("Forget"); onHit: modelData.forget() }
                SetPill { usable: modelData.state === BluetoothDeviceState.Connected || modelData.state === BluetoothDeviceState.Disconnected; text: modelData.connected ? T.tr("Disconnect") : T.tr("Connect"); onHit: modelData.connected ? modelData.disconnect() : modelData.connect() }
            }
        }
        SetPill { text: pg.bt?.discovering ? T.tr("Stop searching") : T.tr("Add device"); on: pg.bt?.discovering ?? false; onHit: pg.bt.discovering = !pg.bt.discovering }
    }
    SetCard {
        title: T.tr("Found nearby"); visible: pg.on && pg.bt.discovering
        SetLine { visible: pg.found.length === 0; text: T.tr("Searching"); sub: T.tr("Turn the device on and let it be found.") }
        Repeater {
            model: ScriptModel { values: pg.found }
            SetLine {
                id: dev
                required property var modelData
                text: modelData.name; sub: modelData.pairing ? T.tr("Connecting") : ""
                SetPill { text: T.tr("Connect"); usable: !dev.modelData.pairing; onHit: { pg.fresh = dev.modelData; dev.modelData.pair() } }
            }
        }
    }
}
