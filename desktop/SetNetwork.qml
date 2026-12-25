import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Networking
import "I18n.js" as T

SetPage {
    id: pg
    readonly property bool there: Networking.backend !== NetworkBackendType.None
    readonly property var wifi: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var wired: Networking.devices.values.filter(d => d.type === DeviceType.Wired)
    readonly property bool wifiOn: !!wifi && Networking.wifiHardwareEnabled && Networking.wifiEnabled
    readonly property var joined: Networking.devices.values.filter(d => d.connected).map(d => d.networks.values.find(n => n.connected)?.name ?? d.name)
    property string asking: ""      // the network that needs a password
    Binding { target: pg.wifi; property: "scannerEnabled"; value: true; when: pg.wifiOn }
    SetCard {
        SetLine { text: T.tr("Connection"); sub: !pg.there ? T.tr("The network service is not running") : pg.joined.join(", ") || T.tr("Not connected") }
        Repeater { model: pg.wired; SetLine { required property var modelData; text: T.tr("Cable"); sub: modelData.name + " · " + (modelData.connected ? T.tr("Connected") + (modelData.linkSpeed > 0 ? " · " + modelData.linkSpeed + " Mbit/s" : "") : T.tr("Not connected")) } }
        SetLine { visible: pg.there; text: "Wi-Fi"; sub: pg.wifi ? "" : T.tr("No adapter found"); SetSwitch { name: "Wi-Fi"; usable: !!pg.wifi && Networking.wifiHardwareEnabled; on: pg.wifiOn; onHit: Networking.wifiEnabled = !Networking.wifiEnabled } }
    }
    SetCard {
        title: T.tr("Networks"); visible: pg.wifiOn
        Repeater {
            // the ones in use and the known ones first, then the strongest
            model: ScriptModel { values: pg.wifiOn ? [...pg.wifi.networks.values].filter(n => n.name).sort((a, b) => b.connected - a.connected || b.known - a.known || Math.round(b.signalStrength * 4) - Math.round(a.signalStrength * 4) || a.name.localeCompare(b.name)) : [] }
            ColumnLayout {
                id: net
                required property var modelData
                readonly property bool open: modelData.security === WifiSecurityType.Open || modelData.security === WifiSecurityType.Owe
                readonly property bool simple: [WifiSecurityType.Wpa2Psk, WifiSecurityType.WpaPsk, WifiSecurityType.Sae].includes(modelData.security)
                readonly property bool asked: pg.asking === modelData.name
                property string error: ""
                function send() { if (field.text.length < 8) return; error = ""; modelData.connectWithPsk(field.text); field.text = ""; pg.asking = "" }
                function join() { error = ""; if (modelData.known || open) modelData.connect(); else { pg.asking = modelData.name; field.input.forceActiveFocus() } }
                Connections { target: net.modelData; function onConnectionFailed(why) { if (why === ConnectionFailReason.NoSecrets || why === ConnectionFailReason.WifiAuthTimeout) { net.error = T.tr("Wrong password"); if (net.simple) pg.asking = net.modelData.name } else net.error = T.tr("Could not connect") } }
                Layout.fillWidth: true; spacing: 8
                RowLayout {
                    spacing: 12
                    Icon { implicitSize: 20; name: "network-wireless-signal-" + ["none", "weak", "ok", "good", "excellent"][Math.max(0, Math.min(4, Math.ceil(net.modelData.signalStrength * 4)))] + "-symbolic"; fallback: "network-wireless-symbolic" }
                    SetLine {
                        text: net.modelData.name
                        sub: net.error || (net.modelData.state === ConnectionState.Connecting ? T.tr("Connecting") : net.modelData.connected ? T.tr("Connected") : net.modelData.known ? T.tr("Saved") : net.open ? T.tr("Open") : net.simple ? T.tr("Needs a password") : T.tr("This kind of login does not work here"))
                        SetPill { visible: net.modelData.known && !net.modelData.connected; text: T.tr("Forget"); onHit: net.modelData.forget() }
                        SetPill { visible: net.modelData.known || net.open || net.simple; usable: !net.modelData.stateChanging; on: net.asked; text: net.modelData.connected ? T.tr("Disconnect") : T.tr("Connect"); onHit: net.modelData.connected ? net.modelData.disconnect() : net.asked ? net.send() : net.join() }
                    }
                }
                SetField { id: field; visible: net.asked; Layout.fillWidth: true; hint: net.error || T.tr("Password"); wrong: net.error !== ""; input.echoMode: TextInput.Password; input.inputMethodHints: Qt.ImhSensitiveData; onAccepted: net.send(); input.Keys.onEscapePressed: { text = ""; pg.asking = "" } }
            }
        }
    }
}
