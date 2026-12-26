import QtQuick
import QtQuick.Layouts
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
    function kind(d) { const i = d.icon || ""; return /headset|headphone/.test(i) ? "audio-headphones" : /^audio|speaker/.test(i) ? "audio-speakers" : /mouse|keyboard|gam|tablet|phone|printer|camera|computer/.test(i) ? i : "preferences-system-bluetooth" }
    component Face: Rectangle { property var device; property bool lively: false; implicitWidth: 44; implicitHeight: 44; radius: 13; color: lively ? Qt.alpha(Theme.accent, .22) : Qt.alpha(Theme.ink, .07); Icon { anchors.centerIn: parent; implicitSize: 28; name: pg.kind(parent.device); fallback: "preferences-system-bluetooth" } }
    SetCard { visible: !pg.bt; SetEmpty { icon: "preferences-system-bluetooth"; title: T.tr("No adapter found"); text: T.tr("This computer has no Bluetooth, or its service is not running. A small USB adapter also works.") } SetGet { service: "bluetooth"; unit: "bluetooth" } }
    SetCard { visible: !!pg.bt; SetLine { icon: "preferences-system-bluetooth"; text: "Bluetooth"; sub: pg.on ? T.tr("On") : T.tr("Off"); SetSwitch { name: "Bluetooth"; usable: !!pg.bt; on: pg.on; onHit: pg.toggle() } } }
    SetCard {
        icon: "audio-headphones"; title: T.tr("Devices"); visible: pg.on
        corner: SetPill { text: pg.bt?.discovering ? T.tr("Stop searching") : T.tr("Add device"); on: pg.bt?.discovering ?? false; onHit: pg.bt.discovering = !pg.bt.discovering }
        SetEmpty { visible: pg.known.length === 0; icon: "audio-headphones"; title: T.tr("No devices yet"); text: T.tr("Choose Add device to connect headphones, a mouse or a phone.") }
        Repeater {
            model: ScriptModel { values: pg.known }
            RowLayout {
                id: mine; required property var modelData
                Layout.fillWidth: true; spacing: 12
                Face { device: mine.modelData; lively: mine.modelData.connected }
                SetLine {
                    text: mine.modelData.name; sub: (mine.modelData.connected ? T.tr("Connected") : mine.modelData.state === BluetoothDeviceState.Connecting ? T.tr("Connecting") : T.tr("Not connected")) + (mine.modelData.batteryAvailable ? " · " + Math.round(mine.modelData.battery * 100) + "%" : "")
                    SetPill { visible: !mine.modelData.connected; text: T.tr("Forget"); onHit: mine.modelData.forget() }
                    SetPill { usable: mine.modelData.state === BluetoothDeviceState.Connected || mine.modelData.state === BluetoothDeviceState.Disconnected; text: mine.modelData.connected ? T.tr("Disconnect") : T.tr("Connect"); onHit: mine.modelData.connected ? mine.modelData.disconnect() : mine.modelData.connect() }
                }
            }
        }
    }
    SetCard {
        icon: "edit-find"; title: T.tr("Found nearby"); sub: T.tr("Turn the device on and let it be found."); visible: pg.on && pg.bt.discovering
        SetLine { visible: pg.found.length === 0; text: T.tr("Searching") }
        Repeater {
            model: ScriptModel { values: pg.found }
            RowLayout {
                id: dev; required property var modelData
                Layout.fillWidth: true; spacing: 12
                Face { device: dev.modelData }
                SetLine { text: dev.modelData.name; sub: dev.modelData.pairing ? T.tr("Connecting") : ""; SetPill { text: T.tr("Connect"); usable: !dev.modelData.pairing; onHit: { pg.fresh = dev.modelData; dev.modelData.pair() } } }
            }
        }
    }
}
