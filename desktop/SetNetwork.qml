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
    readonly property var strength: ["none", "weak", "ok", "good", "excellent"]
    function signal(n) { return "network-wireless-signal-" + strength[Math.max(0, Math.min(4, Math.ceil(n.signalStrength * 4)))] + "-symbolic" }
    SetCard { visible: !pg.there; SetEmpty { icon: "network-wired"; title: T.tr("The network service is not running"); text: T.tr("Avela uses NetworkManager. Once it is started, cables and networks appear here.") } SetGet { service: "network"; unit: "NetworkManager" } }
    Rectangle {      // how you are connected, in one look
        visible: pg.there; Layout.fillWidth: true; implicitHeight: 88; radius: 18; border { width: 1; color: Qt.alpha(Theme.accent, pg.joined.length ? .22 : 0) }
        gradient: Gradient { orientation: Gradient.Horizontal; GradientStop { position: 0; color: Qt.alpha(pg.joined.length ? Theme.accent : Theme.ink, pg.joined.length ? .24 : .055) } GradientStop { position: 1; color: Qt.alpha(Theme.ink, .055) } }
        Icon { id: globe; x: 20; anchors.verticalCenter: parent.verticalCenter; implicitSize: 48; name: pg.wired.some(d => d.connected) ? "network-wired" : "network-wireless"; opacity: pg.joined.length ? 1 : .45 }
        Column {
            anchors { left: globe.right; leftMargin: 18; right: parent.right; rightMargin: 20; verticalCenter: parent.verticalCenter } spacing: 2
            Text { width: parent.width; text: pg.joined.join(", ") || T.tr("Not connected"); color: Theme.ink; font.pixelSize: 19; font.weight: Font.DemiBold; elide: Text.ElideRight; textFormat: Text.PlainText }
            Text { width: parent.width; text: pg.joined.length ? T.tr("Connected") : T.tr("Plug in a cable or choose a network below."); color: Theme.dim; font.pixelSize: 13; elide: Text.ElideRight }
        }
    }
    SetCard { visible: pg.there
        Repeater { model: pg.wired; SetLine { required property var modelData; icon: "network-wired"; text: T.tr("Cable"); sub: modelData.name + " · " + (modelData.connected ? T.tr("Connected") + (modelData.linkSpeed > 0 ? " · " + modelData.linkSpeed + " Mbit/s" : "") : T.tr("Not connected")) } }
        SetLine { icon: "network-wireless"; text: "Wi-Fi"; sub: pg.wifi ? "" : T.tr("No adapter found"); SetSwitch { name: "Wi-Fi"; usable: !!pg.wifi && Networking.wifiHardwareEnabled; on: pg.wifiOn; onHit: Networking.wifiEnabled = !Networking.wifiEnabled } }
    }
    SetCard {
        icon: "preferences-system-network"; title: T.tr("Networks"); visible: pg.wifiOn
        SetLine { visible: !near.count; text: T.tr("Searching") }
        Repeater {
            id: near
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
                    Rectangle { implicitWidth: 36; implicitHeight: 36; radius: 11; color: net.modelData.connected ? Theme.fill : Qt.alpha(Theme.ink, .07); Icon { anchors.centerIn: parent; implicitSize: 18; name: pg.signal(net.modelData); fallback: "network-wireless-symbolic"; dark: net.modelData.connected } }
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
    SetCard { visible: pg.there && !!pg.wifi; SetLine { icon: "network-wireless"; text: T.tr("Other networks"); sub: T.tr("Hidden ones, and those with a user name, as at a university"); SetPill { text: T.tr("Open KDE's page"); onHit: Quickshell.execDetached(["kcmshell6", "kcm_networkmanagement"]) } } }
    SetVpn { visible: pg.there }
}
